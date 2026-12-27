"""The documentation and the layout still describe the repository.

Every check is over a closed set: a list of modules, of stages, of ignore rules or of files.
"""

from __future__ import annotations

import ast
import re
import subprocess

import pytest

import config
from src.run_all import STAGES

#: Folders whose contents never enter git: licensed data, copyright, answer keys.
LOCAL_ONLY = (
    "data/raw",
    "data/interim",
    "data/processed",
    "data/frozen",
    "docs/papers/precedented_papers",
    "docs/papers/paper_summaries",
    "docs/learning/text_books",
    "docs/learning/keys",
    "reports/references",
)


LINK = re.compile(r"\[[^\]]*\]\(([^)]+)\)")


TABLE_ROW = re.compile(r"^\| `(\w+)` \|", re.MULTILINE)


CODE_SPAN = re.compile(r"`[^`]*`")


def git(*args: str) -> str:
    """Run git in the repository root and return its stdout."""
    return subprocess.run(
        ["git", *args], cwd=config.ROOT, capture_output=True, text=True, check=True
    ).stdout


def tracked(pattern: str) -> list[str]:
    """Paths git tracks under `pattern`."""
    return git("ls-files", pattern).split()


def ignored(path: str) -> bool:
    """Whether `.gitignore` covers `path`. The path need not exist.

    `--no-index` is load-bearing. Without it `git check-ignore` reports any
    *tracked* file as not ignored whatever the rules say, so an assertion about
    a committed file would hold however `.gitignore` changed.
    """
    done = subprocess.run(
        ["git", "check-ignore", "--no-index", "-q", path], cwd=config.ROOT, check=False
    )
    return done.returncode == 0


def read(name: str) -> str:
    """The text of a file, relative to the repository root."""
    return (config.ROOT / name).read_text(encoding="utf-8")


def modules(package: str) -> set[str]:
    """The modules `package` actually holds, `__init__` aside."""
    return {p.stem for p in (config.ROOT / package).rglob("*.py")} - {"__init__"}


def section(number: int) -> str:
    """The numbered section of ARCHITECTURE.md, up to the next heading of its level."""
    text = read("ARCHITECTURE.md").split(f"\n## {number}. ", 1)[1]
    return text.split("\n## ", 1)[0]


def documented_packages() -> dict[str, tuple[set[str], set[str]]]:
    """The modules and the allowed imports of each package, from the table of section 3."""
    table = {}
    for line in section(3).splitlines():
        if row := TABLE_ROW.match(line):
            held, imports = (
                set(re.findall(r"`(\w+)`", cell)) for cell in line.split("|")[2:4]
            )
            table[row[1]] = (held, imports)
    return table


def test_markdown_links_resolve():
    """Every relative link in a committed .md file points at something.

    This is the check that catches a rename. `docs/plan/new_proposal.md` became
    `PROPOSAL.md` across 21 files; two of the links to it were in README.md.

    Inline code is stripped first. A link inside backticks is a sample of link
    syntax, not a link: this test failed on its own decision-log entry, which
    cites the shape of the thing it matches.
    """
    broken = []
    for name in tracked("*.md"):
        path = config.ROOT / name
        for number, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
            for target in LINK.findall(CODE_SPAN.sub(" ", line)):
                target = target.split("#", 1)[0].strip()
                if not target or "://" in target or target.startswith("mailto:"):
                    continue
                if not (path.parent / target).exists():
                    broken.append(f"{name}:{number} -> {target}")
    assert not broken, "links pointing at nothing:\n" + "\n".join(broken)


def test_every_module_is_documented():
    """ARCHITECTURE.md section 3 lists the modules of each package, no more and no fewer."""
    listed = {package: held for package, (held, _) in documented_packages().items()}
    actual = {package: modules(f"src/{package}") for package in LAYERS}
    assert listed == actual | {"core_lib": modules("core_lib")}


def test_the_documented_imports_are_the_ones_that_are_checked():
    """The last column of the table is `LAYERS`, which the import test below holds the code to."""
    documented = {
        package: imports for package, (_, imports) in documented_packages().items()
    }
    assert documented == LAYERS | {"core_lib": set()}


def test_every_stage_is_documented():
    """The registered stages are exactly the ones ARCHITECTURE.md section 4 lists."""
    listed = TABLE_ROW.findall(section(4))
    assert len(listed) == len(set(listed))
    assert set(listed) == set(STAGES)


@pytest.mark.parametrize("folder", LOCAL_ONLY)
def test_local_only_folder_never_enters_git(folder):
    """Licensed data, copyrighted PDFs and answer keys stay out of the repository.

    The probe is a file *inside* the folder, not the folder itself: a pattern
    ending in a slash does not match a directory git cannot see, so probing
    `data/frozen` reports "not ignored" only because the folder does not exist
    yet.
    """
    assert ignored(f"{folder}/probe.txt"), f"{folder} is not covered by .gitignore"
    assert not tracked(folder), f"tracked under {folder}: {tracked(folder)}"


def test_the_manifest_is_the_one_committed_data_file():
    """`data/log/` is ignored apart from the manifest, which is the provenance record."""
    assert ignored("data/log/2026-09-27/download_194549Z.jsonl")
    assert not ignored("data/log/MANIFEST.csv")
    assert tracked("data/log/MANIFEST.csv") == ["data/log/MANIFEST.csv"]


