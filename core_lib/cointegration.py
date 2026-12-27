"""Lag order, the Johansen test, the rank-one VECM and weak exogeneity, on a panel.

General-purpose: takes an array of series in levels and knows nothing about
which series they are or which window they come from (`ARCHITECTURE.md`).
Named for the subject, cointegration, and not for the `johansen` stage that
calls it, so that `core_lib` and `src` do not share a module name.

The lag criteria, the characteristic roots, the critical-value tables and the
VECM estimates are statsmodels'. The Johansen regression is written out here and
not taken from `coint_johansen`, because statsmodels 0.15 gets it wrong with no
lagged difference (see `johansen_trace`); the private helpers hold it, and
`johansen_trace` and `lr_weak_exogeneity` both use them. This module also applies
the pieces no package supplies: the sequential rank rule, stopping at the first
non-rejection (Johansen 1995, ch. 6), the small-sample correction, and the
likelihood-ratio test of weak exogeneity.

Lag orders throughout are *lagged differences*, `k_ar_diff`, the quantity the
VECM and `coint_johansen` take. A levels VAR of order p has `k_ar_diff = p - 1`,
so "VAR(2)" is `k_ar_diff = 1`.
"""

from __future__ import annotations

import numpy as np
from arch.bootstrap import StationaryBootstrap
from scipy.stats import chi2
from statsmodels.tsa.api import VAR
from statsmodels.tsa.coint_tables import c_sja, c_sjt
from statsmodels.tsa.vector_ar.vecm import VECM, select_order

from core_lib import draws

#: Critical values come as 90, 95 and 99 per cent in this column order; the rule
#: and every table here use the 5 per cent one.
CV_5 = 1


def is_estimable(rows: int, n_series: int, k_ar_diff: int) -> bool:
    """Whether `rows` equations can carry `k_ar_diff` lagged differences of `n_series` series.

    The levels VAR has a constant and `n_series * (k_ar_diff + 1)` lagged levels in each equation.
    Fewer than `n_series` residual dimensions make its residual covariance singular, whatever the
    data: the information criteria are then minus infinity, and the largest squared canonical
    correlation of the Johansen problem is one, because the changes and the levels, `n_series`
    columns each, share a direction in the few dimensions the controls leave. The two statements are
    the same count, `rows - 1 - n_series * k_ar_diff >= 2 * n_series`.
    """
    return rows - 1 - n_series * (k_ar_diff + 1) >= n_series


def select_lag(data: np.ndarray, maxlags: int = 8) -> dict:
    """Information criteria for every estimable lag order from 0 to `maxlags`.

    Wraps `statsmodels.tsa.vector_ar.vecm.select_order` with a constant outside
    the cointegration relation, the deterministic case Johansen's `det_order=0`
    shares. Every order is fitted on the same effective sample, so the criteria
    are comparable across orders.

    An order whose residual covariance is singular on that sample (`is_estimable`) has no criterion.
    It is left out of the comparison and named in `not_estimable`; the others keep the rows, and so
    the values, of the full search.

    The criteria are statsmodels' per-observation forms, for instance
    `bic = ln|Sigma| + ln(T) / T * (p N^2 + N)`, and not the `T ln|Sigma| + ...`
    form some papers print. The argmin is the same in practice; the levels are
    not. The constant is also counted twice in the parameter total, which shifts
    every order's penalty by the same amount and so cannot change which order
    AIC, SIC or HQ picks. It can move FPE, which depends on the parameter count
    through a ratio; FPE is reported and never used to select (statsmodels 0.15,
    `var_model.py`). Every order is fitted on the rows left after the first
    `maxlags + 1`, so the criteria use `T - maxlags - 1` observations.

    Parameters
    ----------
    data : (T, N) array of levels.
    maxlags : the largest number of lagged differences to compare.

    Returns
    -------
    dict with `k_ar_diff` (the estimable orders, from 0 up), one list per criterion
    (`aic`, `bic`, `hqic`, `fpe`) indexed the same way, `selected`, the
    argmin of each, and `not_estimable`, the orders left out. No floor is applied:
    if SIC picks no lagged difference (a VAR(1)), that is what is returned.

    References
    ----------
    Lütkepohl, H. (2005), New Introduction to Multiple Time Series Analysis,
    Springer, section 4.3 (AIC, SIC/BIC, HQ and FPE for VAR order selection).
    """
    rows, n = len(data) - maxlags - 1, data.shape[1]
    orders = [k for k in range(maxlags + 1) if is_estimable(rows, n, k)]
    if not orders:
        raise ValueError(f"{rows} rows cannot carry any lag order of {n} series")
    top = orders[-1]
    order = select_order(data[maxlags - top :], maxlags=top, deterministic="co")
    return {
        "k_ar_diff": orders,
        **{name: [float(v) for v in order.ics[name]] for name in order.ics},
        "selected": {name: int(k) for name, k in order.selected_orders.items()},
        "not_estimable": list(range(top + 1, maxlags + 1)),
    }


