# Phase 2 Chunk 3 — Home & Household Editorial Review (Slice 1)

**Status:** Editorial review complete. Ten records approved for a **future, separate** import PR. **Nothing is imported**: the app catalog still has the same 61 records and `contentVersion` 1.
**Review date:** 29 December 2026 · **Reviewer:** Claude, on the owner's delegated authority. The owner's approval of the import PR is the final sign-off.
**Inputs:** [Candidate audit](PHASE_2_CHUNK3_HOME_HOUSEHOLD_CANDIDATE_AUDIT.md) · [Schema and decisions](VOCABULARY_SCHEMA_V2.md) · [Field mapping](PHASE_2_FIELD_MAPPING.md).
**Data files (not read by the app):** [`phase2/slice1_home_household_proposed_records.json`](phase2/slice1_home_household_proposed_records.json) and [`phase2/slice1_home_household_manifest.json`](phase2/slice1_home_household_manifest.json). Both are checked by `test/data/phase2_home_household_slice_test.dart`.

## 1. Approved records (10)

All are nouns, level A1, topic `home`, `schemaVersion` 1, no new fields. IDs follow the lemma rule.

| ID | Article + noun | Plural | English meaning | Example (new, authored for this app) |
|---|---|---|---|---|
| `noun.wohnzimmer` | das Wohnzimmer | Wohnzimmer | living room | Das Wohnzimmer ist groß. / The living room is big. |
| `noun.schlafzimmer` | das Schlafzimmer | Schlafzimmer | bedroom | Das Schlafzimmer ist klein. / The bedroom is small. |
| `noun.badezimmer` | das Badezimmer | Badezimmer | bathroom | Das Badezimmer hat ein Fenster. / The bathroom has a window. |
| `noun.sofa` | das Sofa | Sofas | sofa | Das Sofa ist bequem. / The sofa is comfortable. |
| `noun.waschmaschine` | die Waschmaschine | Waschmaschinen | washing machine | Die Waschmaschine ist neu. / The washing machine is new. |
| `noun.miete` | die Miete | Mieten | rent | Die Miete ist hoch. / The rent is high. |
| `noun.terrasse` | die Terrasse | Terrassen | terrace (patio) | Die Terrasse ist sonnig. / The terrace is sunny. |
| `noun.erdgeschoss` | das Erdgeschoss | Erdgeschosse | ground floor | Meine Wohnung ist im Erdgeschoss. / My apartment is on the ground floor. |
| `noun.herd` | der Herd | Herde | stove (cooker) | Der Herd ist in der Küche. / The stove is in the kitchen. |
| `noun.schrank` | der Schrank | Schränke | cupboard | Der Schrank steht neben dem Bett. / The cupboard is next to the bed. |

**Editorial changes to the shortlist:** one example was changed (`Schrank`: `ist` → `steht`, the natural verb for furniture). English meanings follow the catalog's style of short qualifiers, as in `friend (male)`: `terrace (patio)`, `stove (cooker)`. Each example is a short present-tense sentence that uses the word, in line with the existing records.

## 2. Verification per word

**Article and plural**

| Word | Evidence | Result |
|---|---|---|
| Schlafzimmer, Badezimmer | Goethe Deutsch Online A1 ch. 8 glossary: `das Schlafzimmer, -`, `das Badezimmer, -` | Confirmed, zero-marked plural |
| Sofa | Same glossary: `das Sofa, -s`; also a headword in the Start Deutsch 1 list | Confirmed |
| Waschmaschine | Glossary: `die Waschmaschine, -n` | Confirmed |
| Miete | Glossary: `die Miete, -n` (rent); Start Deutsch 1 lists it under `mieten` | Confirmed |
| Terrasse | Glossary: `die Terrasse, -n`; Duden: plural `die Terrassen` | Confirmed twice |
| Erdgeschoss | Glossary: `das Erdgeschoss, -e`; Wiktionary declension table: plural `Erdgeschosse` | Confirmed |
| Herd | Glossary: `der Herd, -e`; Start Deutsch 1 headword | Confirmed |
| Schrank | Glossary: `der Schrank, Schränke`; Start Deutsch 1: `der Schrank, -ä, e` | Confirmed |
| Wohnzimmer | Duden: `das Wohnzimmer; … Plural: die Wohnzimmer`. Not a glossary headword. | Confirmed (Duden) |

