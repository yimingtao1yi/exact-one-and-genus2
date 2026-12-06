"""Verify each rational identity and identify its 369 abscissae with the published list."""
from argparse import ArgumentParser
from fractions import Fraction
from functools import cache
from hashlib import sha256
import json
from math import isqrt, prod
from pathlib import Path

CURVE = (743425, -16144220, 60026500, 172162750, 40133975, -46160230, 6838225)
SEEDS = (Fraction(0), Fraction(-2, 5), Fraction(-1, 5), Fraction(5, 2))
PUBLISHED_X_SHA256 = "5a72bf48159dd1f2702a084588c12c6bb07b088fa113fed2a8dcadc48f8f7d3f"


def check(condition, message):
    if not condition:
        raise ValueError(message)


def evaluate(descending, x):
    result = 0
    for coefficient in descending:
        result = result * x + coefficient
    return result


@cache
def curve_value(x):
    return evaluate(CURVE, x)


def square_root(value):
    if value < 0:
        return None
    a, b = isqrt(value.numerator), isqrt(value.denominator)
    if a*a != value.numerator or b*b != value.denominator:
        return None
    return Fraction(a,b)


def check_step(step, known):
    xs = [Fraction(x) for x, _ in step["parents"]]
    ys = [Fraction(y) for _, y in step["parents"]]
    residual = [Fraction(x) for x in step["others"]]
    coeffs = tuple(Fraction(c) for c in reversed(step["cubic"]))
    target = Fraction(step["x"])
    check(len(xs) == 4 and len(set(xs)) == 4, "four distinct parent abscissae required")
    check(set(xs) <= known, "an alleged parent has not been derived")
    check(len(coeffs) == 4 and len(residual) == 2, "wrong polynomial or residual length")
    check(target in residual and target not in known, "target is missing or already known")
    for x,y in zip(xs,ys):
        check(y*y == curve_value(x) and evaluate(coeffs,x) == y, "invalid parent ordinate")
    # Two polynomials of degree at most six agree if they agree at seven distinct inputs.
    leading = coeffs[0]**2 - CURVE[0]
    check(leading != 0, "degenerate sextic intersection")
    roots = xs + residual
    for t in range(-3,4):
        left = evaluate(coeffs,t)**2 - curve_value(t)
        right = leading * prod(t - x for x in roots)
        check(left == right, "factorization failed")
    for x in residual:
        check(evaluate(coeffs,x)**2 == curve_value(x), "residual point is off the curve")
    known.add(target)


def verify(certificate, published=None):
    data = json.loads(Path(certificate).read_text(encoding="utf-8"))
    check(tuple(Fraction(c) for c in data["curve"]) == CURVE, "wrong curve")
    start = list(map(Fraction, data["start"]))
    check(len(start) == 4 and set(start) == set(SEEDS), "wrong starting values")
    known = set(start)
    check(all(square_root(curve_value(x)) is not None for x in known), "invalid starting point")
    check(len(data["witnesses"]) == 365, "expected 365 additional abscissae")
    for i, step in enumerate(data["witnesses"], start=1):
        try:
            check_step(step, known)
        except (TypeError, KeyError, ValueError, ZeroDivisionError) as err:
            raise ValueError(f"witness {i}: {err}") from err
    check(len(known) == 369, "wrong number of distinct abscissae")
    check(all(curve_value(x) > 0 for x in known), "a listed abscissa does not have two lifts")
    canonical = "".join(str(x) + "\n" for x in sorted(known)).encode("ascii")
    check(sha256(canonical).hexdigest() == PUBLISHED_X_SHA256, "published abscissa digest differs")
    if published:
        ref = set()
        for row in Path(published).read_text(encoding="utf-8").splitlines():
            if row.strip() and not row.lstrip().startswith("#"):
                a,b,c = map(int,row.split())
                x,y = Fraction(a,c), Fraction(b,c**3)
                check(y*y == curve_value(x), "invalid row in reference point file")
                ref.add(x)
        check(ref == known, "unequal sets of abscissae")
    return known


if __name__ == "__main__":
    ap = ArgumentParser(description=__doc__)
    ap.add_argument("certificate",nargs="?",default=Path(__file__).with_name("certificate.json"))
    ap.add_argument("--published",help="optional upstream data/points_738.txt for a set comparison")
    args = ap.parse_args()
    verify(args.certificate,args.published)
    print("Verified 4 seeds, 365 witnesses, 369 distinct abscissae, and 738 affine rational points.")
    print("Published abscissa set matches " + ("by direct comparison." if args.published else "its SHA-256 digest."))
