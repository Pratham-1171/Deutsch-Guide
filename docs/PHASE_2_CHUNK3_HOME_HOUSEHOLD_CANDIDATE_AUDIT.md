# Phase 2 Chunk 3 — Home & Household Candidate Audit

**Status:** Candidate audit complete; all 71 source-only rows remain `needs_review`. No row is approved for import and no production asset has changed.
**Audit date:** 24 December 2026.
**Controlling documents:** [Master roadmap](ADVANCEMENT_ROADMAP.md) · [Phase 2 source plan](PHASE_2_VOCABULARY_SOURCE_PLAN.md) · [Vocabulary schema](VOCABULARY_SCHEMA_V2.md) · [Phase 2 baseline](PHASE_2_BASELINE.md).

## 1. Verified source and reproducibility

- Source module: `course/vocabulary-data.js` extracted from both preserved ZIP snapshots.
- Module bytes: 82,085; SHA-256 `9028460b1815a832b25efd958600b8bb6baf8d4c783e2d36eea3de78a90b810a`. The extracted bytes are identical in both ZIPs.
- ZIP 1: `For more info ONLY.zip`; container SHA-256 `5c2331ec84cc6ec4420a917483e867408b33177e0ab65d96d3063f35344f5379`.
- ZIP 2: `ONLY FOR REFF IF NEEDED MORE INFO.zip`; container SHA-256 `08a72efec721ed728017906e7e79589e85751f130970fd45ec9e59936b976703`.
- Concatenated bundle: `german_data_and_engine.js`; container SHA-256 `338a4ae8f9d2e58c8e768b0ae97fee3febc613ac7ab60037edc082a9b224f4e2`. The module hash is recorded in [PHASE_2_FIELD_MAPPING.md](PHASE_2_FIELD_MAPPING.md).
- No owner-provided checksum manifest was available. This audit proves byte identity for the module, not full archive verification. RAR inner files and self-authored PDFs remain excluded.

## 2. Comparison against the current app catalog

| Measure | Count |
|---|---:|
| Home & Household topic rows in source | 94 |
| Rows with an article marker | 82 |
| Exact `(article, lemma)` matches among the existing 61 learner-catalog records | 11 |
| Source-only article-bearing candidates | **71** |
| Rows without an article marker (not included in this noun-candidate table) | 12 |

The 11 matches are already in the `home` catalog and remain unchanged: `Haus`, `Wohnung`, `Zimmer`, `Küche`, `Tür`, `Fenster`, `Tisch`, `Stuhl`, `Bett`, `Lampe` and `Schlüssel`. Matching used exact article plus lemma. The 71 source-only candidate pairs were also checked against all 80 topics: none repeats elsewhere with the same article/lemma pair, and none has the same lemma elsewhere with a conflicting article.

**Source rows without an article marker (excluded from this noun slice):**

| Source key | Entry | Source gloss |
|---:|---|---|
| 563 | `putzen` | to clean |
| 564 | `aufräumen` | to tidy up |
| 565 | `wohnen` | to live / reside |
| 566 | `umziehen` | to move (house) |
| 567 | `renovieren` | to renovate |
| 568 | `sauber` | clean |
| 569 | `schmutzig` | dirty |
| 570 | `gemütlich` | cozy |
| 576 | `reparieren` | to repair |
| 577 | `bauen` | to build |
| 580 | `mieten` | to rent |
| 614 | `möbliert` | furnished |

These 12 entries are not imported as nouns. Their source forms are verbs/adjectives (`putzen`, `aufräumen`, `wohnen`, `umziehen`, `renovieren`, `sauber`, `schmutzig`, `gemütlich`, `reparieren`, `bauen`, `mieten`, `möbliert`) and require a separate POS schema or later review.

## 3. Full source-only candidate register

All rows below are article-bearing source candidates, **not certified nouns**. The source supplies only key, article marker, German text, English gloss, topic and source CEFR label. It does not supply POS, plural or examples. Every row therefore remains `needs_review`.

