"""Generate the three companion figures, or compare their SVG bytes with --check.

Only the Python standard library and the audit's original calculations are used.
The plotted lines are illustrations. See Endpoints.lean for the formal claims.
"""
import argparse
import csv
from fractions import Fraction as Q
from html import escape
from math import log10, sqrt
from pathlib import Path
from xml.etree import ElementTree as ET

from exact_bounds import check, f_upper
from reproduce import outcomes, sensitivity, t_results
from source_check import read_filter_boundary

OUT = Path(__file__).resolve().parent / 'results'
INK, SUB, GRID = '#163449', '#455f71', '#cbd9e0'
TEAL, RUST, PAPER = '#006a68', '#99451c', '#f6f9fa'


def verified_rows(name, expected):
    """Require the archived values in the same order as the audit calculation."""
    with (OUT/name).open(encoding='utf-8', newline='') as f:
        rows = list(csv.DictReader(f, strict=True))
    check([list(r.values()) for r in rows] == [list(map(str, r)) for r in expected],
          f'Review {name} before rendering')
    return rows


def center(row):
    return (Q(row['lower']) + Q(row['upper'])) / 2


class Figure:
    def __init__(self, height, source, headline, description):
        self.out = [
            f'<svg xmlns="http://www.w3.org/2000/svg" width="960" height="{height}" '
            f'viewBox="0 0 960 {height}" role="img" aria-labelledby="title desc">',
            f'<title id="title">{escape(headline)}</title>',
            f'<desc id="desc">{escape(description)}</desc>',
            f'<rect width="960" height="{height}" fill="{PAPER}" rx="12"/>',
            '<g font-family="Arial, Helvetica, sans-serif">']
        self.label(30, 32, source, 15, TEAL, 700)
        self.label(30, 70, headline, 27, INK, 700)

    def label(self, x, y, text, size=17, color=SUB, weight=400, anchor='start'):
        self.out.append(f'<text x="{x:.2f}" y="{y:.2f}" font-size="{size}" '
                        f'font-weight="{weight}" fill="{color}" text-anchor="{anchor}">'
                        f'{escape(str(text))}</text>')

    def line(self, x, y, x2, y2, color=GRID, width=1, dash='none'):
        self.out.append(f'<path d="M{x:.2f} {y:.2f}L{x2:.2f} {y2:.2f}" stroke="{color}" '
                        f'stroke-width="{width}" stroke-dasharray="{dash}"/>')

    def box(self, x, y, w, h, fill):
        self.out.append(f'<rect x="{x:.2f}" y="{y:.2f}" width="{w:.2f}" height="{h:.2f}" fill="{fill}"/>')

    def dot(self, x, y, color, radius=6, fill='white'):
        self.out.append(f'<circle cx="{x:.2f}" cy="{y:.2f}" r="{radius}" '
                        f'fill="{fill}" stroke="{color}" stroke-width="3"/>')

    def interval(self, x1, x2, y, color):
        self.line(x1, y, x2, y, color, 3)
        for x in (x1, x2):
            self.line(x, y-9, x, y+9, color, 2.5)

    def render(self):
        body = '\n'.join(self.out + ['</g>', '</svg>', '']).encode()
        ET.fromstring(body)
        return body


