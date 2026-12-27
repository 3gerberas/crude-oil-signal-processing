#import "values.typ": pre, post, term, dec, sample-count
#import "template.typ": nums
#let share(r) = calc.round(100*float(r)*float(r),digits:1)
#let full = term("Brent","Post-break",0)

=== What the Alignment Experiment Measures

Consider an engineer asked to reconcile two statements about Brent. The best alignment after the closure gives a correlation of #dec(post.one). Yet the fitted hedge removes only #share(full.r) percent of the variation in the Shanghai return. The two statements use different pairs of measurements. @eq-projection allows the discrepancy to be traced through two changes, first in the sample and then in the time index.

Start with all #sample-count(full) eligible returns. The correlation on those dates is #dec(full.r). Now require an admissible preceding observation as well, keeping the same date on both sides of every pair. This leaves #sample-count(post) dates and changes the coefficient to #dec(post.zero). Its square corresponds to #share(post.zero) percent of the variance on that subset. Thus the loss of dates alone makes little difference to the fitted share in this example.

Next keep those #sample-count(post) Shanghai observations fixed and replace each Brent observation with its predecessor. The square of the resulting coefficient is #share(post.one) percent. This larger number describes a fit to past Brent changes. To see the difficulty in interpreting it as protection, take the first date in a pair. By the time the later Shanghai return is measured, the earlier Brent gain or loss has already occurred. A position opened for the later interval earns the change over that interval. The earlier gain cannot be reassigned to it.

The same distinction applies before the disruption. On the matched dates the fitted share is #share(pre.zero) percent for concurrent rows and #share(pre.one) percent for displaced rows. This pattern was already present in the longer record. A comparison of the two market clocks is therefore relevant even in the absence of the closure.

=== What a Finer Measurement Would Resolve

The experiments establish which recorded samples line up most closely and show how sensitive the answer is to the observation rule. They leave two explanations open. Both prices might respond quickly while entering the settlement records on different dates. Alternatively, some information might reach one market later. The example in @sec-control-results generates the first pattern without any delay in the underlying process. It therefore provides a counterexample to reading the peak as a response time.

A direct follow-up would retain transaction times in a common time zone and construct two records for each contract. One would reproduce the published settlement window. The other would measure changes between common endpoints during overlapping trading hours. The comparison would hold contract months, currency conversion and eligible dates fixed. Dates without a fresh trade near a required endpoint would be marked separately, with the age of the last observation reported. Filling every such gap would reintroduce the very timing difference under investigation.

If the peak moved toward zero under common endpoints, this would indicate sensitivity to the observation windows. If it persisted, the next checks would concern the age of the quotes, liquidity and the order in which news reached the markets. Neither outcome could establish a causal direction from a correlation alone. The daily archive supports the first stage of this investigation and sets a limit on the claims that can be made from it.
