# Phase 2 — Chunk 0 Baseline

**Status:** App baseline recorded. Phase 1 runtime acceptance is owner-confirmed complete (24 December 2026); the vocabulary module is verified against two uploaded ZIP snapshots and the bundle. Complete archive verification remains **partial** because no external checksum manifest was supplied and the RAR's internal file has not been extracted.
**Recorded:** 24 December 2026, against `main` at `59d54453044db17b5f31d9f53297e9b3c37ac28b` (merge of PR #40).
**Plan:** [PHASE_2_VOCABULARY_SOURCE_PLAN.md](PHASE_2_VOCABULARY_SOURCE_PLAN.md)

No production data was changed to produce this baseline.

## 1. Entry conditions

| Condition | Status |
|---|---|
| PR #31 merged, final CI passed | Done (CI #235, squash commit `a5df751`) |
| Android review/restart and Vocabulary browser checks | **Met — owner-confirmed passed** (24 December 2026) |
| Served-Web review/reload, worker/WASM and Vocabulary browser checks | **Met — owner-confirmed passed** (24 December 2026) |
| Windows review/restart persistence | **Met — owner-confirmed passed** (24 December 2026) |
| Vocabulary module and both ZIP module snapshots compared | **Done** — byte-identical module SHA; see section 2 |
| External archive checksum manifest / RAR inner-file verification | **Open** — incomplete source provenance |

Phase 1 runtime acceptance is now closed by owner-confirmed manual sign-off. Curated source comparison and import may proceed using the verified `course/vocabulary-data.js` candidate feed, but full-archive provenance remains partial; the RAR and unverified PDFs remain excluded. The owner-approved read-only dictionary remains separate from the learner catalog and SRS. Device/browser versions and raw persistence measurements were not supplied in the sign-off.

## 2. Uploaded vocabulary module verification

The user supplied the concatenated JS bundle, two ZIP snapshots and a RAR. The exact vocabulary module was extracted and compared; this is stronger than reconstructing it from a summary, but it does not replace the missing owner checksum manifest for the complete archive collection.

| Item | Bytes | SHA-256 | Result |
|---|---:|---|---|
| `german_data_and_engine.js` | 418,263 | `338a4ae8f9d2e58c8e768b0ae97fee3febc613ac7ab60037edc082a9b224f4e2` | Parsed successfully |
| Extracted `course/vocabulary-data.js` | 82,085 | `9028460b1815a832b25efd958600b8bb6baf8d4c783e2d36eea3de78a90b810a` | Same bytes in both ZIPs |
| `For more info ONLY.zip` | 1,021,030 | `5c2331ec84cc6ec4420a917483e867408b33177e0ab65d96d3063f35344f5379` | Inner vocabulary module matched |
| `ONLY FOR REFF IF NEEDED MORE INFO.zip` | 629,124 | `08a72efec721ed728017906e7e79589e85751f130970fd45ec9e59936b976703` | Inner vocabulary module matched |
| `Main Reff for german.rar` | 368,567 | `7e4193bbd943908621cb4b807141eb45fbd5443ff1834305be9b2b9ef2ef9d64` | Archive hash recorded; inner file not extracted |

The concatenated JS bundle adds generated module-boundary banners and a separator. Removing those wrapper lines reproduces the ZIP module bytes exactly. No `SHA256SUMS.txt` or `FILE_MANIFEST.csv` was supplied, so these archive files cannot be validated against an independent owner manifest. The RAR contents remain unverified.

### Parsed module counts

- 80 topics; 2,946 entries total.
- Source levels: A1 1,331, A2 1,031, B1 584.
- Articles: `der` 692, `die` 825, `das` 377, no article marker 1,052.
- All source keys are unique. Source entries contain key, article marker, German text, English gloss, topic and source level. They do not contain part of speech, plurals or example sentences.

The app-facing asset is separate, read-only reference data. It retains missing articles as null and preserves source level labels without treating them as reviewed CEFR placement. No field is inferred.

For full Phase 2 source verification, supply the owner checksum manifest and permit extraction/verification of the RAR and any other referenced source files. Any mismatch stops use of that particular source.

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
| Vocabulary module available and matched against two ZIP snapshots | Met for this module only |
| Complete archive checksums, including RAR inner-file verification | **Not met** — external manifest absent and RAR not extracted |
| Current app baseline recorded | Met |
| No-change baseline for A1 text, prompts, options, answer keys | Met (protected-content test passed in the PR #40 validation matrix) |
| No production data changes | Met — dictionary is a separate read-only reference asset |
| Phase 2 reference-dictionary tests | Met (merged; full test suite passed in Flutter CI #291 and post-merge CI #292) |


**24 December 2026 — Phase 1 acceptance recorded:** the owner confirmed that all manual checks were completed successfully and that the application works as intended. This closes the Phase 1 dependency for Phase 2 Chunk 3. It does not close the broader source audit: the owner checksum manifest remains unavailable, the RAR inner files remain unverified, and self-authored PDFs/grammar materials remain unverified.
