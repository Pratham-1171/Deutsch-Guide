# Phase 2 Source Register

**Status:** Partially verified. The vocabulary module was extracted from both uploaded ZIP snapshots and byte-matched to the equivalent module inside the concatenated JS bundle. No independent `SHA256SUMS.txt`/`FILE_MANIFEST.csv` was supplied; the RAR's inner files remain unverified. See [PHASE_2_BASELINE.md](PHASE_2_BASELINE.md).

Verification is recorded per layer: module byte identity, uploaded container hash, and owner-manifest verification are distinct. Only the vocabulary module has byte-identity evidence from two ZIPs and the bundle; it is approved solely for the owner-requested read-only dictionary, not for curated catalogue/SRS import.

| Source | Planned use | Policy | Verification |
|---|---|---|---|
| `course/vocabulary-data.js` | Read-only reference dictionary; later reviewed vocabulary candidates | Module bytes identical in both ZIP snapshots and bundle; source level kept separate; no POS/plural/example fields | **Module verified; archive-manifest verification pending** |
| `course/word-reference-data.js` | Meanings, pronunciation, word relations | Candidate evidence | Unverified |
| `course/phrase-reference-data.js` | Phrase and verb metadata | Inventory only; no bulk import as nouns | Unverified |
| Self-authored vocabulary PDFs (1,000 words by topic, 200 spoken patterns) | Primary content | Owner-confirmed self-authored; editorial review still required | Unverified |
| Self-authored verb PDFs (irregular verbs, *sein* Perfekt, separable verbs) | Verb data (later schema) | Owner-confirmed self-authored; regional notes preserved | Unverified |
| A1–B1 grammar notes (`docs/grammar/`) | Later grammar links | Reference | Unverified |
| *German Visual Dictionary for Dummies* | Topic discovery only | Not self-authored; never copy text or images | Not applicable |


## 1. Uploaded source evidence

| Item | SHA-256 | Verification |
|---|---|---|
| `german_data_and_engine.js` (418,263 bytes) | `338a4ae8f9d2e58c8e768b0ae97fee3febc613ac7ab60037edc082a9b224f4e2` | Parsed; vocabulary module isolated |
| `course/vocabulary-data.js` (82,085 bytes) | `9028460b1815a832b25efd958600b8bb6baf8d4c783e2d36eea3de78a90b810a` | Extracted from both ZIPs; byte-identical to the bundle module after removing generated wrapper boundaries |
| `For more info ONLY.zip` | `5c2331ec84cc6ec4420a917483e867408b33177e0ab65d96d3063f35344f5379` | Inner vocabulary module matched |
| `ONLY FOR REFF IF NEEDED MORE INFO.zip` | `08a72efec721ed728017906e7e79589e85751f130970fd45ec9e59936b976703` | Inner vocabulary module matched |
| `Main Reff for german.rar` | `7e4193bbd943908621cb4b807141eb45fbd5443ff1834305be9b2b9ef2ef9d64` | Container hash only; inner file not extracted |

No external SHA-256 manifest was supplied. Do not mark the ZIP/RAR archives as validated against an owner manifest. The vocabulary module is safe for the reference-only dictionary because the same extracted module bytes were found in both ZIPs and the bundle; this does not certify its content as editorially reviewed or license-cleared for a curated noun curriculum.

The parsed module contains 80 topics and 2,946 entries: A1 1,331, A2 1,031, B1 584. Article markers are der 692, die 825, das 377 and absent 1,052. Source levels are retained as source labels. The module has no POS, plural or example fields; no such data is synthesized.
Per-record provenance for any future curated import follows the manifest row in [VOCABULARY_SCHEMA_V2.md](VOCABULARY_SCHEMA_V2.md) section 10.
