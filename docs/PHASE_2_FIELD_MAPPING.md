# Phase 2 — Source Field Mapping (Chunk 2)

**Status:** Complete for the four verified JavaScript modules. This maps each verified source structure to the canonical vocabulary schema ([VOCABULARY_SCHEMA_V2.md](VOCABULARY_SCHEMA_V2.md)) and states what is **not** mapped.
**Date:** 23 December 2026. No production data, lessons, answer keys, NLP, SRS or Dictionary data changed.

## 1. Verification evidence

Each module below was extracted from both uploaded ZIP snapshots. Each pair is byte-identical, and the exact bytes appear verbatim inside the uploaded `german_data_and_engine.js` bundle (418,263 bytes, SHA-256 `338a4ae8f9d2e58c8e768b0ae97fee3febc613ac7ab60037edc082a9b224f4e2`). The ZIP snapshots differ elsewhere; this result applies only to the four named modules.

| Module (`course/…`) | Bytes | SHA-256 |
|---|---:|---|
| `vocabulary-data.js` | 82,085 | `9028460b1815a832b25efd958600b8bb6baf8d4c783e2d36eea3de78a90b810a` |
| `word-reference-data.js` | 20,903 | `14fe386216ac39b7194961c8e9ece4797e61f549d11015d04456048f7c765d55` |
| `phrase-reference-data.js` | 23,469 | `86ca3e2376f769d558bd0315e25822df7b62a897de9f62beef7924dda0936143` |
| `german-core.js` | 51,022 | `0018677752b6754f9bb82a79ae1700e61705ccae7cda6cca0266ed10dae31fe5` |

**Limits of this verification:** no owner-supplied `SHA256SUMS.txt`/`FILE_MANIFEST.csv` was included with the original uploads. The generated reference-pack index is a derived inventory, not an owner-authored checksum authority. The RAR (`Main Reff for german.rar`, container SHA-256 `7e4193bbd943908621cb4b807141eb45fbd5443ff1834305be9b2b9ef2ef9d64`) is retained but not extracted; its inner files remain excluded.

## 2. `vocabulary-data.js` → learner schema

2,946 records in 80 topics. Record shape: `n | article | de | en`, with topic name and CEFR label from the enclosing topic.

| Source field | Canonical target | Rule |
|---|---|---|
| `n` | Provenance `sources[].key` | Traceability only. Never a learner or SRS ID. |
| `article` (`der`/`die`/`das`; `-` = none) | `article` | Copy only after review. `-` means no source article marker; it does not prove part of speech. |
| `de` | `lemma` | Copy exactly; normalise only as the schema allows (trimmed, composed, capitalised). Different spellings are reviewed, never merged automatically. |
| `en` | `meaningEn` (candidate) | Candidate gloss. May contain several senses, `/`, or qualifiers such as `(m)`; an editor selects the learner sense. |
| topic name | `topicId` | Map to one of the seven existing topic IDs per slice; keep the original in provenance (decision 6). |
| topic CEFR label | Provenance `sourceLevel` | Evidence only. Reviewed `level` is an editorial decision with `levelEvidence`. |
| — | `plural` | **Not in source.** Editorial. |
| — | `exampleDe`, `exampleEn` | **Not in source.** Editorial. |
| — | `partOfSpeech` | **Not in source.** An article marker does not prove a noun; review confirms it. |
| — | `numberBehavior`, `senseGloss` | v2 only; editorial. |

## 3. `word-reference-data.js`

| Structure | Shape | Mapping | Status |
|---|---|---|---|
| `PRONUNCIATION_RULES` | `{letter, context, sound, examples[[de,en]], note}` | Pronunciation guidance. Not learner vocabulary. | Reference only; future pronunciation content |
| `OPPOSITES` | `[de, en, de, en]` rows | Word relations (antonyms). | Reference only; no relation field in the schema |
| `SYNONYMS` | `{word, en, syn[[de,en]]}` | Word relations (synonyms). | Reference only |

None of these supply plural, example, article or POS data for nouns. A pair may later link two reviewed records once a relations field exists; that needs its own schema decision.

## 4. `phrase-reference-data.js`

| Structure | Shape | Mapping | Status |
|---|---|---|---|
| `VERB_DETAILS` | `{infinitive, meaning, level, praesens{…}, …}` | Verb conjugation data. | Future verb schema (reserved `verb.` namespace) |
| `VERB_USAGE` | keyed by verb: frequency, meaning, contexts | Verb usage notes. | Future verb schema |
| `VERB_COMPARISONS` | `{a, b, meanings, examples, correct}` | Grammar exercise content. | Not vocabulary; out of scope |
| `COLLOCATIONS` | `{phrase, en, verb, ex, exEn}` | Phrase data with example sentences. | Future phrase schema. Do **not** reuse `ex`/`exEn` as a noun's example without review. |
| `CONNECTORS` | `{word, func, clause, order, level, meaning, ex}` | Grammar content. | Out of scope |
| `PATTERNS` | `[n, pattern, function, de, en]` | Spoken patterns. | Future pattern content |
| `RESOURCES` | `{name, url, desc, tags}` | External links. | Excluded |
| `WORD_FAMILIES` | `{root, en, level, members[{de, en, pos}]}` | Related words with a POS string (for example `noun (f)`). | Candidate evidence for POS and gender cross-checks only; no plurals |

## 5. `german-core.js`

Engine and generator code with a separate internal noun lexicon. The `NOUNS` records are constructed through `N(art,de,pl,en,enPl,t,lvl,x)`, so they **do include** article (`art`), German plural (`pl`), English meaning (`en`), English plural (`enPl`), topic tags (`t`), an internal level (`lvl`) and optional flags such as `mass`. These are engine-internal records, not entries from the learner-catalog source module and not canonical learner-catalog records. Do not automatically copy them into `a1_vocabulary.json` or the Dart NLP lexicon. Their use for cross-checking or any future engine/NLP bridge requires a separate comparison, editorial validation, provenance and behavior-parity tests in Chunk 4.

## 6. What this means for the first reviewed slice

- Only `vocabulary-data.js` feeds candidates, and only its article, lemma, gloss, topic and source level.
- Every plural, example, POS and reviewed level is written by an editor and checked against an authoritative German reference (for example Duden or DWDS). The reference used is recorded in the manifest row `note`.
- The other verified modules are not mapped into the learner catalog.

## 7. Provenance for existing records

For the 59 existing A1 records with a source match, the match (source key, article, level, topic) is in [PHASE_2_A1_COMPARISON_REPORT.md](PHASE_2_A1_COMPARISON_REPORT.md). The two records with no source match (`Name`, `Sprache`) are app-originated. Formal manifest rows are created for records added or changed in each approved slice, so no approval is recorded on anyone's behalf.