def f_chart(boundary, probs):
    p = center(probs[f'F(3,21) upper tail at {boundary}'])
    c = center(probs['critical F(3,21), upper 1%'])
    alpha = Q(1, 100)
    check(Q(boundary) < c and p > alpha, 'F reference points')
    g = Figure(486, '1995   /   ENVELOPE FILTER     •     SCIENCE, p. 303',
               'How far is the printed F boundary from rejection?',
               'At the excluded boundary F = 0.01 the upper-tail probability is about 0.998584. '
               'The upper 1% critical value is about 4.874. The observed F is unknown.')
    g.label(30, 99, 'F(3, 21) reference distribution    ·    Upper-tail probability on a logarithmic scale')
    x = lambda f: 96 + 116 * float(f)
    y = lambda prob: 142 - 88 * log10(float(prob))
    cx, cy = x(c), y(alpha)
    g.box(96, 142, 812, 264, 'white')
    g.box(cx, 142, x(7)-cx, 264, '#f9e8d8')
    for n in range(8):
        g.line(x(n), 142, x(n), 406)
        g.label(x(n), 431, n, anchor='middle')
    for q, label in [(1, '1'), (0.1, '0.1'), (0.01, '0.01'), (0.001, '0.001')]:
        g.line(96, y(q), 908, y(q))
        g.label(81, y(q)+6, label, anchor='end')
    g.line(96, cy, 908, cy, RUST, 2, '7 5')
    g.line(cx, 142, cx, 406, RUST, 2, '7 5')
    # Rational arguments at steps of 0.05 plus the printed boundary and cutoff.
    samples = sorted({Q(i, 20) for i in range(141)} | {Q(boundary), c})
    points = [(f, sum(f_upper(f))/2) for f in samples]
    check(all(a[1] > b[1] for a,b in zip(points, points[1:])), 'F curve order')
    check(points[-1][1] > Q(1, 1000), 'F curve exceeds plotted scale')
    path = ' '.join(f'{x(f):.2f},{y(v):.2f}' for f,v in points)
    g.out.append(f'<polyline points="{path}" stroke="{TEAL}" stroke-width="4" '
                 'fill="none" stroke-linejoin="round"/>')
    px, py = x(Q(boundary)), y(p)
    g.line(px, py-2, 156, 127, TEAL, 1.5)
    g.line(156, 127, 184, 127, TEAL, 1.5)
    g.dot(px, py, TEAL)
    g.label(193, 133, f'F = {boundary}    ·    p ≈ {float(p):.6f}', 18, TEAL, 700)
    g.label(246, 164, f'The paper prints F < {boundary}.', 17, INK)
    g.label((cx+908)/2, 175, 'Rejection region', 18, RUST, 700, 'middle')
    g.label((cx+908)/2, 199, 'Upper 1% test', 16, RUST, 400, 'middle')
    g.dot(cx, cy, RUST, 6, RUST)
    g.label(112, cy-11, 'p = 0.01', 17, RUST, 700)
    g.label(cx-16, cy+29, f'Critical F ≈ {float(c):.6f}', 18, RUST, 700, 'end')
    g.label(930, 456, 'F statistic', 17, INK, 700, 'end')
    g.label(30, 466, 'The open circle marks the boundary. The study’s observed F and p remain unknown.', 16)
    return g.render()


def t_chart(probs):
    rows = verified_rows('tests_1998.csv', t_results())
    flagged = [r for r in rows if r['agreement'] == 'check']
    check(len(rows) == 51 and len(flagged) == 1, 'comparison count')
    r, = flagged
    check([r[k] for k in ('table','outcome','column','printed_t','df','printed_mark')] ==
          ['II','Vowels','4','-3.17','7','a'], 'comparison identity')
    lo, hi = (Q(r[k]) for k in ('p_rounded_input_lower', 'p_rounded_input_upper'))
    two = center(probs['t(7) two-sided at -3.17'])
    one = center(probs['t(7) lower tail at -3.17'])
    check(lo < two < hi and hi/2 < Q(1,100) < lo and abs(two/2-one) <= Q(1,10**20),
          'tail brackets or symmetry')
    g = Figure(406, '1998   /   VOWEL RECOGNITION     •     JASA, TABLE II, COLUMN 4',
               'The 1% decision depends on the test direction',
               'At t = −3.17 with 7 degrees of freedom, two-sided p is about 0.01571 and '
               'lower-tail p is about 0.00785. Both classifications hold across ±0.005.')
    g.label(30, 99, 'LOG–LIN versus single channel    ·    t(7) = −3.17    ·    Unadjusted p-values')
    x = lambda p: 242 + (float(p)-0.006)*55000
    g.box(242, 154, 660, 141, 'white')
    g.box(242, 154, x(.010)-242, 141, '#e1f1ee')
    for k in range(6,19,2):
        xx = x(Q(k,1000))
        g.line(xx, 154, xx, 295)
        g.label(xx, 320, f'{k/1000:.3f}', 16, SUB, 400, 'middle')
    g.line(x(.010), 147, x(.010), 295, RUST, 2.5, '6 4')
    g.label(x(.010), 138, '1% cutoff', 17, RUST, 700, 'middle')
    for y, title, p, scale, verdict in [(190,'Two-sided',two,1,'Above 1%'),
                                        (260,'Lower tail',one,2,'Below 1%')]:
        g.label(30, y-3, title, 19, INK, 700)
        g.label(30, y+21, verdict, 16, SUB)
        g.interval(x(lo/scale), x(hi/scale), y, TEAL)
        g.dot(x(p), y, TEAL, 2, TEAL)
        g.label(x(p)+20, y+6, f'{float(p):.5f}', 18, TEAL, 700)
        g.label(x(p) - (16 if scale == 2 else 0), y+26, f'{float(lo/scale):.5f} to {float(hi/scale):.5f}', 15, SUB, 400, 'middle')
    g.label(30, 356, 'Dots use the printed t. Whiskers cover rounding from −3.175 to −3.165.', 17, INK)
    g.label(30, 382, 'A lower-tail test would require a prespecified direction. The paper leaves the direction unclear.', 16)
    return g.render()