| Source key | Article | German source text | Source English gloss | Source level | Decision |
|---:|---|---|---|---|---|
| 525 | das | Wohnzimmer | living room | A1 (source label) | `needs_review` |
| 526 | das | Schlafzimmer | bedroom | A1 (source label) | `needs_review` |
| 527 | das | Badezimmer | bathroom | A1 (source label) | `needs_review` |
| 529 | der | Flur | hallway | A1 (source label) | `needs_review` |
| 530 | der | Balkon | balcony | A1 (source label) | `needs_review` |
| 531 | der | Garten | garden | A1 (source label) | `needs_review` |
| 534 | die | Wand | wall | A1 (source label) | `needs_review` |
| 535 | der | Boden | floor | A1 (source label) | `needs_review` |
| 536 | die | Decke | ceiling / blanket | A1 (source label) | `needs_review` |
| 537 | das | Dach | roof | A1 (source label) | `needs_review` |
| 540 | das | Sofa | sofa | A1 (source label) | `needs_review` |
| 542 | der | Schrank | cabinet / closet | A1 (source label) | `needs_review` |
| 543 | das | Regal | shelf | A1 (source label) | `needs_review` |
| 545 | der | Spiegel | mirror | A1 (source label) | `needs_review` |
| 546 | der | Teppich | carpet | A1 (source label) | `needs_review` |
| 547 | der | Vorhang | curtain | A1 (source label) | `needs_review` |
| 548 | das | Kissen | pillow | A1 (source label) | `needs_review` |
| 549 | der | Herd | stove | A1 (source label) | `needs_review` |
| 550 | der | Ofen | oven | A1 (source label) | `needs_review` |
| 551 | der | Kühlschrank | refrigerator | A1 (source label) | `needs_review` |
| 552 | die | Waschmaschine | washing machine | A1 (source label) | `needs_review` |
| 553 | der | Fernseher | television | A1 (source label) | `needs_review` |
| 554 | die | Heizung | heating | A1 (source label) | `needs_review` |
| 556 | die | Treppe | stairs | A1 (source label) | `needs_review` |
| 557 | der | Aufzug | elevator | A1 (source label) | `needs_review` |
| 558 | die | Garage | garage | A1 (source label) | `needs_review` |
| 559 | der | Keller | basement | A1 (source label) | `needs_review` |
| 560 | der | Dachboden | attic | A1 (source label) | `needs_review` |
| 561 | die | Miete | rent | A1 (source label) | `needs_review` |
| 562 | der | Vermieter | landlord | A1 (source label) | `needs_review` |
| 571 | der | Nachttisch | nightstand | A1 (source label) | `needs_review` |
| 572 | die | Steckdose | electrical outlet | A1 (source label) | `needs_review` |
| 573 | der | Müll | trash | A1 (source label) | `needs_review` |
| 574 | die | Klingel | doorbell | A1 (source label) | `needs_review` |
| 575 | das | Werkzeug | tool | A1 (source label) | `needs_review` |
| 578 | die | Adresse | address | A1 (source label) | `needs_review` |
| 579 | die | Vermieterin | landlady | A1 (source label) | `needs_review` |
| 581 | die | Möbel | furniture | A1 (source label) | `needs_review` |
| 582 | die | Vase | vase | A1 (source label) | `needs_review` |
| 583 | der | Wecker | alarm clock | A1 (source label) | `needs_review` |
| 584 | die | Kerze | candle | A1 (source label) | `needs_review` |
| 585 | der | Kamin | fireplace | A1 (source label) | `needs_review` |
| 586 | die | Tapete | wallpaper | A1 (source label) | `needs_review` |
| 587 | die | Fliese | tile | A1 (source label) | `needs_review` |
| 588 | die | Gardine | sheer curtain | A1 (source label) | `needs_review` |
| 589 | das | Bücherregal | bookshelf | A1 (source label) | `needs_review` |
| 590 | die | Kommode | dresser | A1 (source label) | `needs_review` |
| 591 | der | Schreibtisch | desk | A1 (source label) | `needs_review` |
| 592 | der | Sessel | armchair | A1 (source label) | `needs_review` |
| 593 | die | Matratze | mattress | A1 (source label) | `needs_review` |
| 594 | das | Laken | bedsheet | A1 (source label) | `needs_review` |
| 595 | die | Bettdecke | duvet | A1 (source label) | `needs_review` |
| 596 | der | Staubsauger | vacuum cleaner | A1 (source label) | `needs_review` |
| 597 | der | Besen | broom | A1 (source label) | `needs_review` |
| 598 | der | Eimer | bucket | A1 (source label) | `needs_review` |
| 599 | der | Schwamm | sponge | A1 (source label) | `needs_review` |
| 600 | das | Reinigungsmittel | cleaning product | A1 (source label) | `needs_review` |
| 601 | die | Mülltonne | trash bin | A1 (source label) | `needs_review` |
| 602 | der | Rasenmäher | lawnmower | A1 (source label) | `needs_review` |
| 603 | die | Terrasse | terrace / patio | A1 (source label) | `needs_review` |
| 604 | der | Zaun | fence | A1 (source label) | `needs_review` |
| 605 | das | Tor | gate | A1 (source label) | `needs_review` |
| 606 | die | Mauer | wall (exterior) | A1 (source label) | `needs_review` |
| 607 | der | Briefkasten | mailbox | A1 (source label) | `needs_review` |
| 608 | das | Erdgeschoss | ground floor | A1 (source label) | `needs_review` |
| 609 | das | Stockwerk | floor / story | A1 (source label) | `needs_review` |
| 610 | die | Etage | floor / level | A1 (source label) | `needs_review` |
| 611 | die | Nebenkosten | utility costs | A1 (source label) | `needs_review` |
| 612 | der | Hausmeister | caretaker / janitor | A1 (source label) | `needs_review` |
| 613 | die | Hausordnung | house rules | A1 (source label) | `needs_review` |
| 615 | der | Anschluss | connection / hookup | A1 (source label) | `needs_review` |

