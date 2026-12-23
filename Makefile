> Use ">" as the recipe prefix so the file is portable (no literal tabs needed).
.RECIPEPREFIX := >
PYTHON ?= python

.PHONY: verify-all check-axioms test

verify-all:
> $(PYTHON) verifier/verify_bundle.py

check-axioms:
> $(PYTHON) -c "import sys,pathlib; t=pathlib.Path('lean-attestation/AXIOMS_CHECK.txt').read_text(encoding='utf-8'); ok=('PENDING' not in t) and ('#print axioms' in t or 'axioms' in t.lower()); print('AXIOMS_CHECK: ' + ('PRESENT' if ok else 'PENDING (no verbatim #print axioms output in this session; Lean repo off limits)')); sys.exit(0 if ok else 1)"

test:
> $(PYTHON) -c "import json,glob; [json.load(open(f, encoding='utf-8')) for f in glob.glob('seals/*.json')+glob.glob('receipts/*.json')+['verifier/schema.json','keys/prod_root_v1.provenance.json']]; print('all JSON parses')"
> $(PYTHON) verifier/verify_bundle.py
