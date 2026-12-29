# Phase 2 — Vocabulary Source Audit and Integration Plan

**Status:** PR #35's read-only Dictionary, PR #38's Vocabulary browser, PR #40's schema/field mapping, PR #41's Phase 1 runtime sign-off and PR #42's Home & Household audit are merged. Flutter CI #294 (PR #41), post-merge Flutter CI #295 and platform validation #89 passed; Flutter CI #296 (PR #42) passed. Post-merge Flutter CI #297 and platform validation #90 both passed on the PR #42 merge commit. PR #43's initial Flutter CI #298 and final-head CI #299 passed both Linux and Windows jobs; PR #43 merged as `f0141fabe40958ce0eb7ef75dd5f9151444aeef0`. The seven schema decisions are approved. Phase 1 manual runtime acceptance is owner-confirmed complete. Four selected JavaScript modules remain byte-verified and mapped; full archive provenance is still partial because the owner checksum manifest is absent, the RAR is not extracted and self-authored PDFs/grammar materials remain unverified. The Home & Household audit records 94 rows, 82 article-bearing rows, 11 exact matches to the current catalog and 71 source-only candidates; ten records are now approved for a future additive import; eleven flagged candidates are deferred and the remaining 50 stay `needs_review`. No production learner data changed. Next gate: a separate additive import PR with a content-version increment and regression checks; owner sign-off is required before merge.
**Canonical roadmap:** [ADVANCEMENT_ROADMAP.md](ADVANCEMENT_ROADMAP.md)  
**Source index:** [GERMAN_REFERENCE_MASTER.md](GERMAN_REFERENCE_MASTER.md)  
**Data contract baseline:** [LEARNING_CONTENT_FOUNDATION.md](LEARNING_CONTENT_FOUNDATION.md)  
**Current app baseline:** `assets/learning_content/v1/a1_vocabulary.json`, `assets/curriculum/v1/a1.json`, `lib/features/vocabulary/data/vocabulary_repository.dart`, `lib/features/nlp/domain/german_lexicon.dart`.

This document defines the next data phase. It is a plan, not an authorization to bulk-import the preserved archive or to rewrite existing learning content.

---

## Owner-authorized limited exception — read-only reference dictionary

The owner has explicitly requested that the uploaded concatenated JS vocabulary module be processed and made usable in the app before the Phase 1 hands-on runtime gates are closed. This is a narrow exception to the phase dependency, not a waiver of it.

Allowed scope:
- Use only the extracted `course/vocabulary-data.js` module matched byte-for-byte in both supplied ZIP snapshots and in the concatenated JS bundle.
- Package all 2,946 entries and 80 topic definitions as a separate read-only asset for the existing `/dictionary` route.
- Preserve the original source key, article marker (missing becomes null), German text, English gloss, topic and source CEFR label.
- Show source labels as source labels. Do not infer POS, plurals or examples.
- Exclude all reference entries from the curated A1 learner asset, SRS, NLP lexicon and curriculum.

Still blocked / not authorized by this exception:
- Importing any source-only row into the curated A1 learner catalogue or SRS.
- Treating every article-bearing row as an independently verified noun.
- Promoting A2/B1 source labels to reviewed curriculum placement.
- Editing A1 lessons, answer keys or NLP behavior.
- Claiming Phase 1 is closed, or that the full Phase 2 audit/integration is complete.
- Declaring the entire ZIP/RAR archive set checksum-verified. No external checksum manifest was supplied and the RAR inner module was not extracted.

Evidence and comparison are recorded in `PHASE_2_BASELINE.md`, `PHASE_2_SOURCE_REGISTER.md` and `PHASE_2_A1_COMPARISON_REPORT.md`. The reference dictionary implementation was squash-merged in PR #35 as `cc0316d802172d5f6940644957ae6af1a5509875`. Flutter CI #50716525398 passed Linux and Windows on the final PR head. The PR #34 lint fix is included in the squash commit.

## 1. Outcome

