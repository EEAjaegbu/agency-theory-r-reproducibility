#!/usr/bin/env python3
"""Lightweight privacy and file-structure audit for the draft public archive.
This is not a substitute for a trained disclosure-risk assessment.
"""
from pathlib import Path
import csv

root=Path(__file__).resolve().parents[1]
expected=[root/'README.md',root/'START_HERE.R',root/'run_all.R',root/'Agency_Theory_Complete_Standalone.R',
          root/'data/demo/synthetic_responses_60.csv',root/'CITATION.cff',
          root/'.gitignore',root/'R/01_data_preparation.R',root/'R/05_validation.R',
          root/'tests/smoke_test.R']
assert all(f.exists() for f in expected)
assert not list((root/'data/private').glob('*.csv')), 'PRIVATE DATA FILE IN PUBLIC PACKAGE'
with (root/'data/demo/synthetic_responses_60.csv').open(encoding='utf-8',newline='') as f:
    values=list(csv.reader(f))
assert len(values)==61 and len(values[0])==51
assert all(len(row)==51 for row in values[1:])
assert all(row[0].startswith('SYNTHETIC-DEMO-') for row in values[1:])
original=(root/'archive/original_worked_session.R').read_text()
assert 'Agency Theory' in original or 'AGENCY THEORY' in original
for part in ['source', 'lm(', 'bootstrap_mediation', 'hc3_table', 'make_all_figures']:
    assert part in (root/'Agency_Theory_Complete_Standalone.R').read_text()
print('PASS: required files exist; no original private CSV; synthetic records have 51 columns.')
print('WARNING: review published aggregate graphics and questionnaire wording before release.')