## 4. Editorial flags and exclusions

- `Möbel` (source key 581) is explicitly marked plural-only in Goethe Deutsch Online A1 Chapter 8. The approved schema decision defers plural-only nouns until a v2 `numberBehavior` adapter exists; it is not eligible for the v1 slice.
- `Balkon` (key 530) has two valid plural forms, `Balkons` and `Balkone`, in Duden. The v1 learner record stores one plural string, so it is held until the preferred form and learner presentation are explicitly decided.
- `Decke` (key 536) has distinct household senses (ceiling and blanket); a single source gloss joins them with `/`. The intended sense must be selected before creating an A1 record.
- `Boden` (key 535), `Schrank` (key 542), `Terrasse` (key 603) and `Anschluss` (key 615) have glosses or lexical contexts that warrant sense/usage checking; the source gloss is not accepted verbatim as learner content.
- `Müll` (key 573), `Werkzeug` (key 575), `Möbel` (key 581) and `Nebenkosten` (key 611) need number-behavior/countability review before any v1 decision.
- `Adresse` (key 578) needs a topic-taxonomy decision; its presence under Home & Household does not automatically make `home` the best learner topic.
- `Vermieter` / `Vermieterin` (keys 562 / 579) are related gendered role nouns. Both require individual meaning and CEFR review; do not merge them.
- Source A1 is evidence only. Goethe Deutsch Online A1 Chapter 8 contains several terms listed in the provisional shortlist below, while Duden labels some of those words as part of its Goethe-Zertifikat B1 word list. This is a curriculum-source difference to record, not a reason to overrule the project CEFR policy. The A1 placement remains a proposal for owner/editor review.

## 5. Proposed first-slice shortlist — not approved or imported

The following ten records are a review shortlist, not an approval. Their article/plural and everyday sense are supported by Goethe Deutsch Online A1 Chapter 8 (pages 3–6) and/or Duden. The examples below are newly authored drafts, not copied from the Goethe course. `A1` is proposed because the terms occur in the Goethe A1 apartment/home unit and the source module labels them A1; the external source-level differences noted above still need editorial sign-off.

| Key | Proposed noun | Proposed plural | English meaning | New example (draft) | English translation | Decision |
|---:|---|---|---|---|---|---|
| 525 | das Wohnzimmer | Wohnzimmer | living room | Das Wohnzimmer ist groß. | The living room is big. | `needs_review` |
| 526 | das Schlafzimmer | Schlafzimmer | bedroom | Das Schlafzimmer ist klein. | The bedroom is small. | `needs_review` |
| 527 | das Badezimmer | Badezimmer | bathroom | Das Badezimmer hat ein Fenster. | The bathroom has a window. | `needs_review` |
| 540 | das Sofa | Sofas | sofa | Das Sofa ist bequem. | The sofa is comfortable. | `needs_review` |
| 552 | die Waschmaschine | Waschmaschinen | washing machine | Die Waschmaschine ist neu. | The washing machine is new. | `needs_review` |
| 561 | die Miete | Mieten | rent | Die Miete ist hoch. | The rent is high. | `needs_review` |
| 603 | die Terrasse | Terrassen | terrace / patio | Die Terrasse ist sonnig. | The terrace is sunny. | `needs_review` |
| 608 | das Erdgeschoss | Erdgeschosse | ground floor | Meine Wohnung ist im Erdgeschoss. | My apartment is on the ground floor. | `needs_review` |
| 549 | der Herd | Herde | stove | Der Herd ist in der Küche. | The stove is in the kitchen. | `needs_review` |
| 542 | der Schrank | Schränke | cupboard | Der Schrank ist neben dem Bett. | The cupboard is next to the bed. | `needs_review` |

### Shortlist evidence