Build a reviewed, versioned and traceable vocabulary source for Deutsch Guide by comparing the preserved German reference materials against the app's current vocabulary, A1 curriculum and on-device NLP lexicon. Integrate approved records in small, testable slices.

The source archive contains useful A1/A2/B1 vocabulary and language-engine material. Its labels and implementation do not automatically establish CEFR suitability, linguistic correctness or compatibility with the Flutter app.

## 2. Entry conditions

Phase 2 implementation may begin only after all Phase 1 closure gates are met and PR #31 is merged. This prerequisite is now satisfied by the owner-confirmed sign-off recorded on 24 December 2026:

- The resolver-generated `pubspec.lock` is committed and the final Phase 1 CI run passes.
- Owner-confirmed manual acceptance covers SRS review and persistence after restart/reload on Android, served Web and Windows, plus the Web worker/WASM checks and Android/Web Vocabulary browser checks.
- The README, roadmap, Phase 1 plan and runtime checklist record this acceptance. Device/browser versions and raw measurements were not supplied and are not asserted.

For the first reviewed noun slice, use only the exact `course/vocabulary-data.js` module whose bytes were matched across the uploaded concatenated bundle and both ZIP snapshots (module SHA-256 is recorded in `PHASE_2_BASELINE.md`). The additional verified modules (`word-reference-data.js`, `phrase-reference-data.js`, `german-core.js`) are mapped for reference/future-schema use only; they do not feed the learner catalogue. Do not use RAR inner files or unverified PDFs. No owner-supplied checksum manifest was included, so the complete ZIP/RAR archive set is not certified.

## 3. Scope and source policy

### In scope

- Inventory vocabulary records and word-reference data from the preserved source snapshots.
- Compare candidates with the current A1 vocabulary asset, current A1 lesson chunks/answers and the existing Dart NLP lexicon.
- Audit lemma, part of speech, article, plural, English sense, CEFR label, topic, example quality, source path and provenance.
- Define stable identifiers and a versioned canonical data contract that can grow beyond nouns without breaking current A1/SRS consumers.
- Produce exact-duplicate, likely-duplicate, conflict, missing-field, source-only and app-only reports.
- Integrate a first owner-reviewed A1 vocabulary slice; prepare clear reports for A2/B1 candidates without silently promoting them into A1.
- Derive supplemental NLP lexical metadata only where the canonical data is sufficient and regression tests prove existing behavior is preserved.

### Approved source groups

Use [GERMAN_REFERENCE_MASTER.md](GERMAN_REFERENCE_MASTER.md) to locate the original source material. The source index identifies, among others:

- `course/vocabulary-data.js` — topic-based vocabulary candidates.
- `course/word-reference-data.js` — pronunciation, word relations and word-reference candidates.
- `course/phrase-reference-data.js` — phrases, collocations and verb/phrase metadata; inventory for traceability, but do not bulk-import it as noun vocabulary.
- The self-authored vocabulary and verb PDFs listed in [LEARNING_CONTENT_FOUNDATION.md](LEARNING_CONTENT_FOUNDATION.md), which are approved project sources subject to editorial validation.

The *German Visual Dictionary for Dummies* is reference-only for topic discovery. Do not copy its protected text, pages or illustrations. Do not copy the reference app's UI, LMS, authentication, backend migrations or course-engine implementation into this Flutter app.

### Explicitly out of scope

- Bulk import of every A1/A2/B1 record in one change.
- Claiming A2 or B1 completeness, or promoting records based only on a source CEFR label.
- Rewriting `assets/curriculum/v1/a1.json`, its lesson chunks, exercises or answer keys.
- Replacing the existing Dart NLP engine, importing JavaScript engine code, or changing established NLP feedback without a separate tested migration.
- Adding unreviewed synonyms or semantic answer grading to SRS.
- Editing/enrolling reference vocabulary through a new learner UI, teacher features, analytics, cloud sync or Supabase schema changes. The owner-approved read-only dictionary exception is documented above.
- Gujarati or any additional learner-facing interface language.
- Full offline-app execution or offline-launch acceptance tests.

