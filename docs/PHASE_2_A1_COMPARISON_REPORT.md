# Phase 2 — Source Comparison: A1 Reference Vocabulary

**Status:** Reference evidence only. Nothing in this report is approved for the curated A1 noun catalog or SRS. All source-only candidates remain `needs_review`.

## 1. Source verification

| Item | Evidence |
|---|---|
| Bundle | `german_data_and_engine.js`, 418,263 bytes, SHA-256 `338a4ae8f9d2e58c8e768b0ae97fee3febc613ac7ab60037edc082a9b224f4e2` |
| Vocabulary module | `course/vocabulary-data.js`, 82,085 bytes, SHA-256 `9028460b1815a832b25efd958600b8bb6baf8d4c783e2d36eea3de78a90b810a` |
| ZIP snapshot 1 | `For more info ONLY.zip`, SHA-256 `5c2331ec84cc6ec4420a917483e867408b33177e0ab65d96d3063f35344f5379` |
| ZIP snapshot 2 | `ONLY FOR REFF IF NEEDED MORE INFO.zip`, SHA-256 `08a72efec721ed728017906e7e79589e85751f130970fd45ec9e59936b976703` |
| RAR reference | `Main Reff for german.rar`, SHA-256 `7e4193bbd943908621cb4b807141eb45fbd5443ff1834305be9b2b9ef2ef9d64`; contents not extracted/verified in this environment |

The `course/vocabulary-data.js` files extracted from both ZIP snapshots are byte-identical. The concatenated JS bundle wraps the same module payload with generated module-boundary banners and a separator blank line; removing those generated boundaries reproduces the ZIP module byte-for-byte. No external `SHA256SUMS.txt` manifest was supplied, so the uploaded archive hashes cannot be checked against a separate owner manifest. The RAR's internal file was not verified.

## 2. Parsed vocabulary

| Measure | Count |
|---|---:|
| Topics | 80 |
| Total records | 2,946 |
| Source level A1 | 1,331 |
| Source level A2 | 1,031 |
| Source level B1 | 584 |
| `der` article supplied | 692 |
| `die` article supplied | 825 |
| `das` article supplied | 377 |
| No article supplied (`-`) | 1,052 |

All 2,946 source keys are unique. The source record shape is source key, article marker, German text, English gloss, source topic and source CEFR label. `-` is stored as a missing article. The file does **not** provide a part-of-speech field, plural forms or example sentences; an article-bearing row is not treated as proof of noun status, and the app does not infer these values.

## 3. Comparison with the current app A1 noun catalog

The existing app catalog contains 61 reviewed A1 noun records. 59 match a source lemma and article; two app entries have no matching record in this source snapshot. No article disagreement was found among the matching records. The meaning classification asks whether every English sense in the app gloss is represented by the source gloss; extra source senses are separately flagged.

| Result | Count |
|---|---:|
| Same lemma/article and app meaning covered by source gloss | 56 |
| Meaning disagreement (app sense not covered by source) | 3 |
| App-only | 2 |
| Article disagreement | 0 |

Additional review flags: 2 source records include additional senses beyond the narrower app gloss; 1 parenthetical meaning nuance (`Orange`); 4 provisional topic-map differences.

### Meaning / wording reviews

| App ID | Existing app meaning | Source gloss | Classification / review note |
|---|---|---|---|
| `noun.brot` | bread; loaf | bread | `meaning_disagreement`: app gloss adds the countable loaf sense not represented by the source. |
| `noun.rechnung` | bill; invoice | bill / check | `meaning_disagreement`: app invoice sense is not represented by the source gloss. |
| `noun.stunde` | hour; lesson | hour | `meaning_disagreement`: app lesson/class-period sense is not represented by the source. |

### Covered app meanings with additional source senses

