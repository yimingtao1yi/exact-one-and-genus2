"""Exhaust the 495 starting quartets of naive height at most five over Q."""
from collections import Counter
from fractions import Fraction as Q
from functools import cache
from itertools import combinations
from math import gcd, prod
from pathlib import Path
from verify import CURVE, SEEDS, check, curve_value, square_root, verify


@cache
def ordinate(x):
    y = square_root(curve_value(x))
    check(y is not None, "a generated point is off the curve")
    return y


@cache
def residuals(xs):
    """Try all sign patterns modulo simultaneous negation for four distinct abscissae."""
    total = sum(xs)
    pair_sum = sum(a*b for a,b in combinations(xs,2))
    pieces = []
    for i,x in enumerate(xs):
        den = prod(x-z for j,z in enumerate(xs) if i != j)
        scale = ordinate(x)/den
        others_sum = total-x
        # Descending cubic, quadratic and linear coefficients in the Lagrange basis.
        pieces.append((scale, -scale*others_sum, scale*(pair_sum-x*others_sum)))
    found = set()
    for signs in range(8):
        q3,q2,q1 = pieces[0]
        for i,(a,b,c) in enumerate(pieces[1:]):
            sign = -1 if signs & (1 << i) else 1
            q3 += sign*a
            q2 += sign*b
            q1 += sign*c
        # Highest three coefficients of (q²-f)/prod(X-x). Exact polynomial
        # divisibility follows from q(x_i) = +/-y_i at the four distinct x_i.
        A = q3*q3 - CURVE[0]
        B = 2*q3*q2 - CURVE[1] + A*total
        C = q2*q2 + 2*q3*q1 - CURVE[2] + B*total - A*pair_sum
        check(A != 0, "the leading coefficient of f is not a rational square")
        d = square_root(B*B-4*A*C)
        if d is not None:
            found.add((-B+d)/(2*A))
            found.add((-B-d)/(2*A))
    return frozenset(found)


def close_until_eleven(seed):
    known = set(seed)
    tested = set()
    while True:
        extended = set()
        for quartet in combinations(sorted(known),4):
            if quartet in tested:
                continue
            tested.add(quartet)
            extended.update(residuals(quartet))
        if extended <= known:
            return known, False
        known.update(extended)
        if len(known) >= 11:
            return known, True


def run():
    good = frozenset(SEEDS)
    small = sorted({Q(a,b) for b in range(1,6) for a in range(-5,6)
                    if gcd(a,b)==1 and square_root(curve_value(Q(a,b))) is not None})
    check(len(small)==12, "unexpected number of small rational abscissae")
    winners, losses = set(), Counter()
    for q in combinations(small,4):
        end, reached_eleven = close_until_eleven(q)
        if reached_eleven:
            winners.add(frozenset(q))
        else:
            losses[len(end)] += 1
    check(winners == {good}, "the certified quartet is not the sole one to reach eleven abscissae")
    verify(Path(__file__).with_name("certificate.json"))
    check(sum(losses.values())==494,"not all remaining quartets were classified")
    print("Small abscissae:", ", ".join(map(str,small)))
    print("Unique winning quartet among 495:", ", ".join(str(x) for x in SEEDS))
    print("Terminal closure size -> number of unsuccessful quartets:",dict(sorted(losses.items())))
    print("Distinct interpolation quartets tested in the complete scan:",residuals.cache_info().misses)


if __name__=="__main__":
    run()