## 4. Current data baseline and compatibility rules

The current `a1_vocabulary.json` is a separate, versioned A1 noun catalog. Its v1 record contract includes:

- Stable `id`, German singular `lemma`, `partOfSpeech`, CEFR `level`.
- Nominative singular `article` (`der`, `die`, `das`) and `plural`.
- `meaningEn`, `topicId`, paired `exampleDe` and `exampleEn`.

The current `VocabularyRepository` only loads A1 and validates unique IDs and lemmas, one CEFR level per catalog, a supported article, and a non-empty plural when present. The SRS integration consumes approved A1 noun fields. Keep this contract stable for the first noun slice.

The lesson curriculum is a separate asset. Treat `assets/curriculum/v1/a1.json` as protected source data: no content or answer-key changes during this phase unless a separate, owner-approved migration has a before/after report and regression tests.

### Schema and ID policy

1. Preserve every existing ID exactly. Never derive a new ID by changing an existing lemma spelling, translation or CEFR level.
2. New IDs must be deterministic, unique and independent of the assigned CEFR level; use a part-of-speech namespace and a documented collision strategy.
3. Match exact duplicates using Unicode-normalized text, part of speech and canonical lemma. Use conservative normalization; do not collapse umlaut spellings or `ß/ss` variants automatically.
4. Distinguish homonyms and separate meanings with explicit sense records or stable sense suffixes; do not merge records solely because English meanings overlap.
5. Keep original source level and reviewed app level as separate provenance values. A source tag is evidence, not an automatic CEFR decision.
6. Keep source metadata (archive, relative path, source key, source version/checksum, review decision and review note) in a traceable source manifest. Do not overload the learner-facing English meaning or example fields with editorial notes.
7. Do not expand the current v1 noun schema in place to fit verbs, phrases or other parts of speech. Define a compatible v2 schema/adapter before a wider record shape is introduced.

## 5. Delivery chunks

### Chunk 0 — Phase entry and baseline

**Deliverables:** source manifest, data baseline and protected-content test plan.

1. Confirm Phase 1 merge and inspect the merged main commit.
2. Obtain the original reference snapshots and verify the supplied checksum manifest.
3. Inventory current A1 vocabulary entries, A1 curriculum units/lessons/exercises, SRS-consumed fields and Dart NLP lexicon entries.
4. Record file hashes, record counts and schema versions before modifying any asset.
5. Define a no-change baseline for A1 lesson text, exercise prompts, options, answer keys and accepted answers.

**Exit:** all inputs are available, checksums match, and the current app baseline is recorded. No production data changes.

### Chunk 1 — Canonical schema, provenance and IDs

**Deliverables:** documented canonical noun schema, source register and ID rules.

1. Map every field from current app assets and each source archive to a canonical field or an explicit "not supported" decision.
2. Define canonical lemma normalization, sense handling, POS values, CEFR evidence, topic identifiers and provenance.
3. Preserve current A1 v1 record compatibility; document when a v2 asset/adapter is required.
4. Add sample records and schema validation fixtures without replacing the production catalog.
5. Document unresolved decisions instead of silently guessing.

**Exit:** schema and ID policy are approved; all required fields and migration boundaries are testable.

### Chunk 2 — Source comparison and conflict report

**Deliverables:** reproducible comparison report with provenance.

For each source record, compare it with app data and classify it as:

- Exact duplicate.
- Likely duplicate or orthographic variant requiring review.
- Same lemma with a different sense.
- Article or plural disagreement.
- Meaning or usage disagreement.
- Example/translation mismatch.
- CEFR or topic disagreement.
- Source-only candidate.
- App-only record.

Every report row must identify the source archive/path/key, source level, candidate canonical key and decision status. Do not automatically choose whichever source is newest or largest. Do not overwrite current app data with an unresolved conflict.

**Exit:** every candidate in the first A1 import slice has an explicit reviewed decision; unresolved records are excluded.

### Chunk 3 — First reviewed A1 noun slice

