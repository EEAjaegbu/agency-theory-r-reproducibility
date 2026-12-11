#!/usr/bin/env python3
"""Publication hygiene check; NOT a participant re-identification assessment.

Runs only against public repo files. In an actual clone, inspect git-tracked
filenames so the existence of an UNTRACKED confidential local CSV does not
cause a false failure. A private file already committed remains prohibited.
"""
from pathlib import Path
import csv
import subprocess

root = Path(__file__).resolve().parents[1]
required = [
    'README.md', 'START_HERE.R', 'run_all.R',
    'Agency_Theory_Complete_Standalone.R', 'CITATION.cff', 'LICENSE',
    '.gitignore', '.github/workflows/r-reproducibility-check.yml',
    'R/01_data_preparation.R', 'R/05_validation.R',
    'tests/smoke_test.R', 'data/demo/synthetic_responses_60.csv',
]
missing = [path for path in required if not (root / path).is_file()]
assert not missing, f'Required public files missing: {missing}'

try:
    proc = subprocess.run(['git', '-C', str(root), 'ls-files', '-z'],
                          check=True, capture_output=True)
    tracked = [x.decode('utf-8') for x in proc.stdout.split(bytes([0])) if x]
    assert tracked, 'git reported no tracked files'
except (FileNotFoundError, subprocess.CalledProcessError):
    tracked = [p.relative_to(root).as_posix() for p in root.rglob('*') if p.is_file()]

for path in tracked:
    lower = path.lower()
    if lower.startswith('data/private/'):
        assert Path(path).name in {'.gitkeep', '.gitignore'}, f'PRIVATE tracked file: {path}'
    assert not lower.startswith('outputs/'), f'Generated output tracked: {path}'
    assert not lower.endswith(('.rdata', '.rds', '.rhistory', '.zip')), f'Sensitive or unwanted binary archive tracked: {path}'
    assert 'agency_theory_33_responses' not in lower, f'Original questionnaire filename tracked: {path}'

with (root / 'data/demo/synthetic_responses_60.csv').open(encoding='utf-8', newline='') as f:
    rows = list(csv.reader(f))
assert len(rows) == 61, f'Expected 60 synthetic data rows, got {len(rows)-1}'
assert all(len(row) == 51 for row in rows), 'Synthetic schema must be 51 columns'
assert all(row[0].startswith('SYNTHETIC-DEMO-') for row in rows[1:]), 'Non-synthetic record found in demo CSV'

print('PASS: tracked files, privacy-oriented filename rules and synthetic demo schema.')
print('LIMITATION: filename scans cannot guarantee consent compliance or absence of identifying information inside files.')
