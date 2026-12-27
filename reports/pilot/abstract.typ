#import "template.typ": cnt, nums, longdate
#import "values.typ": pre, post, dec, sample-count

A settlement date identifies a trading session. It does not specify the hours over which an exchange measured a price. This thesis asks how much this distinction matters when measuring the daily association of Shanghai crude futures with Brent and West Texas Intermediate (WTI). It uses #cnt("panel_daily_rows") Shanghai sessions from #longdate("sample_start") to #longdate("sample_end"), split at the first common settlement after the 2026 disruption of shipping through the Strait of Hormuz.

A first-difference filter applied to log prices produces daily returns. A program calculates normalized cross-correlations on the original session grid, excludes contract switches and checks its lag convention against a signal with a known delay. A second calculation holds the Shanghai dates fixed. On #sample-count(pre) such dates before the disruption, the correlation with Brent was #dec(pre.zero) for the same session and #dec(pre.one) for the preceding Brent session. On #sample-count(post) dates afterward, the corresponding values were #dec(post.zero) and #dec(post.one). WTI showed the same ordering. Removing returns formed with carried Atlantic prices preserved it. This exploratory result identifies sensitivity to alignment. Daily settlements cannot distinguish a delayed response from differences in observation times.

A hedge offsets changes over the period in which it is held. Shifting a recorded return cannot deliver that offset. The fitted same-session Brent hedge removed about #calc.round(100*nums.hedge_brent_pre_he,digits:1) percent of the return variance before the split and #calc.round(100*nums.hedge_brent_post_he,digits:1) percent afterward. The variance left after hedging roughly tripled. Losses exceeded the pre-war 95 percent limits too often, while evidence of a change in long-run price adjustment remained inconclusive.

#v(0.5em)
*Keywords* — digital signal processing, cross-correlation, asynchronous sampling, crude oil futures, hedge effectiveness