**Deliverables:** candidate register, owner/editor-reviewed decision log, then a small additive catalog update and regression tests.

**Candidate-audit checkpoint (24 December 2026):** the Home & Household source comparison is complete. The detailed report lists all 71 source-only article-bearing candidates, the 11 existing exact matches, the 12 no-article rows excluded from this noun slice, editorial flags and a proposed ten-word shortlist. None is approved or imported. The proposed article/plural/sense/example fields remain drafts; final manifest rows must only be created after human sign-off and authoritative reference checks.

1. Select a coherent topic slice of high-value A1 nouns from the approved sources.
2. Review gender/article, nominative plural, core English sense, topic, naturalness of examples and CEFR evidence.
3. Preserve IDs and records already consumed by SRS. New records receive new stable IDs and are enrolled only through the existing idempotent catalog path.
4. Increment `contentVersion` and include a source manifest/report with the change.
5. Keep `assets/curriculum/v1/a1.json` and all its answer keys unchanged.
6. Do not add guessed synonyms to the accepted SRS answer set.

**Exit:** imported records pass human review and automated catalog validation; existing learner schedule rows remain stable.

### Chunk 4 — NLP lexicon reconciliation

**Deliverables:** a reviewed mapping from canonical vocabulary metadata to safe NLP lexical data.

1. Compare catalog lemmas/articles/plurals against `GermanLexicon` and related NLP models/rules.
2. Identify missing terms and conflicts; keep explicit hand-authored entries where the source catalog lacks needed inflections or POS evidence.
3. Generate or update only a supplemental lexicon artifact from approved records. Do not replace verb-form, morphology or grammar-rule tables with noun data.
4. Add regression tests for existing tokenization, POS hints, lemma behavior, article detection and established A1 lesson feedback.
5. Prove that unknown words remain unknown rather than guessed from spelling.

**Exit:** the supplemental lexicon is reproducible and regression tests show no removal or unintended behavior change.

### Chunk 5 — CI, quality review and handoff

**Deliverables:** auditable release slice and next-slice proposal.

1. Run JSON/schema validation, duplicate and stable-ID checks, curriculum-preservation tests, vocabulary repository tests, NLP tests, formatting, analysis and Flutter CI.
2. Review the generated diff and confirm no unrelated UI, backend, SRS algorithm or A1 lesson edits slipped into the slice.
3. Update README, master roadmap, this plan, Learning Content Foundation and source manifest.
4. Record source checksums, imported record IDs, decisions, tests and unresolved candidates.
5. Propose the next slice only after this one passes all acceptance criteria.

**Exit:** the approved A1 slice is merged with a complete audit trail and all checks pass.

## 6. Automated and human validation

### Automated validation

- Valid JSON and supported schema version.
- Non-empty required fields, supported part-of-speech/article values and valid CEFR labels.
- Unique stable IDs and canonical lemma/sense keys.
- Every imported record has source provenance and an approved review status.
- A1-only asset has no accidental A2/B1 entries.
- Existing A1 curriculum baseline and answer keys are unchanged.
- Existing SRS records keep their IDs and schedule fields; repeated catalog initialization does not reset schedules.
- Current NLP regression suite passes; generated lexicon does not silently remove existing terms or alter established output.
- Flutter formatting, analysis and full tests pass.

### Human review

- Articles and plurals checked individually.
- Meanings distinguish relevant senses and are natural in English.
- German examples are grammatical, natural and level-appropriate; English examples faithfully match them.
- CEFR placement is supported by teaching context, not merely copied from an archive label.
- Topics and lesson links are pedagogically sensible.
- Copyright/licence and source attribution are respected.

## 7. Definition of done

Phase 2 is complete only when:

- Exact source snapshots and checksums are recorded.
- A reproducible vocabulary inventory and duplicate/conflict report are committed.
- Canonical schema, ID and provenance policies are documented.
- Every imported record in the agreed A1 slice has passed human review and automated validation.
- Existing A1 lesson content and answer keys remain unchanged, or any approved exception has its own migration evidence and tests.
- SRS compatibility and NLP regression behavior are proven.
- README, master roadmap and this plan reflect merged files, actual tests, imported record IDs and known limitations.

