"""Rational enclosures for two published statistics and 51 comparison marks.

Run: python3 -B exact_bounds.py [--all]
Tests: python3 -B -m unittest -v exact_bounds

Requires Python 3.10 or later. Only the standard library is used. All bounds and comparisons use
integers and fractions. No floating-point density, quadrature, or quantile
routine is used. These are interval computations, not a formal proof of the
distribution formulas. They check the printed values, not the source data.

Model:
* Science 270 (1995), 303, DOI 10.1126/science.270.5234.303. The F test is
  an upper-tail F(3,21) test. 0.01 is the boundary of the printed inequality.
* JASA 104 (1998), Tables I-IV, DOI 10.1121/1.423774. The reference model
  is an unadjusted two-sided Student t test with 7 df for each cell. The
  negative one-sided test for -3.17 is reported separately. Marks 'a' and
  'b' are interpreted as the strongest grade below 1% and 5%, respectively.
  Closed intervals of radius 0.005 allow either rule for exact rounding ties.

Derivation:
  For F(3,21), density proportional to sqrt(x)/(1+x/7)^12, substitute
  x=7*tan(theta)^2. The integrand becomes sin(theta)^2*cos(theta)^20.
  For t(7), density proportional to (1+x^2/7)^(-4), use x=sqrt(7)*tan(theta).
  For |t| the positive-half integrand is then cos(theta)^6.
  In both cases the limits after substitution are 0 and pi/2.

  C_n(theta) = integral from 0 to theta of cos(u)^(2n) du, C_0 = theta.
  Let y=tan(theta), q=y^2. Integration by parts gives
    2n*C_n = (2n-1)*C_(n-1) + y/(1+q)^n.
  Thus C_n = a_n*(theta + b_n(q)*y), a_0=1, b_0=0,
    a_n = (2n-1)*a_(n-1)/(2n), b_n = b_(n-1)+1/(2n*a_n*(1+q)^n).
  At pi/2 the added boundary terms tend to zero, so C_n = a_n*pi/2.
  For F, C_10-C_11 = (C_10 - y/(1+q)^11)/22.
  For |t| use C_3. Each CDF is its integral divided by its value at pi/2.
  The CDF is strictly increasing on the positive half-line. Its complement
  therefore decreases strictly. Quantile certification needs just two tail
  comparisons once candidate endpoints have been found.
"""
from fractions import Fraction as Q
from functools import lru_cache
from math import isqrt
from typing import NamedTuple
import argparse
import unittest
from source_check import read_filter_boundary


def check(condition, message):
    if not condition:
        raise ArithmeticError(message)