def gap_chart(boundary):
    rows = verified_rows('sensitivity.csv', sensitivity(boundary))
    shifted = {r['panel']: r for r in rows if r['shift_each_px']=='10'}
    check(set(shifted)=={'2A','2B','2C'}, 'panels')
    # F >= 21*delta^2/4 where delta is on the 0 to 1 scale.
    limit = 100 * sqrt(float(4*Q(boundary)/21))
    g = Figure(469, '1995   /   FIGURE 2     •     SENSITIVITY TO GRAPH READINGS',
               'Only the word gap stays outside the required range',
               'The shaded region shows a necessary condition for F below 0.01 in the balanced model. '
               'Allowing ten pixels of vertical error per marker leaves the word gap above 7.51 points. '
               'These are sensitivity ranges with fixed calibration, not confidence intervals.')
    g.label(30, 99, 'Pooled 50, 160 and 500 Hz minus 16 Hz, averaged over the four band counts')
    x = lambda gap: 212 + (float(gap)+6)*29
    g.box(212, 155, 580, 182, 'white')
    g.box(x(-limit), 155, x(limit)-x(-limit), 182, '#dcefea')
    for z in range(-6,15,2):
        g.line(x(z), 155, x(z), 337, SUB if z==0 else GRID)
        g.label(x(z), 360, str(z).replace('-', '−'), 16, SUB, 400, 'middle')
    for z in (-limit,limit):
        g.line(x(z), 155, x(z), 337, TEAL, 2, '5 4')
    g.label(x(0), 142, 'Required for F < 0.01', 17, TEAL, 700, 'middle')
    g.label(929, 142, 'Gap (points)', 17, INK, 700, 'end')
    for i,(panel,label) in enumerate([('2A','Consonants'),('2B','Vowels'),('2C','Words in sentences')]):
        row = shifted[panel]
        value, low, high = (Q(row[k]) for k in ('gap_pp','gap_min_pp','gap_max_pp'))
        check(-6 <= low < value < high <= 14, 'gap range')
        outside = row['excludes_F_below_'+boundary] == 'yes'
        check(outside == (panel == '2C') == (float(low) > limit or float(high) < -limit), 'gap overlap')
        color = RUST if outside else INK
        y = 186 + 60*i
        g.label(30, y+6, label, 17, INK, 600)
        g.interval(x(low), x(high), y, color)
        g.dot(x(value), y, color, 5, color)
        g.label(927, y+6, f'{float(value):.2f}', 19, color, 700, 'end')
    g.label(502, 389, 'Difference in percentage points', 17, INK, 600, 'middle')
    g.label(30, 423, 'Shading shows the balanced model’s necessary range (absolute gap below 100/√525 points).', 16, INK)
    g.label(30, 448, 'Whiskers allow ±10 pixels per marker at fixed calibration. They are not confidence intervals.', 16)
    return g.render()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--check', action='store_true', help='Compare all three SVGs without writing')
    args = parser.parse_args()
    boundary = read_filter_boundary()
    rows = verified_rows('probabilities.csv', outcomes(boundary))
    probs = {row['quantity']:row for row in rows}
    charts = {'filter-tail.svg': f_chart(boundary, probs),
              'test-direction.svg': t_chart(probs),
              'reading-sensitivity.svg': gap_chart(boundary)}
    for name, payload in charts.items():
        path = OUT / name
        if args.check:
            check(path.read_bytes()==payload, 'Figure changed: '+name)
        else:
            path.write_bytes(payload)
    print('Checked' if args.check else 'Generated', 'three companion figures.')


if __name__ == '__main__':
    main()