| App ID | Existing app meaning | Source gloss | Flag |
|---|---|---|---|
| `noun.freund` | friend (male) | friend / boyfriend | `source_has_additional_senses` |
| `noun.freundin` | friend (female) | friend / girlfriend | `source_has_additional_senses` |

The app meanings are covered by the broader source glosses, but the additional source senses are disclosed for review. `noun.orange` is also covered (`orange (fruit)` → `orange`) and carries `meaning_nuance` because the source does not retain the app's parenthetical disambiguation.

### App-only entries

- `noun.name` — Name — `der` — name
- `noun.sprache` — Sprache — `die` — language

### Provisional topic-map flags

Four matches use source topics that differ from the app's current topic IDs: `noun.land`, `noun.schule`, `noun.lehrer` and `noun.lehrerin`. This is a provisional taxonomy comparison only, not proof that either topic is wrong.

## 4. Article-bearing A1 source-only candidates

The source has 713 A1 records with an article. The module has no part-of-speech field, so these are described as article-bearing candidates, not certified nouns. 654 source rows have no exact lemma/article pair in the current app catalog (653 distinct lemma/article pairs). Every candidate remains `needs_review`.

| Source topic | Rows |
|---|---:|
| Food & Drink | 107 |
| Body & Health | 79 |
| Home & Household | 71 |
| City & Places | 66 |
| Work & Professions | 65 |
| Time & Calendar | 48 |
| Family & People | 47 |
| Travel & Transportation | 46 |
| Clothing | 44 |
| School & Education | 39 |
| Numbers & Quantities | 23 |
| Colors & Shapes | 13 |
| Countries, Nationalities & Languages | 6 |

The Home & Household breakdown is expanded in [PHASE_2_CHUNK3_HOME_HOUSEHOLD_CANDIDATE_AUDIT.md](PHASE_2_CHUNK3_HOME_HOUSEHOLD_CANDIDATE_AUDIT.md). That audit distinguishes 82 article-bearing rows from 11 exact matches to the current learner catalog, leaving 71 source-only candidate pairs. All remain `needs_review`.

## 5. Source-internal review flags

| Issue | Rows |
|---|---:|
| Same lemma and article appears more than once | 6 |
| Same lemma appears with different articles | 2 |
| Multi-word/unusual lemma formatting | 3 |

Examples:

- Repeated lemma/article groups: `Übung` (keys 364, 1079), `Text` (1076, 1740), `Niveau` (1109, 2743). These occur in different topics and/or CEFR levels and are not auto-merged.
- Same lemma with two articles: `Verlobte` (`die`, key 268; `der`, key 269). Both forms are preserved for editorial review.
- Multi-word forms needing lemma/POS review: `soziale Netzwerk` (key 1228), `Erste Hilfe` (2199), `Schwarze Loch` (2170).

## 6. App integration boundary

- The complete 2,946-record reference dataset is stored separately from `a1_vocabulary.json`.
- The existing 61 A1 catalog entries, A1 curriculum, answer keys and NLP lexicon are unchanged.
- The reference dictionary displays source article only where supplied and the source CEFR label as a label, not as an editorially certified level.
- No plural, part of speech or example is invented. No reference-only record is enrolled in SRS.
- This report is reproducible from the supplied bundle and ZIP module snapshots. The ZIP module evidence is verified; the RAR and external checksum manifest remain unverified.

**Reproducibility:** run `dart tool/phase2_compare.dart --write`. The pure-Dart comparator reads the same 11 checked-in source segments and `a1_vocabulary.json`; it writes a full Markdown report and machine-readable JSON under `docs/phase2/`. Gloss comparison splits both sides on `/`, `;` and `,`, removes parenthetical gloss notes for token comparison, and classifies a record as a coverage match only when every app gloss component appears in the source gloss. Extra source senses and parenthetical nuance are separate flags; app senses missing from the source remain meaning disagreements. It never changes source/app records or makes approval decisions. `test/data/phase2_source_comparison_test.dart` protects the current comparison totals and review-state invariants.
