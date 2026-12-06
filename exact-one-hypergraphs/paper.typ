#set document(title: "A linear remainder for the exact-one hypergraph problem", author: "Yiming Tao (陶奕名), project initiator")
#set page(paper: "a4", margin: (top: 22mm, bottom: 21mm, x: 25mm),
  header: text(size: 8.2pt, fill: rgb("#555555"))[EXACT-ONE HYPERGRAPHS #h(1fr) RESEARCH PREPRINT],
  footer: context align(center, text(size: 9pt)[#counter(page).display()]))
#set text(font: ("Libertinus Serif", "Cambria"), size: 12pt, lang: "en")
#set par(justify: true, leading: 0.64em, spacing: 0.8em)
#set heading(numbering: "1.")
#show heading.where(level: 1): it => block(above: 1.0em, below: 0.52em, text(size: 15pt, weight: "bold", it))
#let prob = math.op("Pr")
#let expect = math.op("E")
#let lcmop = math.op("lcm")

#align(center)[
  #text(size: 22pt, weight: "bold")[A linear remainder for the\ exact-one hypergraph problem]
  #v(5pt)
  #text(size: 13pt)[Yiming Tao · #text(font: ("Noto Serif SC", "SimSun"))[陶奕名]]
  #v(2pt)
  #text(size: 9.5pt)[Independent research project · 6 December 2026]
]

#block(inset: (left: 10pt, right: 10pt, top: 5pt, bottom: 4pt))[
  *Abstract.* Let $H(n)$ be the largest number of vertices in a hypergraph without isolated vertices for which every selection of edges covers at most $n$ vertices exactly once. We prove $n ln n - 5n ≤ H(n) ≤ n h_n$, where $h_n$ is the harmonic number. This gives a uniform additive error of order $n$ in the previously known first-order asymptotic. The proof rounds the harmonic distribution on incidence supports. A random-subset minimum identifies where to remove mass so that all selections concentrate at once. We also characterize equality in the harmonic bound with a fixed number of edge labels and give an exact deterministic construction.
]

= The extremal question

If a family of edges is selected, a vertex counts precisely when it lies in one selected edge. For example, selecting two edges counts the vertices in their symmetric difference. The empty selection counts zero. Brian and Larson [1] define a partition of size $r$ by asking that $r$ vertices each lie in exactly one chosen edge. Thus the largest partition size is the maximum of this count over all selections. All hypergraphs here are finite. All logarithms are natural.

*Theorem 1.* For every integer $n ≥ 1$, writing $h_n = sum_(j=1)^n 1/j$, we have
$ n ln n - 5n ≤ H(n) ≤ n h_n ≤ n ln n + n. $
In particular $H(n)=n ln n+O(n)$. The coefficient of a possible linear term is left open.

Brian and Larson [1, Thm. 3.7 and Cor. 4.4] proved the harmonic upper bound and a binary recursive lower bound. Related dyadic constructions appear in graph theory [7] and radio networks [4]. The note elicited by Barreto and Price [2, Thm. 1.1] obtains a lower bound $c_t n ln n-O_t(n)$ for each fixed $t$, where $c_t=(h_t-1)/ln t$ tends to one. This establishes the leading asymptotic. Theorem 1 replaces the unspecified first-order error by an absolute linear bound. The proof uses a single growing set of edge labels and controls its rounding loss.

#text(size: 9.4pt)[*Contributions.* Yiming Tao initiated the project and authorized public release. OpenAI Codex carried out the mathematical derivation, implementation, machine checks, and preparation of this manuscript. This version has not undergone external peer review.]

#pagebreak()
= The harmonic distribution

Write $[m]= {1, dots, m}$. The incidence support of a vertex is the nonempty set $A subset.eq [m]$ of edge labels containing it. Distinct vertices may have identical supports. Let $a_A$ be their multiplicity, and let $X(S)$ count the vertices hit exactly once by $S subset.eq [m]$. A construction on indexed edges gives an ordinary hypergraph by discarding empty edges and retaining a single representative of each repeated edge. Every resulting selection has an original representative and every vertex remains covered.

For a fixed selection of size $s ≥ 1$ and a uniformly random support of size $k$, put
$ q_(s,k) = (s binom(m-s,k-1)) / binom(m,k). $
Use the convention $binom(a,b)=0$ for $b$ outside $0, dots, a$. Counting the single point of intersection gives this formula.

*Lemma 2.* Let $K$ be the minimum of a uniform $s$-subset of $[m]$. For $1 ≤ k,s ≤ m$,
$ q_(s,k)/k = binom(m-k,s-1)/binom(m,s) = prob(K=k),
  quad expect K = (m+1)/(s+1) ≤ m/s. $
*Proof.* Choosing the $s-1$ elements above the minimum gives its probability. The equality to $q_(s,k)/k$ follows by factorial cancellation, including the common zero cases. Summing tail probabilities gives
$ expect K = sum_(j=1)^m binom(m-j+1,s)/binom(m,s)
  = binom(m+1,s+1)/binom(m,s), $
by the hockey-stick identity. The final inequality follows from $s≤m$. #h(1fr) $square.stroked$

Thus $sum_k q_(s,k)/k=1$ for every nonempty selection. Assigning real mass $n/k$ uniformly to all supports of size $k$ makes every test exactly $n$ and the total mass $n h_m$. The same symmetric weights occur in the harmonic frames of [2, §4], with singletons supplied by the component blocks.

*Harmonic upper bound.* Pick an inclusion-minimal edge cover. Each of its $m$ edges has a private vertex, so choosing the whole cover counts at least $m$ vertices and $m≤n$. Restrict all incidences to the cover. A vertex of support size $k$ is counted by a uniform $s$-selection with probability $q_(k,s)$. By Lemma 2 with the roles of $s$ and $k$ interchanged, the sum over $s$ of these probabilities weighted by $1/s$ equals one. Summing over vertices therefore yields
$ abs(V) = sum_(s=1)^m (1/s) expect_(abs(S)=s) X(S) ≤ n h_m ≤ n h_n. $
The final inequality of Theorem 1 follows from $h_n≤1+ln n$. For an arbitrary family of $m$ edges, the bound in terms of $h_m$ is also Cervenjak et al.'s unique-coverage guarantee [5, Thm. 10], for which they give a polynomial-time algorithm.

#pagebreak()
= Simultaneous rounding

For $n≥25$, take $m=floor(n/25)$. For each $1≤k≤m$, draw exactly $b_k$ supports independently and uniformly from the $k$-subsets, where
$ d_k=(2/5) k^(-1/4), quad b_k=floor((n/k)(1-d_k)). $
Repetitions are allowed. The number of vertices $N=sum_k b_k$ is deterministic.

Fix a nonempty $S$ of size $s$. Its count is a sum of independent Bernoulli variables with mean $mu_s$. The reduction in its mean is large for selections that would otherwise be difficult to control. Indeed Lemma 2 and convexity of $x^(-1/4)$ give
$ mu_s ≤ n sum_(k=1)^m (1-d_k)q_(s,k)/k = n(1-expect d_K), $
$ expect d_K ≥ (2/5)(expect K)^(-1/4) ≥ (2/5)(s/m)^(1/4). $

For such a sum $X$ of mean $0<mu<n$, the exponential moment is at most $exp(mu(e^lambda-1))$ for every $lambda>0$. Markov's inequality with $lambda=ln(n/mu)$ gives
$ prob(X≥n) ≤ exp(-n ln(n/mu)+n-mu) ≤ exp(-(n-mu)^2/(2n)). $
For the last step use $-ln(1-z)-z≥z^2/2$ for $0≤z<1$, with $z=1-mu/n$. This follows by integration of $t/(1-t)≥t$; a zero mean gives zero failure probability directly. As $n≥25m$ and $2sqrt(x)≥2+ln x$ for $x≥1$, we have
$ (n-mu_s)^2/(2n) ≥ (2n)/25 sqrt(s/m) ≥ 2s sqrt(m/s) ≥ s(2+ln(m/s)). $
The last elementary inequality follows from $u≥1+ln u$ with $u=sqrt(x)$. There are at most $(e m/s)^s$ selections of size $s$. A union bound over all nonempty selections now gives
$ prob(exists S : X(S)≥n) ≤ sum_(s=1)^m e^(-s) < 1/(e-1) < 1. $
In particular an outcome is feasible. To count its vertices, use $sum_(k≥1) k^(-5/4)≤1+integral_1^∞ x^(-5/4) dif x=5$. The loss from rounding down is at most $m$, hence $N≥n h_m-2n-m$. Also $h_m≥1+integral_2^(m+1) dif x/x=1+ln((m+1)/2)$. Since $m+1>n/25$ and $m≤n/25$,
$ N > n ln n - (1+ln 50+1/25)n > n ln n-5n. $
The rational inequality $sum_(j=0)^8 (99/25)^j / j! > 50$ certifies $ln 50<99/25$. For $1≤n<25$ the claimed lower bound is negative. This proves Theorem 1. #h(1fr) $square.stroked$

#pagebreak()
= Equality for a fixed number of labels

Let $F_m(n)$ maximize $sum_A a_A$ over all nonnegative integer multiplicities on the nonempty subsets of $[m]$ subject to $X(S)≤n$ for every selection. Unused labels are permitted. The averaging identity on page 2 gives $F_m(n)≤n h_m$ without any assumption of minimality.

*Proposition 3.* For fixed $m,n≥1$, equality $F_m(n)=n h_m$ holds if and only if the least common multiple $lcmop(1,dots,m)$ divides $n$. If there is equality, the multiplicities on the labelled supports are unique and satisfy
$ a_A = n/(k binom(m,k)), quad k=abs(A). $

*Proof.* Each nonempty selection has positive weight in the averaging identity. Equality therefore forces $X(S)=n$ for every nonempty $S$. Write $Y_T=sum_(A supset.eq T) a_A$ for each nonempty $T$. The identity
$ X(S)= sum_(emptyset≠T subset.eq S) (-1)^(abs(T)-1) abs(T) Y_T $
holds vertex by vertex. A vertex with $j≥1$ hits contributes $sum_(i=1)^j (-1)^(i-1) i binom(j,i)$, which equals one for $j=1$ and zero for $j>1$ by differentiating $(1+x)^j$ at $x=-1$. A vertex with no hits contributes zero.

The displayed transform is triangular with a nonzero diagonal. The assignment $Y_T=n/abs(T)$ gives $X(S)=n$ by the binomial theorem and is therefore the unique solution. Integrality of $Y_T$ makes every integer from one through $m$ a divisor of $n$.

Conversely, when these divisibilities hold, all $Y_T=n/abs(T)$ are integers. Boolean-lattice inversion gives integral values for the multiplicities. For $k=abs(A)$ this inversion reads
$ a_A=n sum_(j=0)^(m-k)(-1)^j binom(m-k,j)/(k+j)
     =n integral_0^1 x^(k-1)(1-x)^(m-k) dif x = n/(k binom(m,k)). $
The final integral is the elementary beta integral for positive integer parameters, obtained by successive integration by parts. The multiplicities are positive and by Lemma 2 saturate every test. This proves both directions. #h(1fr) $square.stroked$

For example, with $m=3$ and $n=6$, take two copies of each singleton, one copy of each pair, and two copies of the triple. Every nonempty selection counts six of these eleven vertices. The denominators in Proposition 3 also agree with Farhi's identity for the least common multiple of a row of Pascal's triangle [6].

*Corollary 4.* With $L_m=lcmop(1,dots,m)$, eventually $F_m(n+L_m)=F_m(n)+L_m h_m$ for each fixed $m$. Indeed, adding the configuration at $L_m$ makes $n h_m-F_m(n)$ nonincreasing along each residue class. It is nonnegative, and its successive differences are integers since $L_m h_m$ is integral. Thus it stabilizes on each of the finitely many classes.

#pagebreak()
= Construction and reproducibility

The lower-bound construction can be made deterministic. Put $z_s=n/mu_s>1$, which is defined because $b_1>0$. At every partial assignment of the independent supports consider
$ Phi = sum_(emptyset≠S subset.eq [m]) expect[z_(abs(S))^(X(S)-n) divides "assigned supports"]. $
Initially $Phi<1$ by the exponential-moment calculation on page 3, before applying Markov's inequality. Every remaining uniform draw averages the potentials of its finitely many possible continuations. Choose a continuation of minimum potential. At termination $Phi<1$, whereas a selection with $X(S)≥n$ would contribute at least one. Each expectation is rational: a remaining draw of size $k$ contributes the factor $1+(z_s-1)q_(s,k)$. The algorithm is finite and uses exponential enumeration in the number of labels.

The companion Python program implements both sampling and deterministic construction. It computes each $b_k$ by an integer fourth-power comparison. A separate command exhausts all selections of the supplied support multiset. For the deterministic example $n=100$, it finds a maximum of 66 among all 15 nonempty selections on 133 vertices. One sample at $n=300$ has 629 vertices and maximum 231 over 4,095 selections. These examples check the format and the implementation; the proof on page 3 applies for every $n$.

The Lean companion verifies the finite identities of Lemma 2 and the abstract finite descent used in the deterministic construction. Its 17 audited declarations use standard Lean axioms. The specific potential, tail bounds and inversion argument are justified above. Whether $(H(n)-n ln n)/n$ converges remains a separate question.

#heading(numbering: none)[References]
#set text(size: 10.1pt)
#set par(leading: 0.53em, spacing: 0.57em)
\[1\] W. Brian and P. B. Larson. _Choosing between incompatible ideals._ European Journal of Combinatorics 96 (2021), 103349. #link("https://doi.org/10.1016/j.ejc.2021.103349")[doi:10.1016/j.ejc.2021.103349].

\[2\] GPT-5.4 Pro, elicited by K. Barreto and L. Price. _Harmonic t-ary constructions for hypergraphs with no large exact-one partition._ Epoch AI, 2026, §§4–7. #link("https://epoch.ai/files/open-problems/hypergraph-ramsey-gpt-5-4-pro-solution.pdf")[Manuscript] · #link("https://epoch.ai/frontiermath/open-problems/ramsey-hypergraphs")[problem and attribution].

\[3\] M. Ghaffari, B. Haeupler and M. Khabbazian. _A bound on the throughput of radio networks._ 2013, Lemma 2.2. #link("https://arxiv.org/abs/1302.0264")[arXiv:1302.0264].

\[4\] S. Attali, M. Parter, D. Peleg and S. Solomon. _Wireless expanders._ 2018, §4 and Lemma 4.4. #link("https://arxiv.org/abs/1802.07177")[arXiv:1802.07177].

\[5\] P. Cervenjak, J. Gan, S. W. Umboh and A. Wirth. _Maximum unique coverage on streams._ APPROX/RANDOM 2024, art. 25. #link("https://drops.dagstuhl.de/entities/document/10.4230/LIPIcs.APPROX/RANDOM.2024.25")[Conference paper]. References [3–5] study the same exactly-one objective in radio reception or maximum unique coverage, with different parameterizations.

\[6\] B. Farhi. _An identity involving the least common multiple of binomial coefficients and its application._ American Mathematical Monthly 116 (2009), 836–839. #link("https://arxiv.org/abs/0906.2295")[arXiv:0906.2295].

\[7\] J. Fox, P.-S. Loh and B. Sudakov. _Large induced trees in $K_r$-free graphs._ Journal of Combinatorial Theory, Series B 99 (2009), remark following Lemma 2. #link("https://arxiv.org/abs/0803.1637")[arXiv:0803.1637].
