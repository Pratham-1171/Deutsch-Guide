# Phase 2 — Chunk 0 Baseline

**Status:** App baseline recorded. Source-archive verification is **blocked** until the original archives are supplied.
**Recorded:** 19 December 2026, against `main` at `a5df751` (merge of PR #31).
**Plan:** [PHASE_2_VOCABULARY_SOURCE_PLAN.md](PHASE_2_VOCABULARY_SOURCE_PLAN.md)

No production data was changed to produce this baseline.

## 1. Entry conditions

| Condition | Status |
|---|---|
| PR #31 merged, final CI passed | Done (CI #235, squash commit `a5df751`) |
| Android review and persistence after restart | **Open** — manual check |
| Web review and IndexedDB persistence after reload, in a served build | **Open** — manual check |
| Windows review and persistence after restart | **Open** — manual check |
| Original source archives supplied and verified | **Open** — see section 2 |

Content comparison (Chunk 2 onwards) must not start while the last two rows are open.

## 2. Source archive verification — blocked

The repository holds only the source index, not the archives. Nothing has been reconstructed from summaries or file names.

To unblock, supply:

1. The three original uploads from `00_ORIGINAL_UPLOADS/` (two ZIP snapshots and the RAR), unchanged.
2. `02_REFERENCE_INDEX/SHA256SUMS.txt` and `FILE_MANIFEST.csv`.

Then verify each archive and every extracted file against `SHA256SUMS.txt`, and record the results in a source register. Any mismatch stops the phase for that file.

## 3. Current app baseline

### Files (SHA-256 of the bytes in the repository)

| File | Bytes | SHA-256 |
|---|---|---|
| `assets/learning_content/v1/a1_vocabulary.json` | 20,064 | `aa322971253de33c4bc6d5b4645d1ee794dadaae399e987694628c687c9defbe` |
| `assets/curriculum/v1/a1.json` | 46,378 | `055032bfd76bc4db9b78053beeee67079890f637e21a1084413de8198f8f26ff` |
| `lib/features/nlp/domain/german_lexicon.dart` | — | `bd357b01c2508e0cc83b676f3679a441c1fd0d527c7ac8e97034ab6f5b170a4b` |

Reproduce with `sha256sum <file>` (or `Get-FileHash` on Windows). Checkout line endings can change a hash; compare on a LF checkout.

### Counts and versions

| Item | Value |
|---|---|
| A1 vocabulary: `contentVersion` / `schemaVersion` | 1 / 1 |
| A1 vocabulary records | 61 (all nouns, level A1) |
| A1 curriculum: `contentVersion` / `schemaVersion` | 2 / 1 |
| A1 curriculum units / lessons / chunks / exercises | 10 / 20 / 101 / 60 |
| NLP noun genders (`GermanLexicon.nounGenders`) | 32 |
| NLP verb forms (private verb-form table) | 37 |

### Fields SRS review reads

`id`, `lemma`, `article`, `meaningEn`, `exampleDe`, `exampleEn`. `plural` is optional. Record IDs are the keys of review schedule rows, so they must never change.

## 4. Protected-content baseline

`test/fixtures/phase2_baseline.json` is a frozen copy of the current vocabulary records, the full A1 curriculum and the NLP lexicon tables. `test/data/phase2_baseline_test.dart` enforces, in normal CI:

- Every baseline vocabulary record exists with identical content; new records may be added.
- Vocabulary versions never decrease; IDs and lemmas stay unique; the catalog stays A1-only.
- Every field SRS review reads is non-empty.
- The A1 curriculum (lesson text, prompts, options, answer keys, accepted answers) is identical.
- Every baseline noun gender, verb form and lemma still resolves the same way, and unknown words stay unknown.

`dart tool/phase2_baseline.dart --check` runs the same comparison without Flutter. `--write` regenerates the fixture and is allowed only for an owner-approved change, with the reason recorded here.

## 5. Chunk 0 exit status

| Exit requirement | Status |
|---|---|
| All inputs available, checksums match | **Not met** — archives not supplied |
| Current app baseline recorded | Met |
| No-change baseline for A1 text, prompts, options, answer keys | Met (test pending first CI run) |
| No production data changes | Met |
