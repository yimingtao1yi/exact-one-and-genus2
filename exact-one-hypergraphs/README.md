# A linear remainder for the exact-one hypergraph problem

**Yiming Tao · 陶奕名** · Project initiator · 6 December 2026

For a finite hypergraph without isolated vertices, select any subfamily of edges and count vertices lying in exactly one selected edge. Let $H(n)$ maximize the number of vertices when every selection counts at most $n$. This note proves $n\ln n-5n\leq H(n)\leq n h_n$ for every positive integer $n$, where $h_n$ is the $n$th harmonic number. It also characterizes when the fixed-label harmonic bound is attained and gives a deterministic construction. [Read the paper](paper.pdf) · [Typesetting source](paper.typ)

Brian and Larson established the harmonic upper bound. The earlier harmonic-frame construction established $H(n)\sim n\ln n$. The contribution addressed here is the linear additive remainder. A randomized construction on a growing set of edge labels gives each support size a different reduction in its expected mass. The proof bounds the probability of any selection breaking the cap and then removes the randomness by conditional expectations. The normalized error's limiting value remains open in this note. [Brian–Larson](https://doi.org/10.1016/j.ejc.2021.103349) · [Earlier harmonic-frame result](https://epoch.ai/files/open-problems/hypergraph-ramsey-gpt-5-4-pro-solution.pdf) · [Literature and proof audit](review.md)

## Reproduce the checks

Run from this directory using Python 3.10 or later. All arithmetic in the deterministic constructor and verifier is exact. No Python packages are required.

~~~sh
python verify.py self-test
python verify.py verify witness-100.json
python verify.py verify witness-300.json
python verify.py construct 100 --out regenerated-100.json
python verify.py verify regenerated-100.json
~~~

| Construction | Cap | Labels | Vertices | Nonempty selections checked | Maximum exactly-once count |
| --- | ---: | ---: | ---: | ---: | ---: |
| Conditional expectations | 100 | 4 | 133 | 15 | 66 |
| Sampled supports | 300 | 12 | 629 | 4,095 | 231 |

The deterministic constructor enumerates candidate supports and selections. It is intended for small demonstrations. The sampler scales further, while the independent feasibility test still exhausts all $2^m-1$ nonempty selections. In a witness file, each pair is an integer support mask and its multiplicity. The least significant bit denotes label 1. A sample can be reproduced on CPython 3.12 with the following command.

~~~sh
python verify.py sample 300 --seed 20261206 --out regenerated-300.json
~~~

The self-test enumerates all 347,489 ordered pairs of nonempty masks with 1 to 9 labels and checks the layer identity, its normalization, and the first moment. It also checks integer rounding through $n=500$, a rational bound on $\ln 50$, and the equality construction through 12 labels.

## Lean and the mathematical proof

Use Lean 4.19.0 from this directory. The file imports the standard library and requires no mathlib download.

~~~sh
lean --trust=0 -DwarningAsError=true LayerWeights.lean
~~~

The Lean development checks the finite counting identities, the distribution of a random subset's minimum and its expectation after clearing denominators, and a general finite descent principle for derandomization. The written proof supplies the specific potential, Jensen's inequality, the concentration estimate, the sum over all selections, and the fixed-label equality argument. [Lean source](LayerWeights.lean) · [Strict run and axiom audit for 17 declarations](lean-audit.txt) · [Full proof](paper.pdf)

The manuscript was typeset with Typst 0.15.2. To rebuild, run the following command with an available Chinese serif font for the byline.

~~~sh
typst compile paper.typ paper.pdf
~~~

## Provenance

Yiming Tao initiated the project and authorized public release. OpenAI Codex derived and wrote the argument, prepared the programs, and ran the checks. A separate model run audited the proof and prior work. This version is a public research preprint and has not been peer reviewed.
