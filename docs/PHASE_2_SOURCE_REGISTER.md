# Phase 2 Source Register

**Status:** Skeleton. No source has been verified, because the original archives have not been supplied. See [PHASE_2_BASELINE.md](PHASE_2_BASELINE.md).

A source may be marked **Verified** only after its SHA-256 matches `02_REFERENCE_INDEX/SHA256SUMS.txt`. Nothing is rebuilt from summaries.

| Source | Planned use | Policy | Verification |
|---|---|---|---|
| `course/vocabulary-data.js` | Topic vocabulary candidates | Candidate evidence; source level kept separate | Unverified |
| `course/word-reference-data.js` | Meanings, pronunciation, word relations | Candidate evidence | Unverified |
| `course/phrase-reference-data.js` | Phrase and verb metadata | Inventory only; no bulk import as nouns | Unverified |
| Self-authored vocabulary PDFs (1,000 words by topic, 200 spoken patterns) | Primary content | Owner-confirmed self-authored; editorial review still required | Unverified |
| Self-authored verb PDFs (irregular verbs, *sein* Perfekt, separable verbs) | Verb data (later schema) | Owner-confirmed self-authored; regional notes preserved | Unverified |
| A1–B1 grammar notes (`docs/grammar/`) | Later grammar links | Reference | Unverified |
| *German Visual Dictionary for Dummies* | Topic discovery only | Not self-authored; never copy text or images | Not applicable |

Per-record provenance follows the manifest row in [VOCABULARY_SCHEMA_V2.md](VOCABULARY_SCHEMA_V2.md) section 10.