def var_roots(data: np.ndarray, k_ar_diff: int) -> np.ndarray:
    """Moduli of the characteristic roots of the levels VAR of order `k_ar_diff + 1`.

    The VAR is fitted by least squares with a constant. A root is a zero of
    `det(I - A_1 z - ... - A_p z^p)`; the process is stable when every modulus
    exceeds 1. On I(1) data about `N - r` roots sit at modulus 1 by
    construction, so "stable" in the textbook sense is not what to expect: the
    count near 1 is the finding, and a modulus well below 1 would be an
    explosive root.

    Returns
    -------
    array of `N * (k_ar_diff + 1)` moduli, ascending.

    References
    ----------
    Lütkepohl, H. (2005), New Introduction to Multiple Time Series Analysis,
    Springer, section 2.1.1 (stability of a VAR(p) and its reverse
    characteristic polynomial).
    """
    fit = VAR(data).fit(maxlags=k_ar_diff + 1, trend="c")
    return np.sort(np.abs(fit.roots))


def _controls(
    changes: np.ndarray, k_ar_diff: int, exog: np.ndarray | None = None
) -> np.ndarray:
    """A constant, `k_ar_diff` lagged changes and any exogenous regressors, for the
    rows left after the lags. `exog` has one row per level, so the value that
    enters the change at row `t` is `exog[t]`."""
    t = len(changes) - k_ar_diff
    lagged = [
        changes[k_ar_diff - j : len(changes) - j] for j in range(1, k_ar_diff + 1)
    ]
    extra = [] if exog is None else [np.asarray(exog, dtype=float)[1:][k_ar_diff:]]
    return np.hstack([np.ones((t, 1)), *lagged, *extra])


def impulse_dummies(n_rows: int, start: int, count: int) -> np.ndarray:
    """`count` impulse dummies, one for each of the rows `start`, `start + 1`, ...

    For an additive outlier in the level of a series at row `s` in a model with
    `k` lagged changes, the rows `s` to `s + k + 1` are the ones its change
    reaches (Nielsen 2004), so pass `start=s` and `count=k + 2`. Used as the
    `exog` of `vecm_rank_one` and `lr_weak_exogeneity`, they take the outlier out
    without dropping a row and so without changing the spacing of the others.
    """
    dummies = np.zeros((n_rows, count))
    dummies[np.arange(start, start + count), np.arange(count)] = 1.0
    return dummies


def _residuals(y: np.ndarray, x: np.ndarray) -> np.ndarray:
    """What the regressors `x` do not explain of `y`."""
    return y - x @ np.linalg.lstsq(x, y, rcond=None)[0]


def _canonical(
    changes: np.ndarray, lagged: np.ndarray, controls: np.ndarray
) -> tuple[np.ndarray, np.ndarray]:
    """Squared canonical correlations, descending, and the matching vectors of the
    lagged levels, once `controls` are taken out of the changes and the levels.

    The two residual sets must fit into the dimensions the controls leave. If they do not they
    share a direction and a correlation is one by construction, which is no estimate."""
    left, needed = len(controls) - controls.shape[1], changes.shape[1] + lagged.shape[1]
    if left < needed:
        raise ValueError(
            f"{left} residual dimensions for {needed} changes and levels: the order is too long"
        )
    r0, r1 = _residuals(changes, controls), _residuals(lagged, controls)
    t = len(r0)
    s00, s11, s01 = r0.T @ r0 / t, r1.T @ r1 / t, r0.T @ r1 / t
    product = np.linalg.solve(s11, s01.T) @ np.linalg.solve(s00, s01)
    values, vectors = np.linalg.eig(product)
    order = np.argsort(values.real)[::-1]
    return values.real[order], vectors.real[:, order]


def _squared_correlations(
    changes: np.ndarray, lagged: np.ndarray, controls: np.ndarray
) -> np.ndarray:
    """Squared canonical correlations, descending, between the changes and the
    lagged levels once `controls` are taken out of both."""
    return _canonical(changes, lagged, controls)[0]


def _log_unexplained(squared: np.ndarray | float) -> np.ndarray:
    """`ln(1 - lambda)` of each squared canonical correlation. One that is not a number below one
    is an error: clipping it would invent a finite statistic."""
    if not np.all(squared < 1):
        raise ValueError(f"squared canonical correlations {squared} are not below one")
    return np.log(1 - squared)


