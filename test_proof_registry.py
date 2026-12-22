"""Check proof provenance, analytic margins and stale-record detection."""
from fractions import Fraction as Q
import json
from pathlib import Path
import shutil
from tempfile import TemporaryDirectory
import unittest

from exact_bounds import PI, atan, root
from proof_registry import ROOT, inventory, run


class TestRegistry(unittest.TestCase):
    def test_analytic_inputs(self):
        y = root(Q(1, 700))
        self.assertGreaterEqual(PI.lo, Q('3.14159265'))
        self.assertGreaterEqual(y.lo, 0)
        self.assertLess(y.hi, Q('0.03779644731'))
        self.assertLessEqual(atan(y.hi).hi, y.lo * (1 - Q(1,2100) + Q(1,2450000)))

    def test_sharp_boundary_margin(self):
        b = Q(462029512702912387446352152817402900, 491168317888233427831341145731662553)
        upper = (1 - Q(1,2100) + Q(1,2450000) - b) * Q('0.03779644731')
        self.assertGreater(1 - 2*upper/Q('3.14159265'), Q('0.99858396'))

    def test_dependency_chain(self):
        by_name = {r['name']: r for r in inventory()['theorems']}
        bridge = by_name['ShannonExact.Tails.f_nonrejection']
        self.assertEqual(bridge['direct_dependencies'], ['ShannonExact.Report.upper_tail_bound'])
        self.assertNotIn('h01', [h['name'] for h in bridge['hypotheses']])
        self.assertEqual(bridge['status'], 'Conditionally Verified')
        self.assertEqual(bridge['source_ids'], ['S95-020'])
        self.assertEqual(sum(t['status'] == 'Verified' for t in by_name.values()), 14)

    def copy_register(self):
        tmp = TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        folder = Path(tmp.name)
        for item in ['Check.lean','proof_status.json','PROOF_STATUS.md','verification/dependencies.jsonl',
                     'data/study_parameters.csv','data/jasa1998_transcription.csv']:
            (folder / item).parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(ROOT / item, folder / item)
        shutil.copytree(ROOT / 'ShannonExact', folder / 'ShannonExact')
        return folder

    def test_changed_lean_statement(self):
        tmp = self.copy_register()
        path = tmp / 'ShannonExact/Report.lean'
        path.write_text(path.read_text().replace('48735 / 10000', '48736 / 10000'))
        with self.assertRaisesRegex(ValueError, 'Stale proof_status.json'):
            run(True, tmp)

    def test_missing_theorem(self):
        tmp = self.copy_register()
        path = tmp / 'Check.lean'
        path.write_text(path.read_text().replace('#print axioms ShannonExact.Tails.f_nonrejection', ''))
        with self.assertRaisesRegex(ValueError, 'inventory mismatch'):
            run(True, tmp)

    def test_missing_hypothesis(self):
        tmp = self.copy_register()
        path = tmp / 'verification/dependencies.jsonl'
        rows = [json.loads(s) for s in path.read_text().splitlines()]
        rows[0]['hypotheses'].clear()
        path.write_text(''.join(json.dumps(r) + '\n' for r in rows))
        with self.assertRaisesRegex(ValueError, 'Binder mismatch'):
            run(True, tmp)


if __name__ == '__main__':
    unittest.main()
