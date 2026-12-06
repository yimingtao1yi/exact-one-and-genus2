# Four seeds for 738 rational points

The four rational numbers **0, −2/5, −1/5 and 5/2** generate the 369 published abscissae on Sutherland's genus-two curve by repeated cubic interpolation. Each abscissa lifts to two rational points. The original November 2026 certificate used five seeds. [Original note](https://math.mit.edu/~drew/g2ratpoints738.html)

Four is the minimum seed count for the rule requiring **four distinct known abscissae**. In the published coordinates the least possible maximum height of a successful four-element seed is **5**, with height defined as `max(|a|,b)` for `x=a/b` in lowest terms and `b>0`. The displayed quartet is the unique successful one among all 495 possibilities at height at most 5. The other 494 have full closures of size 4, 6, 8 or 10. The claim concerns the certificate for the existing points. Whether the curve has further rational points remains open.

Read the [computational note](paper.pdf) or its [Typst source](paper.typ).

## Verify locally

Python 3.9 or later suffices. Run the following commands in this directory.

```sh
python verify.py
python height_five.py
```

The first command checks 365 ordered witnesses in [the certificate](certificate.json) with rational arithmetic and checks the recovered point set against its reference digest. The second tries every rational abscissa of height at most 5, then tests the 495 four-element seeds. It admits new abscissae of any height and identifies the only quartet to reach eleven elements. The positive certificate carries that quartet through to all 369 published abscissae. Every other quartet reaches a terminal set.

| Number of abscissae in the terminal closure | Number of unsuccessful seeds |
| ---: | ---: |
| 4 | 440 |
| 6 | 49 |
| 8 | 4 |
| 10 | 1 |

## Regenerate from the four numbers

The following procedure uses the original closure engine and Node.js. The Python verification above works offline from this directory. To regenerate the certificate or compare sets directly, download the [pinned upstream source](https://github.com/AndrewVSutherland2/g2ratpoints738/tree/32f1f72184c6c84ee92a78f1b0ff618f037f2d68).

```sh
git clone https://github.com/AndrewVSutherland2/g2ratpoints738.git upstream
git -C upstream checkout --detach 32f1f72184c6c84ee92a78f1b0ff618f037f2d68
node regenerate.cjs upstream/closure.js regenerated.json
python verify.py regenerated.json --published upstream/data/points_738.txt
python upstream/check_witnesses.py regenerated.json
node regenerate.cjs upstream/closure.js --audit
```

The JavaScript driver checks the normalized source digest of `closure.js` before executing it. Its regenerated certificate uses the upstream version-1 JSON format. The Python verifier in this project checks each sextic identity by evaluating both sides at seven distinct integers. The upstream verifier checks polynomial coefficients directly. The optional `--audit` command checks the four terminal counts with independent upstream arithmetic and unrestricted interpolation.

## Contributions and provenance

Yiming Tao (陶奕名) initiated the project and authorized publication. Codex (OpenAI) derived and implemented the search and verification, carried out the computations, and drafted this note. Andrew V. Sutherland documented the curve, the original 738 points, the five-seed certificate, and the closure implementation. His account credits Claude Fable 5.2 with the underlying search and computations under his direction. The generated certificate uses the original format and engine. The original copyright and MIT notice accompany this package in [LICENSE.upstream](LICENSE.upstream). [Curve and attribution](https://math.mit.edu/~drew/g2ratpoints738.html) · [Upstream code and data](https://github.com/AndrewVSutherland2/g2ratpoints738/tree/32f1f72184c6c84ee92a78f1b0ff618f037f2d68)