## 8. Risks and controls

| Risk | Control |
|---|---|
| Source archive is incomplete or a file is reconstructed from a snippet | Require original snapshot and checksum verification before comparison. |
| CEFR source tags are treated as authoritative | Preserve source level separately and require editorial CEFR review. |
| Duplicate matching merges distinct senses or spelling variants | Use conservative Unicode normalization and human conflict resolution. |
| Article/plural conflicts enter the SRS queue | Exclude unresolved records from import; keep existing catalog unchanged. |
| A1 exercise answers change accidentally | Protect the curriculum baseline and run lesson/answer-key regression tests. |
| Generated lexicon alters existing NLP behavior | Generate only supplemental metadata and require behavior-parity tests. |
| Archive engine/LMS code is copied into Flutter without design | Keep engine/UI/backend code out of scope; port only reviewed data contracts. |

## 9. Work protocol

- Follow [ADVANCEMENT_ROADMAP.md](ADVANCEMENT_ROADMAP.md) before every chunk.
- Work in small topic-based slices; never bulk-import a whole archive.
- Update README, master roadmap, this plan and the relevant data/architecture document at every implementation step.
- Record validation outcomes exactly; skipped checks are not passed.
- Keep existing A1 material and NLP behavior protected.
- Do not begin curated Phase 2 data import, SRS expansion or NLP bridging until Phase 1 is closed and merged. The owner's read-only dictionary exception is limited to reference lookup and does not satisfy these gates.

**19 December 2026 — Phase 2 Chunk 0 started:** recorded the app baseline in `docs/PHASE_2_BASELINE.md` and added a frozen baseline fixture, `tool/phase2_baseline.dart` and `test/data/phase2_baseline_test.dart` to protect A1 vocabulary IDs, the A1 curriculum and the NLP lexicon. Chunk 0 is not complete: the original source archives and checksum manifest have not been supplied, and the Android, Web and Windows Phase 1 manual checks are still open. CI validation of the new test is pending.

**19 December 2026 — Phase 2 Chunk 1 drafted:** proposed the canonical vocabulary schema, ID policy, provenance manifest and source register (`docs/VOCABULARY_SCHEMA_V2.md`, `docs/PHASE_2_SOURCE_REGISTER.md`) with executable validators and fixtures (`test/support/vocabulary_schema.dart`, `test/data/vocabulary_schema_test.dart`). Production data is unchanged and all 61 current records satisfy the frozen v1 contract. Awaiting owner approval; archive field mapping and seven editorial decisions remain open. CI validation pending.

## 10. Chunk 2 — source verification and field mapping

**Status:** The JavaScript-module verification and field-mapping subtask is complete for four selected modules. The broader archive/PDF audit remains partial; do not describe all of Chunk 2 as closed.

**Completed for the four verified modules:**

1. Verified `course/vocabulary-data.js`, `course/word-reference-data.js`, `course/phrase-reference-data.js` and `course/german-core.js` by extracting each from both uploaded ZIP snapshots and confirming byte identity with the exact module bytes in `german_data_and_engine.js`.
2. Recorded byte sizes and SHA-256 values in `PHASE_2_SOURCE_REGISTER.md` and mapped each structure in `PHASE_2_FIELD_MAPPING.md`.
3. Confirmed that `vocabulary-data.js` has 2,946 records in 80 topics and provides only source key, article marker, lemma, English gloss, source topic and source CEFR label. It provides no POS, plural or example fields.
4. Mapped `word-reference-data.js` as pronunciation rules and word relations; `phrase-reference-data.js` as verb, collocation, connector, pattern and word-family data; and `german-core.js` as engine/lexicon code. None is treated as a direct learner-noun import.
5. Approved the seven schema/editorial decisions by owner delegation; the adopted rules are recorded in section 13 of `VOCABULARY_SCHEMA_V2.md`.