def johansen_trace(data: np.ndarray, k_ar_diff: int) -> dict:
    """The Johansen trace and maximum-eigenvalue tests at every rank.

    Johansen (1988, 1991), with an unrestricted constant: the series enter in
    levels, the constant is outside the cointegrating relation, and the 5 per
    cent critical values are the ones that reproduce those of Fanelli, Fontana
    and Rotondi's table (29.796 and 15.494 against their 29.7976 and 15.4948).
    The change `dX_t` and the level `X_{t-1}` are each regressed on a constant
    and `k_ar_diff` lagged changes, and the statistics are functions of the
    squared canonical correlations of the two sets of residuals.

    The regression is written out here, not taken from statsmodels'
    `coint_johansen`. For one or more lagged differences the two agree (a test
    checks it), but with none statsmodels pairs `dX_t` with the level at `t`
    instead of `t - 1`, so its statistics are not Johansen's; a test checks the
    zero-lag case against the closed form for one series. The critical values are
    statsmodels' tables.

    Returns
    -------
    dict with `nobs` (rows of `data`), `t_eff` (`nobs - 1 - k_ar_diff`, the
    sample the statistic is computed on), and for each null `r <= i`, `i` from 0
    to `N - 1`: `trace`, `trace_cv` (columns 90, 95, 99 per cent), `max_eig`
    and `max_eig_cv`.
    """
    levels = np.asarray(data, dtype=float)
    n = levels.shape[1]
    changes = np.diff(levels, axis=0)
    t = len(changes) - k_ar_diff
    controls = _controls(changes, k_ar_diff)
    squared = _squared_correlations(changes[k_ar_diff:], levels[k_ar_diff:-1], controls)
    log_terms = _log_unexplained(squared)
    return {
        "nobs": len(levels),
        "t_eff": t,
        "trace": -t * np.cumsum(log_terms[::-1])[::-1],
        "trace_cv": np.array([c_sjt(n - i, 0) for i in range(n)]),
        "max_eig": -t * log_terms,
        "max_eig_cv": np.array([c_sja(n - i, 0) for i in range(n)]),
    }


def vecm_rank_one(
    data: np.ndarray, k_ar_diff: int, exog: np.ndarray | None = None
) -> dict:
    """The error-correction model with one cointegrating relation.

    Johansen's maximum-likelihood estimates (Johansen 1991, 1995, ch. 6), with an
    unrestricted constant and `k_ar_diff` lagged changes:
    `dX_t = alpha beta' X_{t-1} + Gamma dX_{t-1} + ... + c + e_t`. The estimates
    are statsmodels' `VECM`; a test checks them against
    the reduced-rank regression written out independently at zero, one and two
    lagged changes (statsmodels' `coint_johansen` is wrong with none, its `VECM`
    is not). `beta` is normalised on the first series, so its first element is 1
    and has no standard error. The standard errors of `alpha` are conditional on
    `beta`, as in the package; those of `beta` are its asymptotic ones. `exog`, if
    given, has one row per level and enters the equations for the changes
    (`impulse_dummies` builds the usual one).

    Returns
    -------
    dict with `nobs`, `t_eff` (`nobs - 1 - k_ar_diff`) and, one value per series:
    `alpha`, `alpha_se`, `alpha_t`, `alpha_p` (normal, two-sided), `beta`,
    and `beta_se`, and the residuals `resid`, one row per equation row left after
    the lags.
    """
    levels = np.asarray(data, dtype=float)
    fit = VECM(
        levels, k_ar_diff=k_ar_diff, coint_rank=1, deterministic="co", exog=exog
    ).fit()
    beta = fit.beta[:, 0]
    return {
        "nobs": len(levels),
        "t_eff": len(levels) - 1 - k_ar_diff,
        "alpha": fit.alpha[:, 0],
        "alpha_se": fit.stderr_alpha[:, 0],
        "alpha_t": fit.tvalues_alpha[:, 0],
        "alpha_p": fit.pvalues_alpha[:, 0],
        "beta": beta,
        "beta_se": fit.stderr_beta[:, 0],
        "resid": np.asarray(fit.resid),
    }