def test_every_table_file_named_in_code_notebooks_and_typst_exists():
    """A renamed table must not leave a stale name behind in a place no other test reads.

    Renaming two tables in the original study left a notebook reading a file name that
    no longer existed, and nothing noticed. This scans the sources that name a table file
    and requires each name to be a file in `reports/thesis/tables/`.
    """
    sources = [
        *config.ROOT.glob("src/**/*.py"),
        *config.ROOT.glob("tests/**/*.py"),
        *config.ROOT.glob("notebooks/*.ipynb"),
        *config.ROOT.glob("reports/thesis/*.typ"),
    ]
    existing = {p.name for p in config.TABLES.glob("T[0-9][0-9]_*.csv")}
    named = {
        (p.name, name)
        for p in sources
        for name in re.findall(r"T[0-9]{2}_[a-z0-9_]+\.csv", p.read_text("utf-8"))
    }
    assert {pair for pair in named if pair[1] not in existing} == set()


#: Which sibling packages each `src` package may import, in the order of the data flow.
LAYERS = {
    "common": set(),
    "ingest": {"common"},
    "description": {"common"},
    "cointegration": {"common"},
    "breaks": {"common", "ingest", "description", "cointegration"},
    "tar": {"common", "cointegration"},
    "robustness": {"common", "ingest", "cointegration", "breaks", "risk", "signals"},
    "risk": {"common", "cointegration"},
    "signals": {"common", "cointegration", "risk"},
}


def imported_packages(path) -> set[str]:
    """The `src` sub-packages a file imports from, however the import is spelled."""
    found: set[str] = set()
    for node in ast.walk(ast.parse(path.read_text(encoding="utf-8"))):
        if isinstance(node, ast.ImportFrom) and node.module:
            parts = node.module.split(".")
            if parts[0] == "src" and len(parts) > 1:
                found.add(parts[1])
            elif node.module == "src":
                found |= {a.name for a in node.names}
        elif isinstance(node, ast.Import):
            found |= {
                a.name.split(".")[1] for a in node.names if a.name.startswith("src.")
            }
    return found & set(LAYERS)


def test_src_packages_import_only_from_the_layers_below_them():
    """A package imports only from itself and the packages ARCHITECTURE.md lists for it.

    Pinned because the split into packages is only worth having while it stays acyclic.
    Without this, one convenient import from `breaks` into `ingest` is enough to make the
    packages a folder layout rather than a dependency order.
    """
    src = config.ROOT / "src"
    assert {p.name for p in src.glob("*.py")} == {"__init__.py", "run_all.py"}
    assert {
        p.name for p in src.iterdir() if p.is_dir() and p.name != "__pycache__"
    } == set(LAYERS)
    breaches = [
        f"{path.relative_to(config.ROOT)} imports {sorted(used - LAYERS[package] - {package})}"
        for package in LAYERS
        for path in sorted((src / package).glob("*.py"))
        if (used := imported_packages(path)) - LAYERS[package] - {package}
    ]
    assert not breaches, "\n".join(breaches)


def test_core_lib_imports_neither_src_nor_config():
    """A method in `core_lib` knows nothing about the thesis, so it can be used on any series."""
    forbidden = re.compile(r"^\s*(?:from|import) (?:src|config)\b", re.MULTILINE)
    files = sorted((config.ROOT / "core_lib").glob("*.py"))
    assert files
    assert [p.name for p in files if forbidden.search(p.read_text("utf-8"))] == []


def test_every_test_file_sits_in_the_folder_of_the_module_it_tests():
    """`tests/<package>/test_<module>.py` tests `<package>/<module>.py`.

    Pinned so the folders stay a mirror of `src/` and `core_lib/` and not a second place to
    look things up. A file at the top is allowed only if it belongs to no package, and test
    names must be unique because the folders carry no `__init__.py`.
    """
    tests = config.ROOT / "tests"
    top = {p.name for p in tests.glob("*.py")}
    assert top == {
        "conftest.py",
        "simulated.py",
        "test_claims.py",
        "test_repo.py",
        "test_run_all.py",
        "test_simulated.py",
        "test_tables.py",
        "test_thesis_pdf.py",
    }
    homeless = []
    for folder in sorted(
        p for p in tests.iterdir() if p.is_dir() and p.name != "__pycache__"
    ):
        home = config.ROOT / (
            "core_lib" if folder.name == "core_lib" else f"src/{folder.name}"
        )
        assert home.is_dir(), f"tests/{folder.name} mirrors nothing"
        homeless += [
            f"tests/{folder.name}/{p.name}"
            for p in sorted(folder.glob("*.py"))
            if not (home / f"{p.name.removeprefix('test_')}").exists()
        ]
    assert not homeless, f"test files with no module beside them: {homeless}"
    names = [p.name for p in tests.rglob("test_*.py")]
    assert len(names) == len(set(names))


def test_every_figure_and_table_the_manuscript_loads_is_committed():
    """F10, F11 and F12 were generated and used for a day without being added to git, so a fresh
    clone could not build the thesis."""
    wanted = set()
    for path in config.THESIS.glob("*.typ"):
        text = path.read_text()
        direct = r"""(?:image|csv|json|bibliography)\("([^"]+\.\w+)\""""
        wanted |= set(re.findall(direct, text))
        # Some chapters load a table with rows("T38_matched_contrast").
        wanted |= {
            f"tables/{name}.csv" for name in re.findall(r'\brows\("(\w+)"', text)
        }
    known = {"figures/F10_headline_comparison.svg", "tables/numbers.json"}
    assert known | {"tables/T38_matched_contrast.csv"} <= wanted
    committed = set(tracked("reports/thesis"))
    assert {n for n in wanted if f"reports/thesis/{n}" not in committed} == set()