**Still open in the broader source audit:**

- No owner-supplied `SHA256SUMS.txt`/`FILE_MANIFEST.csv` was included with the original uploads. Computed container hashes and the generated reference-pack index are not an owner-authored checksum authority.
- The RAR is retained and its container hash is recorded, but its inner files remain unextracted and unverified.
- The self-authored vocabulary and verb PDFs and the A1–B1 grammar notes have not been individually inventoried, hashed and mapped in this repository source register.
- The first learner-catalog candidate feed remains limited to `course/vocabulary-data.js`; plural, examples, POS and reviewed CEFR placement require editorial review and authoritative evidence. The other JavaScript modules remain reference/future-schema material.

**Chunk 2 exit gate:** complete only after every source intended for use is verified, its fields are mapped, owner decisions are resolved or deferred, and the frozen baseline tests remain green. The four-module mapping subtask is complete; the broader source audit is not.

**24 December 2026 — Phase 1 gate closed; Chunk 3 opened:** the owner confirmed all manual verification passed and the app works as intended. Flutter CI #292 and platform validation #88 also passed on the current PR #40 merge commit. Begin the first candidate audit with **Home & Household**: the source comparison lists 71 A1 article-bearing rows in this topic, but they are candidates rather than approved nouns. Review each against the existing catalog and authoritative linguistic references; propose no more than 10 additions in the first implementation slice, and import fewer if evidence warrants. Every included row must have approved article, plural, POS, meaning, reviewed CEFR level, original example, source provenance and manifest evidence. No existing ID or curriculum content may be rewritten.

## 11. 19 December 2026 — Reference dictionary preparation record

- Uploaded `german_data_and_engine.js`: 418,263 bytes; SHA-256 `338a4ae8f9d2e58c8e768b0ae97fee3febc613ac7ab60037edc082a9b224f4e2`.
- Isolated `course/vocabulary-data.js`: 82,085 bytes; SHA-256 `9028460b1815a832b25efd958600b8bb6baf8d4c783e2d36eea3de78a90b810a`. Its bytes match the internal module in both ZIP snapshots and the concatenated bundle after generated wrapper separators are removed.
- Parse: 80 topics, 2,946 entries (A1 1,331; A2 1,031; B1 584); article markers der 692, die 825, das 377, absent 1,052. Every source key is unique.
- The source module contains no POS, plural or example fields. All rows remain reference material; source level labels are not app-reviewed CEFR decisions.
- Corrected app comparison: 56 app-meaning coverage matches, 3 meaning disagreements, 2 app-only entries and no article disagreement among the 59 lemma/article matches. Two coverage matches carry `source_has_additional_senses`; one carries `meaning_nuance` because the app has a parenthetical qualifier. There are 654 unmatched A1 article-bearing source rows (653 distinct lemma/article pairs); these are candidates only.
- Source-internal flags: six repeated lemma/article rows (Übung, Text, Niveau groups), two same-lemma/different-article rows (Verlobte), and three multi-word/unusual lemma rows. No automatic merging or approval.
- A compressed read-only reference asset, integrity manifest, `/dictionary` UI, repository, search/level/topic/article filters and tests are on the feature branch. This data does not replace the existing 61-record A1 catalog and does not enter SRS.
- Draft PR #35 is open. CI #256's gzip/format issues were corrected with `archive 4.7.1`, a regenerated `pubspec.lock` and Flutter 3.50.1 formatting. CI #262 passed format and analysis but exposed a missing `ValueKey` import, over-strict gloss equality in the comparison helper, and an asset-load timing dependency in the screen filter test. The import is fixed; app gloss sets are now allowed to be covered by source gloss sets, with additional senses still represented as editorial flags; UI tests inject a small fixture while the repository test verifies the real 2,946-record bundle. Flutter CI #276 passed formatting, analysis, full tests, SRS-enabled navigation, Android APK build/upload, Web SQLite setup and build, and Windows SRS build. PR #35 remains open/draft and unmerged while the separate PR #34 dependency is resolved; the dictionary remains on the feature branch and is not yet in `main`. The final comparison reports 56 `meaning_coverage_match`, 3 `meaning_disagreement`, 2 `app_only`, with two additional-source-sense flags and one parenthetical nuance. Full curated-import work remains blocked by Phase 1 runtime acceptance and complete archive provenance.


