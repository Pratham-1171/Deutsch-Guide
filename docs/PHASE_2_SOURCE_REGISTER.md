# Phase 2 Source Register

**Status:** Module-level verification is complete for four selected JavaScript modules: `vocabulary-data.js`, `word-reference-data.js`, `phrase-reference-data.js` and `german-core.js`. Each module's extracted bytes match across both uploaded ZIP snapshots and the concatenated JS bundle. This is not external owner-manifest or full-archive verification; the RAR inner files and self-authored PDFs remain unverified. See [PHASE_2_FIELD_MAPPING.md](PHASE_2_FIELD_MAPPING.md) and [PHASE_2_BASELINE.md](PHASE_2_BASELINE.md).

Verification is recorded per layer: module byte identity, uploaded container hash, and owner-manifest verification are distinct. All four listed JavaScript modules have byte-identity evidence across both ZIPs and the bundle. Only `vocabulary-data.js` is a candidate feed for the reviewed learner catalogue; `word-reference-data.js`, `phrase-reference-data.js` and `german-core.js` are mapped as reference/future-schema material and are not learner-catalogue imports.

| Source | Planned use | Policy | Verification |
|---|---|---|---|
| `course/vocabulary-data.js` | Read-only reference dictionary; later reviewed vocabulary candidates | Module bytes identical in both ZIP snapshots and bundle; source level kept separate; no POS/plural/example fields | **Module verified; archive-manifest verification pending** |
| `course/word-reference-data.js` | Pronunciation rules, opposites, synonyms | Reference only; no learner-catalog fields | **Module verified** (identical in both ZIPs and the bundle); owner-manifest verification pending |
| `course/phrase-reference-data.js` | Verb, collocation, connector and pattern data | Future verb/phrase schemas; no noun import | **Module verified** (identical in both ZIPs and the bundle); owner-manifest verification pending |
| `course/german-core.js` | Engine and lexicon code | Not a learner-vocabulary source; assess NLP interaction in Chunk 4 | **Module verified** (identical in both ZIPs and the bundle); owner-manifest verification pending |
| Self-authored vocabulary PDFs (1,000 words by topic, 200 spoken patterns) | Primary content | Owner-confirmed self-authored; editorial review still required | Unverified |
| Self-authored verb PDFs (irregular verbs, *sein* Perfekt, separable verbs) | Verb data (later schema) | Owner-confirmed self-authored; regional notes preserved | Unverified |
| A1–B1 grammar notes (`docs/grammar/`) | Later grammar links | Reference | Unverified |
| *German Visual Dictionary for Dummies* | Topic discovery only | Not self-authored; never copy text or images | Not applicable |


## 1. Uploaded source evidence

| Item | SHA-256 | Verification |
|---|---|---|
| `german_data_and_engine.js` (418,263 bytes) | `338a4ae8f9d2e58c8e768b0ae97fee3febc613ac7ab60037edc082a9b224f4e2` | Parsed; vocabulary module isolated |
| `course/vocabulary-data.js` (82,085 bytes) | `9028460b1815a832b25efd958600b8bb6baf8d4c783e2d36eea3de78a90b810a` | Extracted from both ZIPs; byte-identical to the bundle module after removing generated wrapper boundaries |
| `course/word-reference-data.js` (20,903 bytes) | `14fe386216ac39b7194961c8e9ece4797e61f549d11015d04456048f7c765d55` | Extracted from both ZIPs; exact bytes found in the concatenated bundle |
| `course/phrase-reference-data.js` (23,469 bytes) | `86ca3e2376f769d558bd0315e25822df7b62a897de9f62beef7924dda0936143` | Extracted from both ZIPs; exact bytes found in the concatenated bundle |
| `course/german-core.js` (51,022 bytes) | `0018677752b6754f9bb82a79ae1700e61705ccae7cda6cca0266ed10dae31fe5` | Extracted from both ZIPs; exact bytes found in the concatenated bundle |
| `For more info ONLY.zip` | `5c2331ec84cc6ec4420a917483e867408b33177e0ab65d96d3063f35344f5379` | Inner vocabulary module matched |
| `ONLY FOR REFF IF NEEDED MORE INFO.zip` | `08a72efec721ed728017906e7e79589e85751f130970fd45ec9e59936b976703` | Inner vocabulary module matched |
| `Main Reff for german.rar` | `7e4193bbd943908621cb4b807141eb45fbd5443ff1834305be9b2b9ef2ef9d64` | Container hash only; inner file not extracted |

No owner-supplied external SHA-256 manifest was included with the original uploads. The separately generated reference-pack index is a derived inventory, not an owner-authored checksum authority. The computed ZIP and RAR container hashes are recorded above, but do not claim archive-wide validation against an external owner manifest. The RAR inner files remain unextracted. Module-level byte identity is established only for the four named JavaScript modules; it does not certify their linguistic content as editorially reviewed or license-cleared for a curated noun curriculum.

The parsed module contains 80 topics and 2,946 entries: A1 1,331, A2 1,031, B1 584. Article markers are der 692, die 825, das 377 and absent 1,052. Source levels are retained as source labels. The module has no POS, plural or example fields; no such data is synthesized.
Per-record provenance for any future curated import follows the manifest row in [VOCABULARY_SCHEMA_V2.md](VOCABULARY_SCHEMA_V2.md) section 10.


### Additional module verification (23 December 2026)

| File | Bytes | SHA-256 |
|---|---:|---|
| `course/word-reference-data.js` | 20,903 | `14fe386216ac39b7194961c8e9ece4797e61f549d11015d04456048f7c765d55` |
| `course/phrase-reference-data.js` | 23,469 | `86ca3e2376f769d558bd0315e25822df7b62a897de9f62beef7924dda0936143` |
| `course/german-core.js` | 51,022 | `0018677752b6754f9bb82a79ae1700e61705ccae7cda6cca0266ed10dae31fe5` |

Each module is byte-identical across the two uploaded ZIP snapshots and appears verbatim in `german_data_and_engine.js`. See [PHASE_2_FIELD_MAPPING.md](PHASE_2_FIELD_MAPPING.md) for structure-level mapping and exclusions. The RAR is retained by container hash only; it has not been extracted.
