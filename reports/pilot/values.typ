#import "template.typ": commas
#let cfg = json("tables/numbers.json")
#let profiles = csv("tables/T37_lags.csv", row-type: dictionary)
#let contrasts = csv("tables/T38_paired.csv", row-type: dictionary)
#let control = csv("tables/T39_control.csv", row-type: dictionary)
#let term(name, period, k, mode: "Base") = profiles.find(s => s.channel == name and s.period == period and s.mode == mode and int(s.lag) == k)
#let dec(v) = {
  let x = float(v)
  let raw-n = str(int(calc.round(calc.abs(x)*1000)))
  let n = "0" * (4 - raw-n.len()) + raw-n
  (if x < 0 and n != "0000" { "−" } else { "" }) + n.slice(0,-3) + "." + n.slice(-3)
}
#let pre = contrasts.find(s => s.channel == "Brent" and s.period == "Pre-war" and s.mode == "Base")
#let post = contrasts.find(s => s.channel == "Brent" and s.period == "Post-break" and s.mode == "Base")
#let sample-count(s) = commas(s.n)
#assert(contrasts.len() == 8 and profiles.len() == 8*(2*cfg.dsp_max_lag+1))
#assert(control.sorted(key: r => float(r.r)).last().lag == "2")
#for row in contrasts {
  let sub = profiles.filter(x => x.channel == row.channel and x.period == row.period and x.mode == row.mode)
  let peak = sub.sorted(key: r => float(r.r)).last()
  assert(peak.lag == "1" and peak.n == row.n and peak.r == row.one and float(row.low)>0)
}
