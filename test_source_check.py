"""Exercise the 1995 filter input guard without changing the source files."""
import csv
from io import StringIO
from pathlib import Path
import unittest
from unittest.mock import patch

import reproduce
from source_check import REVIEWED, read_filter_boundary


def sample(*rows):
    stream = StringIO()
    writer = csv.DictWriter(stream, fieldnames=REVIEWED)
    writer.writeheader()
    writer.writerows(rows)
    stream.seek(0)
    return stream


class TestSourceCheck(unittest.TestCase):
    def test_published_input(self):
        boundary = read_filter_boundary()
        self.assertEqual(boundary, '0.01')
        self.assertEqual(next(reproduce.outcomes(boundary)), [
            'F(3,21) upper tail at 0.01',
            '0.99858396016493309182', '0.99858396016493309183',
        ])

    def test_unrelated_row_does_not_change_boundary(self):
        other = dict(REVIEWED, id='S95-022', parameter='p_at_16Hz')
        with patch.object(Path, 'open', return_value=sample(other, REVIEWED)):
            self.assertEqual(read_filter_boundary(), '0.01')

    def test_missing_or_duplicate_id(self):
        for rows in [(), (REVIEWED, REVIEWED)]:
            with self.subTest(count=len(rows)), patch.object(Path, 'open', return_value=sample(*rows)):
                with self.assertRaisesRegex(ValueError, 'one S95-020'):
                    read_filter_boundary()

    def test_changed_source_or_statistic(self):
        changes = [
            ('source', 'J98'), ('doi', '10.1121/1.423774'), ('page', '304'),
            ('location', 'Abstract'), ('source_url', ''), ('note', ''),
            ('parameter', 'band_effect_F(3,21)'), ('parameter', 'filter_effect_p'),
            ('parameter', 'filter_effect_F(4,21)'), ('parameter', 'filter_effect_F(3,20)'),
            ('relation', 'gt'), ('relation', 'le'), ('value', '0.05'),
            ('value', '0.010'), ('unit', 'percent'), ('status', 'reported'),
        ]
        for field, value in changes:
            stream = sample({**REVIEWED, field: value})
            with self.subTest(field=field, value=value), patch.object(Path, 'open', return_value=stream):
                with self.assertRaisesRegex(ValueError, f'S95-020 {field}'):
                    read_filter_boundary()

    def test_malformed_csv(self):
        header, row = sample(REVIEWED).getvalue().splitlines()
        for text in [header + ',id\n' + row + ',S95-020',
                     header + '\n' + row + ',extra',
                     header + '\n' + row.rsplit(',', 1)[0]]:
            with self.subTest(text=text), patch.object(Path, 'open', return_value=StringIO(text)):
                with self.assertRaisesRegex(ValueError, 'S95-020'):
                    read_filter_boundary()

    def test_both_modes_stop_before_generation(self):
        for args in [['reproduce.py'], ['reproduce.py', '--check']]:
            stream = sample(dict(REVIEWED, parameter='filter_effect_p'))
            with self.subTest(args=args), patch('sys.argv', args), \
                    patch.object(Path, 'open', return_value=stream), \
                    patch.object(reproduce, 'points') as points, \
                    patch.object(Path, 'write_bytes') as write:
                with self.assertRaisesRegex(ValueError, 'S95-020 parameter'):
                    reproduce.main()
                points.assert_not_called()
                write.assert_not_called()