**Part of speech:** all ten are nouns (Duden gives *Substantiv* with gender, or the Goethe glossary lists them with articles and plurals). The source marks articles only; this review is what confirms POS.

## 3. CEFR level: disagreements and resolution

The source module labels all ten A1. That label is evidence only. A1 is approved only with independent evidence.

| Evidence level | Words |
|---|---|
| On the official **Start Deutsch 1 (A1)** word list *and* in the Goethe A1 course glossary | Sofa, Miete, Herd, Schrank |
| Headword in Goethe's own **A1 course** glossary (chapter 8, housing), not on the exam list | Schlafzimmer, Badezimmer, Waschmaschine, Terrasse, Erdgeschoss |
| Used in a Goethe A1 course sentence and transcript, not a glossary headword | Wohnzimmer |

**Disagreement.** Duden marks `Terrasse`, `Erdgeschoss` and `Wohnzimmer` with "belongs to the vocabulary of the Goethe-Zertifikat B1", and `Terrasse` and `Erdgeschoss` are not on the Start Deutsch 1 list.

**Resolution: keep A1.** Duden's marker states list membership in a roughly 2,400-unit B1 vocabulary; it does not say a word is first required at B1. The same marker sits on `Wohnzimmer`, a word Goethe's own A1 course uses. Goethe's A1 course teaches `Terrasse` and `Erdgeschoss` in its housing unit, including the can-do phrase "Ich wohne im Erdgeschoss". The three are recorded with `editorial_judgement` in their level evidence, and the disagreement is written into each manifest note.

Not checked: whether Duden carries the same marker on the other seven words.

## 4. Sense and ambiguity decisions

- **Miete:** one sense, rent paid for a home. An unrelated homonym (stored crops) is not part of this record, so no sense suffix is needed.
- **Terrasse:** the house/outdoor sense (Duden sense 1). The geological "terrace" sense is out of scope.
- **Schrank:** the source gloss `cabinet / closet` is replaced by Goethe's `cupboard`.
- **Herd:** `stove (cooker)` covers both common English words.
- **Erdgeschoss:** `ground floor`; American "first floor" is not used as the meaning.

## 5. Deferred (not approved)

Eleven flagged candidates are recorded as `deferred` with reasons in the manifest: `Möbel` and `Nebenkosten` (plural-only), `Balkon` (two plurals), `Decke` and `Anschluss` (several senses), `Boden`, `Müll` and `Werkzeug` (usage or countability), `Adresse` (topic placement), `Vermieter` and `Vermieterin` (separate meaning and level review). The other 50 source-only Home & Household rows stay `needs_review`.

## 6. Sources

1. Goethe-Institut, *Deutsch Online A1 — Glossary, Chapter 8*: <https://lernen.goethe.de/deutschonline/A1/PDF/EN/A1_deutschonline_course_vocabulary_8.pdf> (read in full; verified).
2. Goethe-Zertifikat A1 *Start Deutsch 1* Wortliste: <https://www.goethe.de/pro/relaunch/prf/ca/A1_SD1_Wortliste_02.pdf> (read in full; verified).
3. Duden: <https://www.duden.de/rechtschreibung/Terrasse>, <https://www.duden.de/rechtschreibung/Erdgeschoss>, <https://www.duden.de/rechtschreibung/Wohnzimmer>; explanation of the B1 marker: <https://www.duden.de/hilfe/wussten-sie-schon> (read during this review).
4. Wiktionary declension table for `Erdgeschoss`, used as a cross-check for its plural.

The candidate audit also cites Duden pages for Schlafzimmer, Badezimmer, Sofa, Waschmaschine, Miete, Herd and Schrank. They were **not** re-fetched in this review. Those words' articles and plurals rest on the Goethe glossary, which is a primary source.

## 7. Limits and what happens next

- The source module has no plurals, examples or POS; every one here is editorial and the examples are new text.
- This review checked only the ten words and the listed deferrals. The other 50 candidates are untouched.
- No change to the 61 existing records, A1 lessons, answer keys, SRS scheduling, NLP or the Dictionary.
- **Next:** a separate, additive import PR that adds these ten records, raises the catalog `contentVersion`, and keeps the baseline and SRS tests green. That PR needs the owner's explicit approval to merge.
