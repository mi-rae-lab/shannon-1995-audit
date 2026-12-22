"""Check the reviewed transcription of the 1995 envelope-filter F test.

The numerical routines implement only the upper tail of F(3,21). A different
source reading requires review of that model and the corresponding Lean
statements. This check cannot establish what the authors intended.
"""
import csv
from pathlib import Path

PARAMETERS = Path(__file__).resolve().parent / 'data' / 'study_parameters.csv'

# The printed bound is on F. The choice of a 1% significance level is separate.
REVIEWED = {
    'id': 'S95-020',
    'source': 'S95',
    'parameter': 'filter_effect_F(3,21)',
    'relation': 'lt',
    'value': '0.01',
    'unit': '',
    'status': 'ambiguous',
    'note': 'Significance claimed. Inequality transcribed literally.',
    'page': '303',
    'location': 'Results, center column',
    'doi': '10.1126/science.270.5234.303',
    'source_url': 'https://www.cns.nyu.edu/events/spf/SPF_papers/Shannonetal1995.pdf#page=1',
}


def read_filter_boundary(path=PARAMETERS) -> str:
    """Return the decimal text only if exactly one S95-020 matches the review."""
    key = REVIEWED['id']
    with Path(path).open(encoding='utf-8-sig', newline='') as stream:
        rows = csv.DictReader(stream, strict=True)
        if sorted(rows.fieldnames or []) != sorted(REVIEWED):
            raise ValueError(f'{key} requires the reviewed study_parameters.csv columns')
        matches = [row for row in rows if row['id'] == key]
    if len(matches) != 1:
        raise ValueError(f'Expected one {key} row, found {len(matches)}')
    row = matches[0]
    if None in row:
        raise ValueError(f'{key} has extra fields')
    for field, expected in REVIEWED.items():
        if row[field] != expected:
            raise ValueError(f'Review {key} {field} before recomputing. '
                             f'Expected {expected!r}, found {row[field]!r}')
    return row['value']


if __name__ == '__main__':
    print(f'S95-020 matches the reviewed filter test F(3,21) < {read_filter_boundary()}.')