class Bounds(NamedTuple):
    lo: Q
    hi: Q

    def scale(self, k):
        a, b = k * self.lo, k * self.hi
        return Bounds(min(a, b), max(a, b))

    def plus(self, other):
        return Bounds(self.lo + other.lo, self.hi + other.hi)

    def outward(self, places=24):
        """Round outwards to rationals with denominator dividing 10**places."""
        base = 10**places
        a = (self.lo * base) // 1
        b = -((-self.hi * base) // 1)
        return Bounds(Q(a, base), Q(b, base))

    def show(self, places=16):
        def fixed(x):
            n = x * 10**places
            check(n.denominator == 1, "not a grid value")
            units, tail = divmod(abs(n.numerator), 10**places)
            sign = '-' if n < 0 else ''
            return f'{sign}{units}.{tail:0{places}d}'
        a, b = self.outward(places)
        return f'[{fixed(a)}, {fixed(b)}]'


def root(q):
    """Sandwich sqrt(q) by adjacent grid points using exact integer roots."""
    if q < 0:
        raise ValueError("negative radicand")
    grid = 10**32
    a = isqrt((q * grid**2) // 1)
    b = a if a*a == q * grid**2 else a + 1
    return Bounds(Q(a, grid), Q(b, grid))


def small_atan(z):
    """Two consecutive partial sums bracket atan(z) for |z| <= 1/2."""
    check(abs(z) <= Q(1, 2), "argument reduction failed")
    term, total = Q(z), Q(0)
    ratio = -z*z
    for k in range(40):
        total += term / (2*k + 1)
        term *= ratio
    other = total + term / 81
    return Bounds(min(total, other), max(total, other)).outward(30)


# Machin's identity, pi = 16 atan(1/5) - 4 atan(1/239).
PI = small_atan(Q(1, 5)).scale(16).plus(small_atan(Q(1, 239)).scale(-4))


def atan(x):
    """Monotone argument reduction using the reciprocal and angle sum."""
    if x < 0:
        return atan(-x).scale(-1)
    if x > 1:
        return PI.scale(Q(1, 2)).plus(atan(1/x).scale(-1))
    if x > Q(1, 2):
        return PI.scale(Q(1, 4)).plus(small_atan((x-1)/(x+1)))
    return small_atan(x)


def tail(q, n):
    y = root(q)
    theta = Bounds(atan(y.lo).lo, atan(y.hi).hi)
    a, b = Q(1), Q(0)
    for j in range(1, n+1):
        a *= Q(2*j-1, 2*j)
        b += 1/(2*j*a*(1+q)**j)
    if n == 10:
        b -= 1/(a*(1+q)**11)
    v = theta.plus(y.scale(b)).scale(2)
    # The exact numerator is nonnegative. Intersection is safe even when
    # its interval extends below zero near a vanishing CDF.
    check(PI.lo > 0 and v.hi >= 0, "invalid CDF bounds")
    lower = max(Q(0), 1 - v.hi / PI.lo)
    upper = min(Q(1), 1 - max(Q(0), v.lo) / PI.hi)
    check(lower <= upper, "empty probability interval")
    return Bounds(lower, upper).outward()


def as_q(x):
    if not isinstance(x, (int, str, Q)):
        raise TypeError("use decimal strings, integers, or fractions")
    return Q(x)


@lru_cache(maxsize=256, typed=True)
def f_upper(x):
    x = as_q(x)
    if x < 0:
        raise ValueError("F statistic must be nonnegative")
    return tail(x / 7, 10)


@lru_cache(maxsize=512, typed=True)
def t_two(x):
    x = as_q(x)
    return tail(x*x / 7, 3)


def quantile(sf, alpha, places=12):
    """Prove a strict bracket for the root of sf(x)=alpha on [0,8]."""
    alpha = as_q(alpha)
    grid = 10**places
    left, right = 0, 8*grid
    while right-left > 1:
        mid = (left + right) // 2
        p = sf(Q(mid, grid))
        if p.lo > alpha:
            left = mid
        elif p.hi < alpha:
            right = mid
        else:
            raise ArithmeticError("increase arithmetic precision for midpoint")
    a, b = Q(left, grid), Q(right, grid)
    check(sf(a).lo > alpha > sf(b).hi, "failed critical-value enclosure")
    return Bounds(a, b)


# Printed signed t statistics in hundredths, with superscripts. A dot denotes
# no mark. Rows: S sentences, V vowels, C consonants. Columns follow print.
TABLES = {
    'I':   ((726,476,-21), (877,333,-341), (85,411,241)),
    'II':  ((3219,8371,224,50), (1550,1049,-170,-317), (958,980,66,122)),
    'III': ((2224,2864,2758,3144,2127), (977,926,1115,864,1143),
            (74,433,656,943,228)),
    'IV':  ((998,920,327,209,-541), (1633,977,96,243,29),
            (1081,1035,314,229,-190)),
}
MARKS = {
    'I': ('aa.', 'abb', '.ab'),
    'II': ('aa..', 'aa.a', 'aa..'),
    'III': ('aaaaa', 'aaaaa', '.aaa.'),
    'IV': ('aab.a', 'aa.b.', 'aab..'),
}


def rounded_tail(v):
    """The full two-sided probability range for a rounded signed t in cents."""
    m = abs(v)*2
    return Bounds(t_two(Q(m+1, 200)).lo, t_two(Q(max(0, m-1), 200)).hi)


def grade(p):
    if p.hi < Q(1, 100):
        return 'a'
    if p.lo > Q(1, 100) and p.hi < Q(1, 20):
        return 'b'
    if p.lo > Q(1, 20):
        return '.'
    return '?'


def audit():
    for table, rows in TABLES.items():
        for row, values, marks in zip('SVC', rows, MARKS[table], strict=True):
            for col, (v, printed) in enumerate(zip(values, marks, strict=True), 1):
                p = rounded_tail(v)
                yield table, row, col, v, printed, grade(p), p


def criticals():
    for label, function, level, reported in [
        ('F(3,21), upper 1%', f_upper, Q(1,100), '4.874046'),
        ('t(7), two-sided 5%', t_two, Q(1,20), '2.365'),
        ('t(7), two-sided 1%', t_two, Q(1,100), '3.499'),
        ('t(7), one-sided 1%', t_two, Q(1,50), '2.998'),
    ]:
        bracket = quantile(function, level)
        radius = Q(1, 2*10**len(reported.split('.')[1]))
        check(Q(reported)-radius < bracket.lo <= bracket.hi < Q(reported)+radius,
              f"reference threshold {reported} not confirmed")
        yield label, reported, bracket


class TestExactBounds(unittest.TestCase):
    def narrow(self, p, low, high):
        self.assertTrue(Q(low) < p.lo <= p.hi < Q(high))
        self.assertLess(p.hi - p.lo, Q(1, 10**20))

    def test_constants_and_symmetry(self):
        self.narrow(PI, "3.141592653589793238462643383", "3.141592653589793238462643384")
        self.assertEqual(root(Q(49, 100)), Bounds(Q(7, 10), Q(7, 10)))
        a, b = root(Q(7))
        self.assertTrue(a*a < 7 < b*b)
        self.assertEqual(t_two('-3.17'), t_two('3.17'))
        self.assertEqual(t_two(0), Bounds(Q(1), Q(1)))
        self.assertEqual(f_upper(0), Bounds(Q(1), Q(1)))
        with self.assertRaises(ValueError):
            f_upper(-1)

    def test_reject_binary_float_even_after_cache_hit(self):
        for sf in (f_upper, t_two):
            sf(Q(1, 2))
            with self.assertRaises(TypeError):
                sf(0.5)

    def test_known_special_value(self):
        # Integrating cos^6(theta) from pi/4 to pi/2 and normalizing:
        # P(|T_7| >= sqrt(7)) = 1/2 - 22/(15*pi).
        v = tail(Q(1), 3)
        a, b = Q(1,2)-22/(15*PI.lo), Q(1,2)-22/(15*PI.hi)
        self.assertTrue(v.lo <= a <= b <= v.hi)

    def test_printed_statistics(self):
        self.narrow(f_upper('0.01'), '0.9985839601649330', '0.9985839601649331')
        self.narrow(t_two('-3.17'), '0.0157078488963061', '0.0157078488963062')
        self.narrow(t_two('-3.17').scale(Q(1,2)), '0.0078539244481530', '0.0078539244481531')
        p = rounded_tail(-317)
        self.assertTrue(Q('0.01559884') < p.lo < p.hi < Q('0.01581767'))
        self.assertTrue(p.hi / 2 < Q('0.01') < p.lo)

    def test_reference_quantiles(self):
        rows = list(criticals())
        self.assertEqual(len(rows), 4)
        for (_, _, p), expected in zip(rows, ['4.874046197000', '2.364624251592',
                                               '3.499483297350', '2.997951566868'], strict=True):
            self.assertEqual(p.lo, Q(expected))
            self.assertEqual(p.hi-p.lo, Q(1,10**12))

    def test_rounded_table(self):
        rows = list(audit())
        self.assertEqual(len(rows), 51)
        self.assertFalse(any(x[5] == '?' for x in rows))
        self.assertEqual([x[:6] for x in rows if x[4] != x[5]],
                         [('II', 'V', 4, -317, 'a', 'b')])
        for *_, v, printed, model, p in rows:
            exact = t_two(Q(v,100))
            self.assertTrue(0 < p.lo <= exact.lo <= exact.hi <= p.hi < 1)
            self.assertLess(exact.hi - exact.lo, Q(1,10**20))


def main(details=False):
    boundary = read_filter_boundary()
    print('Outward-rounded bounds. Exact rational comparisons precede formatting.')
    for label, p in [(f'F(3,21), upper tail at {boundary}', f_upper(boundary)),
                     ('t(7), two-sided at -3.17', t_two('-3.17')),
                     ('t(7), lower tail at -3.17', t_two('-3.17').scale(Q(1,2))),
                     ('t(7), two-sided with rounding', rounded_tail(-317)),
                     ('t(7), lower tail with rounding', rounded_tail(-317).scale(Q(1,2)))]:
        print(label, p.show())
    for label, rounded, bracket in criticals():
        print(label, bracket.show(12), 'rounds to', rounded)
    count = matches = 0
    print('Table row col  t*100  printed model  rounded-input two-sided p interval')
    for table, row, col, v, printed, model, p in audit():
        count += 1
        matches += (printed == model)
        if details or printed != model:
            print(f'{table:>4}  {row}  {col:>3}   {v:>5}     {printed}      {model}   {p.show()}')
    print(f'{matches}/{count} marks agree with the two-sided model.')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument('--all', action='store_true', help='print all 51 entries')
    main(parser.parse_args().all)
