"""Exact finite checks for A linear remainder for the exact-one hypergraph problem.

Requires Python 3.10+ and only the standard library. Bit i denotes label i + 1.
"""

import argparse
import json
import random
from collections import Counter
from fractions import Fraction
from math import comb, factorial, lcm
from pathlib import Path


def choose(n, k):
    return comb(n, k) if 0 <= k <= n else 0


def layer_size(n, k):
    """Floor of n/k times (1 - (2/5) k^(-1/4)), using only integers."""
    lo, hi = 0, n // k + 1
    while hi - lo > 1:
        mid = (hi + lo) // 2
        remainder = n - k * mid
        if k * (5 * remainder) ** 4 >= (2 * n) ** 4:
            lo = mid
        else:
            hi = mid
    return lo


def sample(n, seed):
    if n < 25:
        raise ValueError("the layered construction uses n >= 25")
    m = n // 25
    rng = random.Random(seed)
    supports = Counter()
    for k in range(1, m + 1):
        for _ in range(layer_size(n, k)):
            mask = sum(1 << i for i in rng.sample(range(m), k))
            supports[mask] += 1
    return {
        "cap": n,
        "labels": m,
        "seed": seed,
        "supports": sorted(supports.items()),
    }


def deterministic(n):
    """De-randomize the paper's construction with exact conditional expectations."""
    if n < 25:
        raise ValueError("the layered construction uses n >= 25")
    m = n // 25
    masks = range(1, 1 << m)
    layers = {k: layer_size(n, k) for k in range(1, m + 1)}
    tilt, factors, initial = {}, {}, {}
    for s in range(1, m + 1):
        probabilities = {
            k: Fraction(s * choose(m - s, k - 1), comb(m, k)) for k in layers
        }
        mean = sum(layers[k] * probabilities[k] for k in layers)
        tilt[s] = Fraction(n, 1) / mean
        value = tilt[s] ** (-n)
        for k in layers:
            factors[s, k] = 1 + (tilt[s] - 1) * probabilities[k]
            value *= factors[s, k] ** layers[k]
        initial[s] = value
    potential = {mask: initial[mask.bit_count()] for mask in masks}
    require(sum(potential.values()) < 1, "initial failure bound")
    counts = Counter()
    for k, copies in layers.items():
        candidates = [a for a in masks if a.bit_count() == k]
        for _ in range(copies):
            for s_mask in masks:
                potential[s_mask] /= factors[s_mask.bit_count(), k]
            surcharge = {s: (tilt[s.bit_count()] - 1) * value
                         for s, value in potential.items()}
            def cost(candidate):
                return sum(value for s, value in surcharge.items()
                           if (s & candidate).bit_count() == 1)
            chosen = min(candidates, key=cost)
            counts[chosen] += 1
            for s in masks:
                if (s & chosen).bit_count() == 1:
                    potential[s] *= tilt[s.bit_count()]
    require(sum(potential.values()) < 1, "final failure bound")
    return {"cap": n, "labels": m, "supports": sorted(counts.items())}


def require(condition, message):
    if not condition:
        raise ValueError(message)


def verify_witness(record):
    m, n = record["labels"], record["cap"]
    require(type(m) is int and m > 0, "label count must be a positive integer")
    require(type(n) is int and n > 0, "cap must be a positive integer")
    supports = record["supports"]
    require(isinstance(supports, list) and supports, "empty support list")
    multiplicities = {}
    for mask, count in supports:
        require(type(mask) is int and 0 < mask < 1 << m, "invalid support mask")
        require(type(count) is int and count > 0, "invalid multiplicity")
        require(mask not in multiplicities, "duplicate entry for a support mask")
        multiplicities[mask] = count
    # No assumptions about the sampler, the seed, or the layer counts are needed.
    maximum, maximizer = 0, 0
    for selected in range(1, 1 << m):
        hits = sum(count for mask, count in multiplicities.items()
                   if (mask & selected).bit_count() == 1)
        if hits > maximum:
            maximum, maximizer = hits, selected
    require(maximum <= n, f"selection {maximizer} attains {maximum}, above cap {n}")
    return {
        "cap": n,
        "labels": m,
        "vertices": sum(multiplicities.values()),
        "nonempty_selections_checked": (1 << m) - 1,
        "largest_exact_one_count": maximum,
        "one_maximizing_selection_mask": maximizer,
    }