def lr_weak_exogeneity(
    data: np.ndarray,
    k_ar_diff: int,
    series: int,
    rank: int = 1,
    exog: np.ndarray | None = None,
) -> dict:
    """Likelihood-ratio test that one series does not adjust: `alpha_i = 0`.

    Johansen (1991, 1995, section 8.2; Harbo et al. 1998) for `rank` cointegrating
    relations. If row `i` of `alpha` is zero the series is weakly exogenous for `beta`, so the
    model factors into a marginal one for its change, with no level in it, and a
    conditional one for the other changes given it. The restricted fit is the
    reduced-rank regression of the other changes on the levels with the change in
    series `i` conditioned on, and the statistic is
    `T sum_j ln[(1 - lambda*_j) / (1 - lambda_j)]` over the `rank` largest squared
    canonical correlations, `lambda` of the unrestricted system and `lambda*` of the
    conditional one. It is asymptotically chi-squared with `rank` degrees of
    freedom, one for each adjustment coefficient on the row; `rank` is at most
    the number of series less one, since at full rank no series can be weakly
    exogenous. `exog` is as in `vecm_rank_one`.
    A test checks it against a brute-force maximisation of the restricted
    likelihood. The null is rejected for a series that responds to the long-run
    relation. Not rejecting it is weaker evidence than rejecting it: the test is
    asymptotic, and a series that does not respond may simply be one the sample
    cannot tell from a non-responder.

    Parameters
    ----------
    series : index of the series whose adjustment coefficients are set to zero.
    rank : the number of cointegrating relations, one by default.

    Returns
    -------
    dict with `lr`, `p` (chi-squared, `rank` degrees of freedom) and `df`.
    """
    levels = np.asarray(data, dtype=float)
    changes = np.diff(levels, axis=0)
    k = k_ar_diff
    t = len(changes) - k
    others = [i for i in range(levels.shape[1]) if i != series]
    controls = _controls(changes, k, exog)
    full = _squared_correlations(changes[k:], levels[k:-1], controls)[:rank]
    conditioning = np.hstack([controls, changes[k:, [series]]])
    restricted = _squared_correlations(changes[k:, others], levels[k:-1], conditioning)[
        :rank
    ]
    lr = float(t * np.sum(_log_unexplained(restricted) - _log_unexplained(full)))
    return {"lr": lr, "p": float(chi2.sf(lr, rank)), "df": rank}


def _restricted_model(levels: np.ndarray, k: int, series: int) -> dict:
    """The restricted model of `bootstrap_lr_weak_exogeneity`, fitted.

    Returns `beta` (from the conditional reduced-rank problem), the `conditional`
    coefficients (error-correction term, controls, the change in `series`, one column
    for each other series), the `marginal` ones for the change in `series`, and the
    `residuals` of the two models side by side, the marginal one first.
    """
    changes = np.diff(levels, axis=0)
    others = [i for i in range(levels.shape[1]) if i != series]
    controls = _controls(changes, k)
    own = changes[k:, [series]]
    _, vectors = _canonical(
        changes[k:, others], levels[k:-1], np.hstack([controls, own])
    )
    beta = vectors[:, 0]
    x = np.column_stack([levels[k:-1] @ beta, controls, own[:, 0]])
    conditional = np.linalg.lstsq(x, changes[k:, others], rcond=None)[0]
    marginal = np.linalg.lstsq(controls, own, rcond=None)[0][:, 0]
    residuals = np.hstack(
        [own - controls @ marginal[:, None], changes[k:, others] - x @ conditional]
    )
    return {
        "beta": beta,
        "conditional": conditional,
        "marginal": marginal,
        "residuals": residuals,
    }


def _restricted_paths(
    levels: np.ndarray, k: int, series: int, model: dict, resamples: np.ndarray
) -> np.ndarray:
    """Data sets generated recursively from `model`, one for each row of `resamples`.

    `resamples` has shape `(n_paths, rows, series)`, residual rows laid out as in
    `model["residuals"]`. The first `k + 1` observations are the data's. Fed the
    model's own residuals in order, the recursion returns the data.
    """
    n, m = levels.shape
    n_paths = len(resamples)
    others = [i for i in range(m) if i != series]
    beta, conditional, marginal = model["beta"], model["conditional"], model["marginal"]
    paths = np.empty((n_paths, n, m))
    paths[:, : k + 1] = levels[: k + 1]
    steps = np.empty((n_paths, n - 1, m))
    steps[:, :k] = np.diff(levels, axis=0)[:k]
    for j in range(k, n - 1):
        lags = steps[:, j - k : j][:, ::-1].reshape(n_paths, -1)
        c = np.column_stack([np.ones(n_paths), lags])
        draw = resamples[:, j - k]
        own_step = c @ marginal + draw[:, 0]
        error_correction = paths[:, j] @ beta
        steps[:, j, series] = own_step
        steps[:, j][:, others] = (
            error_correction[:, None] * conditional[0]
            + c @ conditional[1:-1]
            + own_step[:, None] * conditional[-1]
            + draw[:, 1:]
        )
        paths[:, j + 1] = paths[:, j] + steps[:, j]
    return paths