**21 December 2026 — PR #35 merged; next gates clarified:** the read-only reference dictionary is now on `main` as squash commit `cc0316d802172d5f6940644957ae6af1a5509875`; CI #50716525398 passed Linux and Windows. The validated source scope for any first A1 noun slice is limited to `course/vocabulary-data.js`, byte-matched across the JS bundle and two ZIP snapshots. The RAR inner content and external checksum manifest remain unverified and must not be used. The next blockers are Phase 1 hands-on persistence evidence on Android, served Web and Windows, plus owner approval of the seven schema recommendations now recorded in `VOCABULARY_SCHEMA_V2.md`. No curated records or SRS rows were changed by PR #35.


**24 December 2026 — Schema decisions approved; JavaScript-module mapping recorded:** the seven section 13 decisions are approved by owner delegation. Four selected modules are byte-identical across both ZIP snapshots and the bundle, and the field mapping is documented in `PHASE_2_FIELD_MAPPING.md`. This completes the four-module verification/mapping subtask, not the broader archive/PDF audit. No production data or SRS rows changed. At the time of this schema-mapping checkpoint, Phase 1 runtime acceptance had not yet been signed off; the subsequent owner-confirmed closure and Chunk 3 opening are recorded below.


**Chunk 3 execution order (24 December 2026):** (1) **complete** the Home & Household source-candidate register and exact comparison; see `PHASE_2_CHUNK3_HOME_HOUSEHOLD_CANDIDATE_AUDIT.md`; (2) complete human/editorial decisions and authoritative dictionary checks for each proposed record, with CEFR conflicts resolved; (3) select no more than 10 clean nouns (or fewer); (4) create manifest rows only for approved records and add schema/content tests; (5) update the catalog additively and increment `contentVersion`; (6) prove the baseline, SRS idempotency and NLP regression behavior. The audit/report PR must merge before any asset mutation. All 71 source-only rows and all 10 shortlist entries remain `needs_review` until approved; 71 is not a target or promise for import.


**24 December 2026 — Home & Household candidate audit complete:** the exact `course/vocabulary-data.js` source module was extracted from both ZIP snapshots (82,085 bytes; SHA-256 `9028460b1815a832b25efd958600b8bb6baf8d4c783e2d36eea3de78a90b810a`). The Home & Household topic has 94 rows, 82 with an article marker, 11 exact matches in the existing A1 catalog and 71 source-only pairs. Cross-topic duplicate checks found no other exact article/lemma pair or conflicting article for the 71 candidates. Twelve no-article rows are kept outside the noun register. A ten-word shortlist has A1-course and dictionary references plus original example drafts, but all remain `needs_review`; no catalog or manifest approval was committed. See `PHASE_2_CHUNK3_HOME_HOUSEHOLD_CANDIDATE_AUDIT.md`.

**29 December 2026 — Phase 2 Chunk 3 editorial review of Home & Household slice 1:** ten nouns (Wohnzimmer, Schlafzimmer, Badezimmer, Sofa, Waschmaschine, Miete, Terrasse, Erdgeschoss, Herd, Schrank) were reviewed individually against the Goethe A1 course glossary, the Start Deutsch 1 word list and Duden, and approved for a future import. Eleven flagged words are deferred with reasons. The Duden "B1 vocabulary" marker on Terrasse, Erdgeschoss and Wohnzimmer is recorded as a disagreement and resolved to A1. Provenance manifest rows and content tests are added (`docs/PHASE_2_CHUNK3_HOME_HOUSEHOLD_EDITORIAL_REVIEW.md`). **Nothing is imported:** the app catalog is unchanged at 61 records. The import is a separate PR that needs owner approval.
