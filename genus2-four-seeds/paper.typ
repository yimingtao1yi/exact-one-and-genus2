#set document(title: "Four seeds for 738 rational points on a genus-two curve", author: "Yiming Tao")
#set page(paper: "a4", margin: (x: 25mm, top: 22mm, bottom: 21mm), numbering: "1")
#set text(font: ("Libertinus Serif", "Cambria"), size: 11.6pt, lang: "en")
#set par(justify: true, leading: 0.62em, spacing: 0.72em)
#show heading.where(level: 1): set text(size: 13.5pt)
#show heading: set block(above: 0.9em, below: 0.36em)
#show math.equation.where(block: true): set block(above: 0.62em, below: 0.62em)
#let pinned = "https://github.com/AndrewVSutherland2/g2ratpoints738/tree/32f1f72184c6c84ee92a78f1b0ff618f037f2d68"
#align(center)[
  #text(size: 23pt, weight: "semibold")[Four seeds for 738 rational points\ on a genus-two curve]
  #v(0.65em)
  #text(size: 13pt)[Yiming Tao · #text(font: ("Noto Serif SC", "SimSun"))[陶奕名]]
  #v(0.23em)
  6 December 2026
]
#v(0.45em)

*Abstract.* A. V. Sutherland exhibited 738 rational points on a genus-two curve and generated their 369 abscissae from five seeds by cubic interpolation. We give a four-seed certificate and show that in the published coordinates the least possible maximum height of four successful seeds is five. Exactly one quartet attains this height. Ordered rational identities certify the positive result. An exhaustive computation closes the remaining 494 quartets of height at most five.

= The curve and the result

Let $C$ be Sutherland's curve $y^2=f(x)$, where
$ f(x) &= 743425 x^6 - 16144220 x^5 + 60026500 x^4 + 172162750 x^3 \
       &quad + 40133975 x^2 - 46160230 x + 6838225. $
Write $X$ for the 369 abscissae tabulated in [1]. Each gives two distinct rational points. The leading coefficient of $f$ lies strictly between $862^2$ and $863^2$, so neither point at infinity is rational.

Start from a set $S$ of abscissae with rational ordinates. Choose four distinct elements $x_i$ of $S$ and any signs for their ordinates $y_i$. There is a unique polynomial $q$ of degree at most three with $q(x_i)=y_i$. The quotient
$ R(T) = (q(T)^2-f(T)) / (product_(i=1)^4 (T-x_i)) $
is quadratic. Adjoin its roots when they are rational and repeat. Write $"cl"(S)$ for the resulting closure. This rule uses four distinct abscissae at every step. Write $H(a/b)=max(abs(a), b)$ in lowest terms with $b>0$.

*Theorem.* Let $S_0 = {0, -2/5, -1/5, 5/2}$. Then $X subset.eq "cl"(S_0)$. Four is the minimum possible number of seeds under the stated rule. Among successful sets of four, the minimum of $max_(x in S) H(x)$ is five and $S_0$ is the unique set attaining that value in this model.

*Positive certificate.* The ordered file `certificate.json` contains 365 witnesses. Each specifies four previously obtained signed points, the coefficients of $q$, two residual abscissae and one new abscissa. For example, on the seed quartet the polynomial
$ q(x)=875x^3-8854x^2-8979x+2615 $
gives the factorization
$ q(x)^2-f(x)=22200 (x+23/3)(x+47/2) product_(s in S_0)(x-s). $
Thus the four initial abscissae already give $-23/3$ and $-47/2$. Checking all witnesses in order produces exactly the published set $X$. A seed of size at most three admits no first interpolation.

#pagebreak()
= Exhaustion of the small quartets

For $1 <= b <= 5$, $-5 <= a <= 5$ and $gcd(a,b)=1$, an exact square test on $f(a/b)$ leaves twelve abscissae,
$ -5/3, -3/2, -3/4, -1/2, -2/5, -1/5, 0, 1/4, 1/3, 1/2, 4/3, 5/2. $
They give $binom(12,4)=495$ unordered quartets. Start each run with one quartet. Test all eight sign patterns up to simultaneous negation, then test each newly available quartet. The search admits roots of any height and checks closure until the set stabilizes or reaches eleven elements. Only $S_0$ reaches eleven. The positive certificate extends that run to all 369 target abscissae.

For the exact test, write $q=q_3 T^3+q_2 T^2+q_1 T+q_0$ and $f=sum_(j=0)^6 f_j T^j$. Put $s=sum_i x_i$ and $t=sum_(i<j)x_i x_j$. The coefficients of $R=A T^2+B T+D$ follow by comparing the three highest powers,
$ A &= q_3^2-f_6, quad B=2q_3 q_2-f_5+A s, \
  D &= q_2^2+2q_3 q_1-f_4+B s-A t. $
Lagrange interpolation supplies $q_1,q_2,q_3$ as rational numbers. Since $A!=0$, the discriminant $B^2-4 A D$ determines whether both roots are rational. The computation tests its reduced numerator and denominator with integer square roots.

#align(center)[
  #table(
    columns: (auto, auto, auto, auto, auto),
    align: (left, center, center, center, center),
    inset: (x: 8pt, y: 3.5pt), stroke: none,
    table.hline(stroke: 0.5pt),
    [Terminal closure size], [4], [6], [8], [10],
    [Number of quartets], [440], [49], [4], [1],
    table.hline(stroke: 0.5pt),
  )
]

These 494 terminal sets have at most ten elements each. Across the scan of all 495 seeds, caching repeated work leaves 1,675 distinct interpolation quartets. Together with the positive certificate and $max_(x in S_0) H(x)=5$, this proves the height and uniqueness assertions. The minimum refers to the displayed affine coordinate on $C$. The total number of rational points on $C$ remains open.

= Reproducibility and contributions

Run `python verify.py` and `python height_five.py` in the accompanying directory with Python 3.9 or later. The first checks the sextic identity in every witness at seven distinct integers, which suffices by degree. The second repeats the exhaustive finite search. The README also gives commands for regenerating the certificate from $S_0$ with the pinned upstream engine and comparing the result directly with the original point list.

Yiming Tao initiated this project and authorized publication. Codex (OpenAI) derived the result, implemented the computations and verification, and drafted the note. Sutherland credits Claude Fable 5.2 with his original search and computations under his direction [1].

#block(above: 0.8em)[
  #text(size: 10pt)[\[1\] A. V. Sutherland. _A genus 2 curve with 738 rational points._ 18 November 2026. #link("https://math.mit.edu/~drew/g2ratpoints738.html")[Original note]. #link(pinned)[Versioned code and data].]
]
