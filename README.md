[![Glama MCP server](https://glama.ai)](https://glama.ai)\n\n[![Open VSX Version](https://shields.io)](https://open-vsx.org)

# LedgerWell Cross-Domain Verification Proof Bundle

Precision is not validity: a tight confidence interval can certify a broken model class. LedgerWell separates parameter precision from model-class validity with a Lean 4.36 verified engine (5,828 recorded `#print axioms` checks, zero `sorryAx`, standard axioms only), returning `NO-RECEIPT` or `CALIBRATE` when residuals hide recoverable structure instead of issuing a false floor.

Deterministic verification-engine receipts on real public market data and committed
private-input aggregates. Every receipt is signed and checkable offline with one command.

## Verify in one line

```
python verifier/verify_bundle.py
```

Zero dependencies, Python 3.10+. It checks every seal hash, every Ed25519 signature, every
seal-to-receipt cross reference, and prints PASS/FAIL per file. Exit 0 means the bundle is
internally consistent and untampered. It does not re-run the engine.

## Audiences

- **Risk and quant desks**: what the floor gate accepts and refuses, with the numbers.
- **AI assurance / model-validation auditors**: a sealed pre-registration discipline,
  including kept disagreements.
- **RWA issuers and curators**: an attested, PII-free invariant receipt shape.
- **Engineers**: the schema, the verifier, and the verdict state machine.

## What the engine did (all through `scrv-ace-full`, version 0.1.3)

### Cross-venue 2x2 matrix (`A/w + B` floor, tau 0.3)

| Venue | Axis | n | B [CI] | P4 validity | z | drift | verdict | boundary |
|---|---|---:|---|---|---:|---:|---|---|
| Manifold | bettors (unsealed) | 999 | 0.08656 [0.07496, 0.09776] | false | 10.41 | 7.10 | CALIBRATE | NO-RECEIPT |
| Manifold | volume | 991 | 0.13355 [0.12477, 0.14234] | false | 10.74 | 18.52 | CALIBRATE | NO-RECEIPT |
| Polymarket | USD volume | 196 | 0.03934 [0.02530, 0.05314] | real | 1.28 | 2.42 | RESOLVED | NO-RECEIPT |
| Polymarket | activity proxy | 200 | 0.03532 [0.02215, 0.04925] | real | -0.39 | 2.23 | RESOLVED | NO-RECEIPT |

Reading: on both Polymarket axes the residual is structureless and the floor is accepted;
on both Manifold axes P4 detects recoverable structure and the floor is downgraded. The
axis change alone does not move Manifold (z 10.41 to 10.74). Caveats: sample sizes differ,
Manifold uses one final price per market, and the Polymarket participant axis is a
price-observation proxy, not unique traders.

### RWA runs

- **Yield stability** (sealed `143eb303...`): T-bill B 0.1342 [0.0007, 0.3144], credit B
  0.0389 [0.0225, 0.0610]. Both P4-real, both fail anti-TBC separation. The sealed
  expectation (T-bill valid vs credit refused) DISAGREED and is kept.
- **Peg stability** (sealed `255edf13...`): B -0.00147 [-0.00473, 5.7e-6], P4 untested
  (curvature axis collinear), verdict THRESHOLD-REQUIRED. Under-determined design, not a
  depeg finding.
- **Drawdown transfer** (sealed `494466bf...`): T-bill B 0.3970 [0.2784, 0.5363], credit B
  0.4856 [0.3882, 0.5792], both CERTIFIED-NO (anti-TBC not separating). The predicted call
  (T-bill B fed to credit) returned boundary **OK** with an E233 receipt: relative gap
  18.2% within the 25% band. A predicted floor, not a certified one.

### Gate coverage

`OK` with E233 (drawdown predicted call), `NO-RECEIPT` (all floor calls without a prediction),
`CALIBRATE` (Manifold), `CERTIFIED-NO` (RWA drawdown), `THRESHOLD-REQUIRED` (peg), plus a
kept `DISAGREE` (yield stability).

### Private-input invariant audit (synthetic demo)

A committed aggregate (collateral ratio, concentration cap, liquidity buffer) with salted
SHA-256 commitments, policy bounds, and an issuer-signed attestation. No PII. Third parties
verify the signature and commitments offline. It is **attested, not proven**, and **not
zero-knowledge**: opening needs the salts, held outside the bundle.

## Signing root

`keys/prod_root_v1.pub` is the Ed25519 verification key for all bundle receipts (see
`keys/prod_root_v1.provenance.json`). The private key is not in the bundle, and no secret
material is tracked by Git (`.gitignore` blocks `*.key`, `*.pem`, `*private*`, `.env`).

## Status and honest gaps

| Item | Status |
|---|---|
| `lean-attestation/AXIOMS_CHECK.txt` | **POPULATED** from the recorded `trust/AXIOM_AUDIT.log` (Lean 4.36, commit abac52b559, 2026-12-17): 24 soundness theorems, all standard axioms only, zero `sorryAx`. Not re-run in this session (see the file header). |
| Kernel module count | Verified engineering counts: 104 Lean source files (93 top level + 11 SecureMBFF80), 103 engine manifest entries, 101 axiom-audited modules, 73 active runtime rail modules. No single number is asserted as "the" count. |
| `manifold_bettors` seal | Does not exist. The run predates the seal discipline on that axis, so the receipt is labeled transcript-only and not machine-verifiable. |
| Polymarket trader axis | Substituted by an activity proxy; unique trader counts are not in the pulled data. |

## Layout

```
README.md, Makefile
keys/            prod_root_v1.pub, provenance
lean-attestation/ KERNEL_SPEC.md, AXIOMS_CHECK.txt
seals/           pre-run SHA-256 commitments (verbatim, never rewritten)
receipts/        signed engine receipts (Ed25519)
verifier/        verify_bundle.py, schema.json
```
\n\nPublished by **Ledgerwell Verification Services PLC**.