"""Rebuild the numerical data products from the frozen observations, or check them."""
import argparse
import csv
from fractions import Fraction as Q
from io import StringIO
from pathlib import Path
from itertools import product
from exact_bounds import audit, check, t_two, f_upper, criticals
from source_check import read_filter_boundary

ROOT = Path(__file__).resolve().parent
def rows(name):
    with (ROOT/'data'/name).open(encoding='utf-8-sig', newline='') as f:
        return list(csv.DictReader(f))

def as_csv(header, body):
    buf = StringIO()
    w = csv.writer(buf, lineterminator='\n')
    w.writerow(header.split())
    w.writerows(body)
    return buf.getvalue()

def points():
    axes = {r['panel']:r for r in rows('axes.csv')}
    readings = rows('plot_readings.csv')
    keys = {(r['panel'],int(r['bands']),r['series']) for r in readings}
    check(len(readings)==48 and keys==set(product(['2A','2B','2C','3A','3B','3C'],
                                                 range(1,5),['pooled','16Hz'])), 'point coverage')
    for r in readings:
        p,b,s = r['panel'],int(r['bands']),r['series']
        axis = axes[p]
        zero,hundred = Q(axis['y_at_0']), Q(axis['y_at_100'])
        def read(y):
            if not y: return ''
            value = 100*(zero-Q(y))/(zero-hundred)
            check(-1 <= value <= 101, 'range')
            return round(value)
        low,high = r['lower_cap_y'],r['upper_cap_y']
        y = Q(r['y'])
        if p.startswith('3'): check(not low and not high, 'unexpected cap')
        if high: check(Q(high)<=y,'inverted high cap')
        if low: check(Q(low)>=y,'inverted low cap')
        yield [p,axis['outcome'],axis['measure'],b,s,read(r['y']),read(low),read(high),
               read(y+10),read(y-10),'graph estimate']

def t_results():
    for r,(t,k,i,v,sig,pred,p) in zip(rows('jasa1998_transcription.csv'),audit(),strict=True):
        check((r['table'],r['outcome'][0],Q(r['printed_t']),r['df'],r['printed_marker'])==
              (t,k,Q(v,100),'7',sig if sig!='.' else 'none'), 't transcription')
        central=t_two(Q(v,100))
        yield [t,r['page'],r['outcome'],i,r['comparison'],r['printed_t'],7,
               r['printed_marker'],*central.show(20)[1:-1].split(', '),
               *p.show(20)[1:-1].split(', '),pred if pred!='.' else 'none',
               'match' if sig==pred else 'check']

def sensitivity(boundary):
    """An illustrative application of Anova.f_lower using approximate group means."""
    markers={(r['panel'],r['series'],r['bands']):Q(r['y']) for r in rows('plot_readings.csv')}
    def show(x):
        # Decimal text for display only. All comparisons below are exact.
        return format(float(x),'.6f')
    for axis in rows('axes.csv'):
        p=axis['panel']
        if not p.startswith('2'):
            continue
        span=Q(axis['y_at_0'])-Q(axis['y_at_100'])
        gap=sum(markers[p,'16Hz',b]-markers[p,'pooled',b] for b in '1234')/(4*span)
        for displacement in (0,10):
            radius=2*displacement/span
            min_abs=max(Q(0),abs(gap)-radius)
            floor=Q(21,4)*min_abs**2
            yield [p,axis['outcome'],displacement,show(gap*100),show((gap-radius)*100),
                   show((gap+radius)*100),show(floor),'yes' if floor>=Q(boundary) else 'no']

def chart(pts):
    table={(b,s):v for p,_,_,b,s,v,*_ in pts if p=='2C'}
    out=['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 850 358" role="img" aria-labelledby="title desc">',
         '<title id="title">Word identification by band count</title>',
         '<desc id="desc">Approximate values digitized from Figure 2C. The pooled curve rises from 3 to 96 percent. The 16 Hz curve rises from 3 to 88 percent.</desc>',
         '<rect width="850" height="358" rx="12" fill="#f6f9fa"/>',
         '<g font-family="Arial,Helvetica,sans-serif" fill="#183548">']
    def text(x,y,label,size=15,weight=400,align='start',color='#183548'):
        out.append(f'<text x="{x}" y="{y}" font-size="{size}" font-weight="{weight}" text-anchor="{align}" fill="{color}">{label}</text>')
    text(24,33,'Words identified in sentences',22,700)
    text(24,58,'Graph estimates, rounded to whole percentages',15)
    text(24,94,'Bands',14,700)
    text(653,84,'Pooled',14,700,'middle','#006b68')
    text(653,101,'50 / 160 / 500 Hz',12,400,'middle','#006b68')
    text(782,94,'16 Hz',14,700,'middle','#9b4c21')
    for v in range(0,101,20):
        x=111+v*4.55
        out.append(f'<path d="M{x} 108V298" stroke="#cedce1"/>')
        text(x,97,f'{v}%',12,400,'middle')
    for b in range(1,5):
        y=133+47*(b-1)
        text(45,y+5,b,17,700,'middle')
        for s,dy,color,anchor in [('pooled',-7,'#006b68',653),('16Hz',7,'#9b4c21',782)]:
            v=table[b,s]
            out.append(f'<rect x="111" y="{y+dy-4}" width="{v*4.55:.2f}" height="8" fill="{color}" rx="3"/>')
            text(anchor,y+6,f'{v}%',17,700,'middle',color)
    text(24,334,'Source  ·  Shannon et al. (1995), Figure 2C. The paper does not define the error bars.',14)
    return '\n'.join(out+['</g>','</svg>',''])

def outcomes(boundary):
    for label,p in [(f'F(3,21) upper tail at {boundary}',f_upper(boundary)),
                    ('t(7) two-sided at -3.17',t_two('-3.17')),
                    ('t(7) lower tail at -3.17',t_two('-3.17').scale(Q(1,2)))]:
        yield [label,*p.show(20)[1:-1].split(', ')]
    for name,_,bounds in criticals():
        yield ['critical '+name,*bounds.show(12)[1:-1].split(', ')]

def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--check',action='store_true',help='fail on differences without writing')
    args=ap.parse_args()
    boundary=read_filter_boundary(ROOT/'data'/'study_parameters.csv')
    pts=list(points())
    jt=list(t_results())
    check(len(jt)==51 and sum(r[-1]=='match' for r in jt)==50,'unexpected t counts')
    outputs={'figures_1995.csv':as_csv(
        'panel outcome measure bands series estimate_pct lower_cap_pct upper_cap_pct y_plus_10_px_pct y_minus_10_px_pct status',pts),
        'tests_1998.csv':as_csv(
        'table page outcome column comparison printed_t df printed_mark p_lower p_upper p_rounded_input_lower p_rounded_input_upper calculated_category agreement',jt),
        'probabilities.csv':as_csv('quantity lower upper',outcomes(boundary)),
        'sensitivity.csv':as_csv(
        f'panel outcome shift_each_px gap_pp gap_min_pp gap_max_pp conditional_F_floor excludes_F_below_{boundary}',
        sensitivity(boundary)),
        'words.svg':chart(pts)}
    for name,body in outputs.items():
        f=ROOT/'results'/name
        if args.check:
            check(f.read_bytes()==body.encode(), 'output changed: '+name)
        else:
            f.parent.mkdir(exist_ok=True)
            f.write_bytes(body.encode())
    print(('Checked' if args.check else 'Generated'),len(outputs),'files, 48 digitized positions, 51 t tests.')
if __name__=='__main__':
    main()
