# Phase 2A — Vocabulary Learning Section

**Status:** First slice merged (PR #38, `842f2599895c0b99f3519dc45ffa7ada61807c93`); automated validation passed (Flutter CI #287, platform validation #86). The owner confirmed manual Vocabulary browser checks passed on Android and Web (24 December 2026). Later catalog expansions require the reviewed source workflow in the Phase 2 plan.
**Date:** 19 December 2026, updated 23 December 2026 · Built on `main` at `dab6651`.
**Controlling documents:** [ADVANCEMENT_ROADMAP.md](ADVANCEMENT_ROADMAP.md), [PHASE_2_VOCABULARY_SOURCE_PLAN.md](PHASE_2_VOCABULARY_SOURCE_PLAN.md), [VOCABULARY_SCHEMA_V2.md](VOCABULARY_SCHEMA_V2.md).

## 1. Goal

Replace the Vocabulary tab placeholder with a real learner-facing section built only on the **reviewed A1 catalog** (61 curated nouns). The 2,946-entry Dictionary stays a separate, read-only reference.

| Dictionary (`/dictionary`) | Vocabulary (`/vocabulary`) |
|---|---|
| Find any reference word | Learn selected curriculum words |
| 2,946 source entries, A1–B1 source labels | 61 reviewed A1 records |
| Read-only, unreviewed reference | Reviewed learning content |
| Source level labels are evidence only | `level` is the reviewed app level |

## 2. This slice (implemented)

- **Browser** (`VocabularyScreen`): search by German word (with or without article), English meaning or plural; umlauts match with or without dots (`kuche`, `kueche`, `Küche`); topic filter with counts; alphabetical list; clear empty, error and retry states; link to the Dictionary.
- **Word detail** (`VocabularyWordScreen`, `/vocabulary/:wordId`): article and lemma, level, topic, English meaning, plural, German example with its English translation.
- **Data integrity:** nothing is invented. A record without a plural shows "No plural form recorded." The catalog, IDs, schema version and every other screen are unchanged.
- **Level filter:** not shown. Only A1 exists. Add it when a second reviewed level is in the catalog.

Tests: browse logic (`test/features/vocabulary/vocabulary_browser_test.dart`), screens with an in-memory repository (`vocabulary_screen_test.dart`), and the route (`test/core/routing/vocabulary_route_test.dart`).

## 3. Not changed

A1 lessons and answer keys, SRS review and schedules, the NLP lexicon, the Dictionary, the baseline fixture and the schema validators.

## 4. Deferred, with reasons

| Item | Why it waits |
|---|---|
| "Learned" / "needs revision" marks | SRS review already records Again/Hard/Good/Easy per word. A second status would create two competing progress systems. It needs the learner-progress design (Phase 3) and a decision on how it relates to SRS. |
| Link from a word to review | SRS review serves due words only. A per-word "practise this" needs a product decision and must fit the Phase 3 learner-progress model. Manual persistence checks are owner-confirmed complete. |
| Catalog expansion (more A1, then A2/B1) | The seven schema decisions are approved. The Home & Household audit now lists 71 source-only candidates and a ten-word shortlist, all `needs_review`; see [PHASE_2_CHUNK3_HOME_HOUSEHOLD_CANDIDATE_AUDIT.md](PHASE_2_CHUNK3_HOME_HOUSEHOLD_CANDIDATE_AUDIT.md). Obtain editorial approval and provenance before any additive catalog change. Never import from the Dictionary directly. |
| Level filter | Needs a second level. |
| Word examples beyond the stored one | Not in the data. Do not generate. |

## 5. Gates that still apply

- Every new record needs human approval, authoritative article/plural/meaning checks, reviewed CEFR evidence, original paired examples and a provenance-manifest row.
- Keep the 61 existing A1 entries, A1 lessons, answer keys, SRS schedules, Dictionary payload and NLP lexicon protected.
- Use the approved schema decisions; never import reference-only dictionary rows directly.
- English interface text; German learning content. No Gujarati.


**24 December 2026 — Phase 2 Chunk 3 candidate audit:** the Home & Household source audit is documented in [PHASE_2_CHUNK3_HOME_HOUSEHOLD_CANDIDATE_AUDIT.md](PHASE_2_CHUNK3_HOME_HOUSEHOLD_CANDIDATE_AUDIT.md). The Vocabulary UI still reads the original 61 reviewed A1 records; the 71 source-only candidates and ten-word shortlist are not in the learner catalog. No production UI or data changed in this audit step.