| Word | A1 course evidence | Dictionary check |
|---|---|---|
| `Wohnzimmer` | Appears in the Chapter 8 A1 example sentence for `bequem`. | Duden declension: plural `Wohnzimmer`. |
| `Schlafzimmer` | Explicit A1 glossary headword with article and zero-marked plural. | Duden confirms `das Schlafzimmer`, plural `Schlafzimmer`. |
| `Badezimmer` | Explicit A1 glossary headword with article and zero-marked plural. | Duden confirms `das Badezimmer`, plural `Badezimmer`. |
| `Sofa` | Explicit A1 glossary headword with article and `-s` plural. | Duden confirms `das Sofa`, plural `Sofas`. |
| `Waschmaschine` | Explicit A1 glossary headword with article and `-n` plural. | Duden confirms `die Waschmaschine`, plural `Waschmaschinen`. |
| `Miete` | Explicit A1 glossary headword with article and `-n` plural. | Duden confirms `die Miete`, plural `Mieten` for the rental-price sense; the separate nominalized-infinitive sense has no plural. |
| `Terrasse` | Explicit A1 glossary headword with article and `-n` plural. | Duden confirms `die Terrasse`, plural `Terrassen`. |
| `Erdgeschoss` | Explicit A1 glossary headword with article and `-e` plural. | Duden confirms `das Erdgeschoss`, plural `Erdgeschosse`. |
| `Herd` | Explicit A1 glossary headword with article and `-e` plural. | Duden confirms `der Herd`, plural `Herde`. |
| `Schrank` | Explicit A1 glossary headword with article and `Schränke` plural. | Duden confirms `der Schrank`, plural `Schränke`. |

**Do not import this shortlist yet.** In particular, the approved schema decisions require source-specific traceability, human review, a recorded reviewer/date, and at least one level-evidence value for every approved manifest row. This report has not created approved manifest rows.

## 6. Sources and references

1. Goethe-Institut, *Deutsch Online A1 — Glossary, Chapter 8: Deine Wohnung ist schön*, especially pages 3–6. The course lists articles/plurals for `Schlafzimmer`, `Badezimmer`, `Sofa`, `Flur`, `Erdgeschoss`, `Keller`, `Aufzug`, `Garten`, `Herd`, `Schrank`, `Waschmaschine`, `Miete` and `Terrasse`, and uses `Wohnzimmer` in an A1 example. <https://lernen.goethe.de/deutschonline/A1/PDF/EN/A1_deutschonline_course_vocabulary_8.pdf>
2. Duden word/declension references used for cross-checks: <https://www.duden.de/deklination/substantive/Wohnzimmer>, <https://www.duden.de/deklination/substantive/Schlafzimmer>, <https://www.duden.de/deklination/substantive/Badezimmer>, <https://www.duden.de/rechtschreibung/Sofa>, <https://www.duden.de/rechtschreibung/Waschmaschine>, <https://www.duden.de/rechtschreibung/Miete_Pacht>, <https://www.duden.de/rechtschreibung/Terrasse>, <https://www.duden.de/rechtschreibung/Flur_Raum>, <https://www.duden.de/rechtschreibung/Garten>, <https://www.duden.de/rechtschreibung/Keller_Raum>, <https://www.duden.de/rechtschreibung/Aufzug>, <https://www.duden.de/rechtschreibung/Herd>, <https://www.duden.de/rechtschreibung/Schrank_Moebel_Abweichung>, <https://www.duden.de/rechtschreibung/Balkon> and <https://www.duden.de/deklination/substantive/Erdgeschoss>.
3. Existing app comparison and schema rules: [PHASE_2_A1_COMPARISON_REPORT.md](PHASE_2_A1_COMPARISON_REPORT.md), [PHASE_2_FIELD_MAPPING.md](PHASE_2_FIELD_MAPPING.md), [VOCABULARY_SCHEMA_V2.md](VOCABULARY_SCHEMA_V2.md).

## 7. Exit status and next step

- Source extraction and byte verification: complete for the four selected JS modules under the existing field-mapping record; current audit independently rechecked the vocabulary module against both ZIPs.
- Exact source-to-catalog comparison: complete for Home & Household candidates (82 article-bearing rows, 11 existing matches, 71 source-only pairs).
- POS, article/plural, meaning, level and examples for all 71: **not** reviewed; all remain `needs_review`.
- Proposed ten-word first slice: prepared for review only; no catalog, manifest, SRS, lesson, answer-key or NLP changes.
- Next: obtain editorial approval for the shortlist and any corrections; finish the Duden/reference cross-check for each accepted record; then create approved provenance-manifest rows and implement the small additive catalog update in a separate PR with schema, protected-content, SRS idempotency and NLP regression tests.

**29 December 2026 update:** the section 5 shortlist has been reviewed. Ten records are approved for a future import and eleven flagged words are deferred; see [PHASE_2_CHUNK3_HOME_HOUSEHOLD_EDITORIAL_REVIEW.md](PHASE_2_CHUNK3_HOME_HOUSEHOLD_EDITORIAL_REVIEW.md). The 71 audit rows otherwise remain `needs_review`.