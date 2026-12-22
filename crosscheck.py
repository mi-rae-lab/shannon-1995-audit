"""Secondary numerical check using floating-point Simpson quadrature.

This shares the distribution assumptions with exact_bounds.py but uses numerical
integration, not the cosine recurrence. The tolerance is a diagnostic only.
The rational implementation makes all decisions about the printed marks.
"""
import csv
from math import pi, sin, cos, sqrt, atan, fsum, gamma
from pathlib import Path
from source_check import read_filter_boundary

def simpson(fn, hi, n=4096):
    h = hi/n
    return h/3*fsum((1 if i==0 or i==n else 2+2*(i%2))*fn(h*i) for i in range(n+1))

def f_sf(x):
    beta = gamma(1.5)*gamma(10.5)/gamma(12)
    area = simpson(lambda u: 2*sin(u)**2*cos(u)**20, atan(sqrt(x/7)))
    return 1-area/beta

def t_p(t):
    # Directly integrate the short arc for the upper tail to avoid cancellation.
    return simpson(lambda z: sin(z)**6, atan(sqrt(7)/abs(t)))*32/(5*pi) if t else 1.

def critical(sf, tail):
    lo, hi = 0., 10.
    for _ in range(60):
        mid=(lo+hi)/2
        if sf(mid)>tail:
            lo=mid
        else:
            hi=mid
    return (lo+hi)/2

def records(file):
    with (Path(__file__).parent/'results'/file).open(newline='') as f:
        return list(csv.DictReader(f))

def compare(x, lo, hi, tol):
    dist = max(float(lo)-x, x-float(hi), 0.)
    if not dist <= tol:
        raise ArithmeticError((x,lo,hi,dist))
    return dist

def main():
    boundary = read_filter_boundary()
    rows = records('tests_1998.csv')
    if len(rows)!=51:
        raise ValueError('Expected 51 entries')
    gaps=[]
    for r in rows:
        t = abs(float(r['printed_t']))
        gaps.append(compare(t_p(t), r['p_lower'], r['p_upper'], 1e-12))
        for step in (-.005,.005):
            gaps.append(compare(t_p(t+step), r['p_rounded_input_lower'],
                                r['p_rounded_input_upper'], 1e-12))
    print('Simpson quadrature checked 51 central p-values and 102 rounding endpoints.')
    print(f'Maximum distance outside a decimal enclosure in floating point: {max(gaps):.3g}')
    targets = [f_sf(float(boundary)), t_p(-3.17), t_p(-3.17)/2,
               critical(f_sf,.01), critical(t_p,.05), critical(t_p,.01), critical(t_p,.02)]
    for r, x in zip(records('probabilities.csv'), targets, strict=True):
        compare(x, r['lower'], r['upper'], 1e-10)
        print(r['quantity'],format(x,'.13g'))
    print('Numerical cross-check passed.')
if __name__=='__main__':
    main()