def bootstrap_lr_weak_exogeneity(
    data: np.ndarray,
    k_ar_diff: int,
    series: int,
    n_boot: int,
    block: int,
    seed: int,
) -> dict:
    """Bootstrap p-value of the weak-exogeneity test, for one cointegrating relation.

    The restricted model, `alpha_i = 0`, is block-recursive: the change in series `i`
    on the controls (the marginal model), and the other changes on the error-correction
    term, the controls and that change (the conditional one). Both are fitted at the
    restricted maximum likelihood (`beta` from the conditional reduced-rank problem),
    their residuals are resampled in rows by the stationary bootstrap, which keeps the
    correlation between the two models and the serial dependence that is left, and
    `n_boot` data sets are generated recursively from the first `k_ar_diff + 1`
    observations. The p-value is `(1 + #{LR* >= LR}) / (n_valid + 1)` over the draws that
    have a statistic (Davison and Hinkley 1997, section 4.4; Cavaliere, Rahbek and Taylor 2012 for the
    bootstrap of cointegration tests). It does not rely on the chi-squared
    approximation, which is the point in the short samples.

    Parameters
    ----------
    block : mean block length of the stationary bootstrap.
    seed : seed of the bootstrap, so that the p-value is reproducible.

    Returns
    -------
    dict with `lr` (observed), `p`, `lr_boot` (the `n_boot` bootstrap statistics, NaN where a
    draw has none) and `n_valid` (the draws that have one).
    """
    levels = np.asarray(data, dtype=float)
    model = _restricted_model(levels, k_ar_diff, series)
    resamples = np.stack(
        [
            draw[0][0]
            for draw in StationaryBootstrap(
                block, model["residuals"], seed=seed
            ).bootstrap(n_boot)
        ]
    )
    paths = _restricted_paths(levels, k_ar_diff, series, model, resamples)
    lr = lr_weak_exogeneity(levels, k_ar_diff, series)["lr"]
    lr_boot = np.array([_draw_lr(path, k_ar_diff, series) for path in paths])
    return {
        "lr": lr,
        "p": draws.p_value(lr, lr_boot),
        "lr_boot": lr_boot,
        "n_valid": int(np.isfinite(lr_boot).sum()),
    }


def _draw_lr(path: np.ndarray, k_ar_diff: int, series: int) -> float:
    """The statistic of one simulated data set, or NaN if the draw is so extreme it has none."""
    try:
        return lr_weak_exogeneity(path, k_ar_diff, series)["lr"]
    except (ValueError, np.linalg.LinAlgError):
        return float("nan")


def rank_from_trace(trace: np.ndarray, critical: np.ndarray) -> int:
    """Cointegrating rank by the sequential trace rule.

    Test `r = 0`, then `r <= 1`, and so on, and stop at the first null that is
    not rejected: its index is the rank. A rejection further down the sequence
    after a non-rejection is ignored. That is the pre-registered rule, and the
    reason a later rejection cannot rescue a lower rank. A statistic or a critical value that
    is not finite is an error: no comparison with an undefined one is true, so the rule would run
    on to a higher rank, and an infinite critical value would stop it at the first null.

    Parameters
    ----------
    trace : statistics for the nulls `r <= 0, 1, ..., N - 1`.
    critical : the critical value for each of those nulls, at one level.

    Returns
    -------
    int from 0 to N; N means every null was rejected (full rank).
    """
    for name, values in (("trace statistics", trace), ("critical values", critical)):
        if not np.all(np.isfinite(values)):
            raise ValueError(f"the {name} {values} are not finite")
    for r, (stat, cv) in enumerate(zip(trace, critical, strict=True)):
        if stat <= cv:
            return r
    return len(trace)


def reinsel_ahn_factor(nobs: int, n_series: int, lags: int) -> float:
    """Reinsel and Ahn's small-sample scaling of the trace statistic.

    The corrected statistic is `(nobs - n_series * lags) / nobs` times the raw
    one, compared with the same asymptotic critical values. It shrinks the
    statistic, which the raw test over-states in short samples; Reinsel and Ahn
    (1992) and Johansen (2002) report the raw test's size at several times its
    nominal 5 per cent at T near 60.

    `lags` is the caller's choice, because the sources differ by one: some
    use `p = k_ar_diff + 1`, the levels-VAR order, while
    Hansen and Rahbek use `p - 1 = k_ar_diff`. Both are valid readings of a
    formula the original paper states for its own lag convention.
    """
    return (nobs - n_series * lags) / nobs