def check_layer_identities():
    pairs_checked = 0
    for m in range(1, 10):
        masks = range(1, 1 << m)
        for selected in masks:
            s = selected.bit_count()
            exact_one = Counter()
            minima = Counter()
            for mask in masks:
                k = mask.bit_count()
                if (mask & selected).bit_count() == 1:
                    exact_one[k] += 1
                if k == s:
                    minima[(mask & -mask).bit_length()] += 1
            for k in range(1, m + 1):
                require(exact_one[k] == s * choose(m - s, k - 1), "hit count")
                require(minima[k] == choose(m - k, s - 1), "minimum count")
                require(exact_one[k] * comb(m, s) ==
                        k * comb(m, k) * minima[k], "layer identity")
            require(sum(minima.values()) == comb(m, s), "minimum distribution")
            moment = sum(k * count for k, count in minima.items())
            require((s + 1) * moment == (m + 1) * comb(m, s), "mean minimum")
            pairs_checked += (1 << m) - 1
    return pairs_checked


def check_arithmetic():
    for n in range(25, 501):
        for k in range(1, n // 25 + 1):
            b = layer_size(n, k)
            t = n - b * k
            require(t >= 0 and k * (5 * t) ** 4 >= (2 * n) ** 4, "floor too large")
            t -= k
            require(t < 0 or k * (5 * t) ** 4 < (2 * n) ** 4, "floor too small")
    lower_exp = sum(Fraction(99, 25) ** j / factorial(j) for j in range(9))
    require(lower_exp > 50, "truncated exponential lower bound")
    for m in range(1, 13):
        denominators = [k * comb(m, k) for k in range(1, m + 1)]
        require(lcm(*denominators) == lcm(*range(1, m + 1)), "denominator lcm")
        n = lcm(*range(1, m + 1))
        for s in range(1, m + 1):
            hits = sum(s * choose(m - s, k - 1) * (n // denominators[k - 1])
                       for k in range(1, m + 1))
            require(hits == n, "equality construction")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest="command", required=True)
    sub.add_parser("self-test", help="enumerate the identities and check exact arithmetic")
    draw = sub.add_parser("sample", help="draw a candidate, with no assertion of feasibility")
    draw.add_argument("cap", type=int)
    draw.add_argument("--seed", type=int, required=True)
    draw.add_argument("--out", type=Path, required=True)
    exact = sub.add_parser("construct", help="use exact conditional expectations (exponential time)")
    exact.add_argument("cap", type=int)
    exact.add_argument("--out", type=Path, required=True)
    test = sub.add_parser("verify", help="exhaust all 2^m - 1 nonempty selections")
    test.add_argument("file", type=Path)
    args = parser.parse_args()
    if args.command in ("sample", "construct"):
        record = sample(args.cap, args.seed) if args.command == "sample" else deterministic(args.cap)
        args.out.write_text(json.dumps(record, indent=2) + "\n", encoding="utf-8")
    elif args.command == "verify":
        data = json.loads(args.file.read_text(encoding="utf-8"))
        print(json.dumps(verify_witness(data), indent=2))
    else:
        pairs = check_layer_identities()
        check_arithmetic()
        print(f"Verified {pairs:,} ordered pairs of nonempty masks for m = 1,...,9.")
        print("Verified integer floors for n = 25,...,500, the exponential bound,")
        print("and the symmetric equality construction for m = 1,...,12.")


if __name__ == "__main__":
    main()
