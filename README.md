# Two mathematical research notes

**Yiming Tao · 陶奕名** · Independent, AI-assisted research · December 2026

## A linear remainder for the exact-one hypergraph problem

How large can a hypergraph be if every selection of edges covers at most $n$ vertices exactly once? For the extremal function $H(n)$ of Brian and Larson, the note proves

$$n\ln n-5n\ \leq\ H(n)\ \leq\ n\sum_{j=1}^n\frac1j.$$

The leading asymptotic was already known. The proof here gives an additive error bounded by a constant times $n$. The folder includes the proof, a deterministic constructor, two finite witnesses, and Lean source for parts of the argument. [Paper (PDF)](exact-one-hypergraphs/paper.pdf) · [Verification and sources](exact-one-hypergraphs/)

## Four seeds for 738 rational points

Andrew V. Sutherland published a genus-two curve with at least 738 rational points and a cubic-interpolation certificate with five starting abscissae. The second note regenerates the same 738 points from four. In Sutherland's coordinates, $\{0,-2/5,-1/5,5/2\}$ is the only successful four-seed set of maximum naive height at most five under the specified interpolation rule. The certificate and exhaustive height check use exact rational arithmetic. [Computational note (PDF)](genus2-four-seeds/paper.pdf) · [Certificate and verification](genus2-four-seeds/) · [Sutherland's original result](https://math.mit.edu/~drew/g2ratpoints738.html)

## Contributions and status

Yiming Tao initiated the project and authorized this public release. OpenAI Codex and auxiliary model runs performed the literature search, derivations, computations, verification work, and manuscript drafting. The two manuscripts are public research preprints without external peer review. Each folder documents its mathematical scope and credits its sources.

## 中文摘要

第一份稿件研究一个组合数学问题，给出了对已有渐近结果更精细的误差估计。第二份稿件研究一条已有 738 个有理点的曲线，给出了更小的起始数据，并穷举验证了指定坐标和规则下的最优性。陶奕名发起项目，推导、计算与文稿由 AI 辅助完成。两个目录分别提供论文、源文件与复核方法。

## Cite the preprints · 引用与检索

- 亏格 2 曲线上 738 个已知有理点的四起始值证书 · [Four seeds for 738 rational points on a genus-two curve](genus2-four-seeds/paper.pdf) · [BibTeX](genus2-four-seeds/citation.bib)
- 恰好覆盖一次的超图极值问题的线性余项 · [A linear remainder for the exact-one hypergraph problem](exact-one-hypergraphs/paper.pdf) · [BibTeX](exact-one-hypergraphs/citation.bib)

Search terms: genus-two rational points, four starting abscissae, cubic interpolation certificate, exact-one hypergraph, exactly-once coverage, linear additive remainder, 亏格二曲线有理点、四起始横坐标、恰好一次覆盖、超图极值。

## Persistent identifiers

Project initiator: [Yiming Tao · 陶奕名 (ORCID)](https://orcid.org/0009-0006-7843-4572). Both manuscripts are preprints.

- [Four seeds for 738 rational points on a genus-two curve](https://doi.org/10.6084/m9.figshare.35234524)
- [A linear remainder for the exact-one hypergraph problem](https://doi.org/10.6084/m9.figshare.35234545)