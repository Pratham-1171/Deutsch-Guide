# Phase 1 — SRS Vocabulary Review Implementation Plan

**Status:** Implementation merged in PR #31; PR #39 added SRS-enabled verification artifacts and PR #40 updated the schema/source documentation. Flutter CI #292 and platform validation #88 both passed on the latest PR #40 merge commit `59d54453044db17b5f31d9f53297e9b3c37ac28b`. **Runtime acceptance is closed by owner confirmation on 24 December 2026:** all manual verification passed and the app works as intended, covering Android, served Web and Windows SRS persistence/restart checks and Android/Web Vocabulary browser checks. Device/browser versions and raw database measurements were not supplied and are not invented here. Web SQLite remains an experimental package integration.
**Merged into:** `main` (PR #31)  
**Baseline:** main commit 5a08b84ebadf627552008ac0b6ba49309d35ca58 (16 December 2026)

This document is the detailed execution plan for Phase 1. The master roadmap remains the source of truth for overall ordering and product constraints. Update this plan, the master roadmap and README as each chunk advances.

---

## 1. Outcome

Deliver a first usable, learner-facing spaced-repetition session using the existing SRS service and the existing reviewed A1 noun catalog.

A learner should be able to open the review area, see how many cards are due, see a German noun with its article, type its English meaning, check the answer, read concise feedback and the approved example, choose a recall-quality rating, and progress through the due queue.

The implementation must not change A1 lesson content or answer keys. It must remain opt-in behind FF_SRS.

## 2. Verified starting point

The following existing pieces were inspected before implementation:

| Area | Current implementation | Consequence |
|---|---|---|
| Feature flag | FeatureFlags.enableSRS reads FF_SRS, default false. | Preserve the default and gate route/dashboard entry. |
| SRS engine | SrsService provides due-row lookup and atomic schedule writes. | Reuse it; do not replace its scheduling policy. |
| Grader | SrsAnswerGrader performs case-insensitive, whitespace-normalized exact matching. | Do not add semantic matching or silently remove punctuation. |
| Schedule schema | SQLite v3 has stable word_id, due date, Leitner box, interval, count and last-quality fields. | No schema migration is currently needed for the review UI. |
| A1 vocabulary model | VocabularyEntry provides ID, lemma, article, plural, English meaning, topic, German example, English example and level. | Enough approved fields exist for noun review cards. |
| A1 vocabulary asset | assets/learning_content/v1/a1_vocabulary.json contains the reviewed starter catalog. | Reuse it unchanged; do not add archive content. |
| Current due query | getDueVocabulary joins schedule rows to vocab_cache using word_id = word. | Existing A1 entries are not automatically enrolled into that cache/schedule. |
| Navigation | GoRouter route table; vocabulary is currently a placeholder route. | Add a separate SRS route; do not replace unrelated vocabulary navigation. |
| State management | Flutter Riverpod 2 providers and Consumer widgets. | Follow existing provider patterns. |
| Theme | Material 3 light/dark theme. | Use ThemeData/ColorScheme; avoid hard-coded light-only colors. |

### Main integration gap

The current vocabulary repository loads the A1 asset into typed Dart objects, but the SRS service only returns schedule rows whose word_id joins to a cached JSON payload. No production path currently populates that cache or enrolls the approved A1 catalog into the due schedule.

A review screen built without solving this gap could appear correctly but show no cards. Chunk 1 therefore creates a small repository boundary that joins the existing catalog and SRS storage.

## 3. Data contract

### Source of truth for card content

The bundled A1 vocabulary catalog remains authoritative for this phase. Each review card is identified by the catalog's stable id, not by a display string or generated database key.

Persist a JSON payload containing only the existing typed fields needed by the review UI:

- id
- lemma
- article
- plural
- meaningEn
- topicId
- exampleDe
- exampleEn
- level

Do not add derived translations, pronunciation, semantic synonyms or synthetic example sentences. Preserve umlauts and punctuation.

### Accepted answer

Only the catalog's exact meaningEn field is an accepted answer in Phase 1. The existing grader handles case and whitespace normalization. It intentionally does not remove punctuation or infer semantic equivalence. Do not split a multi-meaning string into guessed accepted variants.

### Initial enrollment semantics

- When the learner opens the enabled SRS area, load the supported A1 catalog and enroll catalog entries whose stable IDs do not yet exist in the local schedule.
- New entries are due immediately; they start in Leitner box 1 with interval 1 day, zero reviews and no prior quality.
- Cache the approved payload under the same stable ID.
- Use an atomic transaction so cache and schedule enrollment cannot be left half-complete.
- Existing schedule rows are never reset, rescheduled or overwritten by a later catalog initialization.
- Reinitializing the same catalog must be idempotent.
- When a vocabulary ID no longer exists in the active source catalog, do not show a fabricated fallback card. Preserve its existing schedule row; report/handle missing content safely rather than deleting learner history.

This is local SRS workflow storage only; it does not promise full offline app operation or cloud synchronization.

## 4. Delivery chunks

### Chunk 0 — Plan and code audit

**Status:** Complete.

Actions completed:
- Read the master roadmap and confirmed Phase 1 prerequisites and exclusions.
- Inspected SrsService, exact-answer grader, SQLite v3 schema, feature flags, GoRouter routes, dashboard widgets, theme, Riverpod usage, vocabulary repository/model, A1 catalog and current tests.
- Confirmed the A1 data-to-SRS enrollment gap.
- Defined the data contract, session behavior, tests and delivery boundaries.

Exit criteria:
- Findings are recorded in this file, the master roadmap and README.
- No application code was modified.

### Chunk 1 — Vocabulary-to-SRS connection

**Status:** Complete — implementation and tests are committed in the branch; Flutter CI #199 passed.

Implementation:
1. Add a focused SRS review repository/provider that depends on VocabularyRepository, SrsService and an injectable SQLite database.
2. Load only the existing A1 vocabulary catalog for this first UI increment.
3. Validate and serialize entries using their current stable IDs and approved fields.
4. In one SQLite transaction, cache the catalog records and create immediate due rows only for IDs not already enrolled.
5. Read due cards through the existing SRS due query and convert JSON payloads back into typed review-card models with validation.
6. Handle malformed/missing payloads as a visible safe error or skip-with-diagnostic; never guess educational data.
7. Ensure repeated initialization leaves schedule dates, box, review count and last quality unchanged.
8. Expose the enabled state from SrsService so disabled SRS returns before loading or touching the database.
9. Order equal-due-date cards by stable word ID for deterministic sessions.

Tests:
- First enrollment creates one cache row and one due schedule row per catalog noun.
- Stable IDs, article, meaning and both example fields round-trip correctly.
- Running enrollment twice produces no duplicate rows.
- A reviewed schedule remains unchanged after catalog initialization runs again.
- Entries with malformed payloads do not crash the whole app or create guessed cards.
- Database failure rolls back the enrollment transaction.

Implemented in this branch:
- Added SrsReviewRepository and Riverpod providers to connect the A1 catalog to SRS storage.
- Initial enrollment caches approved payloads and inserts missing schedule rows in one transaction.
- Existing schedule rows are not reset; disabled SRS exits without catalog or database work.
- Payloads are checked against their schedule IDs and invalid content raises a safe format error.
- Added repository tests for complete enrollment, payload round-trip, idempotency/preservation, disabled behavior, malformed payloads and transaction rollback.

Exit criteria:
- The due queue contains the existing A1 starter records on first use.
- After a review, the selected quality and next due date are persisted by SrsService.
- No vocabulary content asset or existing A1 lesson is modified.

### Chunk 2 — Review session UI

**Status:** Complete — UI implementation and widget tests passed Flutter CI #209, including formatting, analysis, full test suite, Android debug APK build/upload and Web build.

Implemented in the current branch:
- Added a dedicated SrsReviewScreen widget without adding a route or dashboard entry yet.
- Shows the A1 noun with its nominative article and plural when present.
- Checks only the existing exact-match `meaningEn` value with SrsAnswerGrader.
- Reveals the authoritative meaning and approved German/English example after submission.
- Offers Again / Hard / Good / Easy and persists the selected quality through SrsService.recordReview.
- Includes loading, disabled, recoverable load-error, empty-queue and completed-session states, plus progress and due count.
- Added widget tests for answer checking, quality persistence and the disabled state.
- Navigation and dashboard integration remain explicitly deferred to Chunk 3.


Implementation:
1. Add a dedicated SRS review screen using Material 3 components and Riverpod.
2. Load the due queue with explicit loading, error and empty states.
3. Show a session header with due count and a progress indicator.
4. Show a prompt such as die Familie; the learner types the English meaning.
5. Check the submitted value using SrsAnswerGrader.
6. Show correct/incorrect feedback, the authoritative English meaning, plural where present, and the authored German/English example.
7. Require a quality choice after feedback: Again, Hard, Good or Easy.
8. Persist with SrsService.recordReview, then advance to the next card.
9. Prevent double submission while a write is in progress and show a recoverable error if persistence fails.

UI rules:
- Interface copy in English; learning prompt in German.
- Accessible labels, keyboard submission, sensible focus and responsive layout.
- Light and dark themes must both work.
- No added animation dependency.

### Chunk 3 — Android-only navigation and feature gating

**Status:** Complete and validated by Flutter CI #49960824199 — Android-only route/dashboard integration. Web and Windows database compatibility are explicitly excluded from this chunk and remain a separate prerequisite before Phase 1 closure.

Implemented in this branch:
- Added a dedicated `/review` route that is registered only when the SRS feature flag is enabled and the runtime platform is Android.
- Added a Vocabulary review entry to both the no-Supabase demo dashboard and the Supabase-backed learner dashboard under the same gate.
- Kept the existing `/vocabulary` placeholder, A1 lesson routes, authentication redirects and onboarding behavior unchanged.
- Added pure platform-gate tests for flag-off, Android-enabled, Web and non-Android native platforms.
- No Web or Windows SRS database support is claimed or added in this chunk.

Implementation:
1. Add a dedicated route such as /review; do not repurpose /vocabulary.
2. Add a dashboard entry labelled for vocabulary review only when FeatureFlags.enableSRS is true.
3. Keep the new route out of the route table when the flag is false.
4. Ensure the existing demo dashboard and Supabase-backed learner dashboard behave consistently.
5. Preserve sign-in guards, onboarding redirects and existing A1 lesson routes.
6. Limit this chunk's implementation and acceptance to Android; do not add or claim Web/Windows SRS support here.

### Chunk 4 — Completion, integration and regression validation

**Status:** Complete and merged in PR #31. Flutter CI #235 and post-merge CI #236 passed the complete configured validation matrix.

Implementation:
1. Show the completed-session state once the loaded due queue is exhausted.
2. Show a clear no-cards-due state when there is no review work.
3. Refresh the due-count source after a review or when the screen is re-entered.
4. Add widget tests for disabled, loading, data, answer feedback, persistence, empty and complete states.
5. Add route/dashboard tests for the default-off and enabled flag builds where CI can support compile-time flag variants.
6. Retain all current SRS service and migration tests.
7. Verify A1 lesson route and dashboard regression.

Validation commands:
~~~bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build apk --debug
flutter build web
~~~

Chunk 3 navigation acceptance is Android-only. Web and Windows database-factory/SQLite compatibility must be investigated and implemented as a separate task before Phase 1 can close; Android success alone is insufficient. Do not run or add a full offline-app execution acceptance test.

## 5. Explicit exclusions

- No vocabulary imports from the external/reference archive.
- No new or rewritten A1 educational records.
- No A2/B1 vocabulary in the review UI until the later vocabulary audit/integration phase.
- No additional accepted answer variants without reviewed source data.
- No semantic answer grading or LLM calls.
- No Leitner scheduling changes or new SQLite migration unless inspection proves one is necessary; any such need must be documented and tested.
- No cloud SRS synchronization or Supabase schema changes.
- No teacher assignment, classroom workflow or progress analytics.
- No changes to existing A1 lesson content, answer keys or Dart NLP rules.
- No full offline app feature or offline launch test.

## 6. Risks and mitigations

| Risk | Mitigation |
|---|---|
| UI exists but queue is empty | Chunk 1 completes initial catalog enrollment before the UI. |
| Reopening screen resets progress | Insert only missing IDs; never replace an existing schedule row. |
| JSON payload drifts from typed catalog | Centralize encode/decode and test round-trips. |
| Answer grading rejects plausible but unreviewed variants | Use only the exact authored meaning; gather approved variants in the later vocabulary audit. |
| Learner double-taps quality buttons | Disable actions while persistence is pending. |
| Feature accidentally appears in normal builds | Gate route and dashboard entry with default-off FF_SRS; test both states. |
| A1 lesson flow regresses | Use a separate route and include navigation regression tests. |

## 8. Post-merge validation record — 19 December 2026
### 21 December 2026 — Latest main automated validation

- PR #36's documentation update was squash-merged into `main` as `36dcfc715af540827806572f11d710f47eb90d1d`.
- Flutter CI [#50718263099](https://github.com/Pratham-1171/Deutsch-Guide/actions/runs/50718263099) completed successfully: Linux formatting, analysis, all tests, SRS-enabled routing, Android debug APK build/upload, Web SQLite setup and SRS-enabled Web build; Windows SRS-enabled build.
- Platform validation [#50718263120](https://github.com/Pratham-1171/Deutsch-Guide/actions/runs/50718263120) completed successfully: Android/Web platform generation and validation, and the additional Windows desktop build.
- Supabase Preview passed. All configured post-merge automated checks are green on the current main commit.
- These results do not establish persistence across real process/browser restarts. Remaining manual evidence is still required: Android review then force-close/reopen; served-Web review then reload and verify IndexedDB schedule plus worker/WASM assets; Windows review then exit/relaunch and verify the stored schedule. Record OS/device/browser versions and observed schedule values before closing Phase 1.


- PR #31 was squash-merged into `main` as `a5df751b5317e41ababe3357748ed3637c1cb996`.
- Flutter CI #235 passed on PR head `ab60c2efcf30b2fe151dc871c37068b29f7a59b2`; Flutter CI #236 passed on the merge commit. Its Linux job passed dependency install, formatting, analysis, full tests, SRS-enabled routing, Android debug APK build/upload, Web SQLite setup and SRS-enabled Web build. Its Windows job passed the SRS-enabled Windows debug build.
- Platform validation #74 passed platform generation, Android callback checks, Android APK build/upload, Web SQLite setup/build/upload and Windows build/upload on the merge commit.
- These are automated build/test results only. They do not prove persistence after process/browser restart or successful worker/WASM registration in a deployed browser.
- Outstanding runtime evidence: Android review then force-close/reopen and inspect the same item's box, review count and due date; Web review then reload and inspect the same IndexedDB schedule while confirming worker registration and successful `sqlite3.wasm` response; Windows review then exit/relaunch and inspect the same schedule in `%LOCALAPPDATA%\\deutsch_guide`.
- Record platform/OS/browser versions and actual observed values only after these checks are performed. Do not mark a gate passed based on a build or a mocked/unit test.

## 7. Definition of done for Phase 1

Phase 1 is complete only when:
- A1 vocabulary records are enrolled idempotently and displayed using approved content.
- Learners can enter answers and receive deterministic feedback.
- Each quality choice persists through the existing SRS service and advances the session.
- Due count, progress, empty state and completion state are correct.
- The new route and dashboard entry remain hidden by default.
- The existing A1 curriculum and NLP regressions pass.
- Required CI/build checks pass on the final commit and the resolved `pubspec.lock` is committed.
- Owner-confirmed manual acceptance is recorded for Android and Windows review/restart persistence, served-Web review/reload persistence plus worker/WASM checks, and Android/Web Vocabulary browser checks (24 December 2026). CI alone would not satisfy this item; the owner confirmation is the runtime acceptance evidence for this project.
- The master roadmap and README accurately record the merged status, tests, manual platform evidence and known limitations.

**Validation note (16 December 2026):** Flutter CI #194–#197 failed formatting. CI #198 passed formatting but failed static analysis because `package:sqflite/sqflite.dart` was redundant; tests and builds were skipped. The redundant import was removed in commit `1db02a6c8e51b1172b21b8e261cbc33b2c20ea88`. Flutter CI #199 then passed dependency installation, Dart formatting, static analysis, all Flutter tests, Android debug APK build/upload and Web build. Chunk 1's CI gate is complete.

**Validation record (16 December 2026):** Flutter CI #202 failed the Dart formatting gate in `srs_review_screen.dart` and `srs_review_screen_test.dart`; dependency installation passed, while analysis, tests and builds were skipped. Formatter corrections are included in the current commit. No conclusion about code correctness can be drawn until the formatter check and subsequent required checks pass.

**Next action:** run only the required validation for the corrected files, beginning with Dart formatting. If formatting passes, continue with analysis, the focused SRS repository/screen tests, and required build validation. Do not add navigation until Chunk 2 validation passes; keep PR #31 in draft until all Phase 1 acceptance criteria pass.


**Validation record (16 December 2026):** Flutter CI #203 (`49782058311`) passed dependency installation but again failed Dart formatting; this time only `srs_review_screen.dart` was changed by the formatter. Analysis, tests and builds were skipped. The remaining formatter-required layout of the A1 prompt `Text` widget has now been corrected. This is formatting-only; no application behavior or educational content changed. Fresh CI is required before Chunk 3.

**Next action:** check the new branch-head Flutter CI result. If formatting passes, continue through analysis, tests and the configured Android/Web build steps. Keep Chunk 3 planned until the Chunk 2 validation gate passes.


**Patch update (16 December 2026):** applied the supplied `srs-ci-fix.patch`. The review screen now uses interpolation for due count, prompt and plural text, and a formatter-aligned feedback conditional. The widget test now imports Material components from `material_ui` and uses interpolation in its prompt assertions. These changes do not alter review behavior or educational content. Validation is pending on the updated branch head.


**16 December 2026 — SRS Chunk 2 widget-test timeout diagnosis and patch:** Flutter CI #205 (`49784678600`) passed dependency installation, Dart formatting and static analysis. The full test suite reported 53 passed and one failed: `shows A1 noun, checks answer and saves quality` timed out after 10 minutes; Android APK and Web builds were skipped. The supplied `srs-widget-test-fix.patch` is being applied to use `databaseFactoryFfiNoIsolate`, execute real asynchronous repository/SQLite work through `tester.runAsync`, and replace unbounded `pumpAndSettle` loading waits with a bounded `pumpUntil` helper. This targets test scheduling/isolate behavior only; it does not change production SRS logic or educational content. Fresh CI is required to verify the fix.

**Chunk 3 scope decision (16 December 2026):** implement the route and dashboard entry for Android only, behind the existing default-off `FF_SRS` flag. Web and Windows SQLite/database-factory compatibility is a separate task and remains a Phase 1 closure blocker. Android-only validation does not complete Phase 1.


**16 December 2026 — CI #206 formatting failure:** Flutter CI #206 (`49789090437`) passed dependency installation and failed Dart formatting only in `test/features/srs_review_screen_test.dart`. Analysis, Flutter tests, Android APK and Web build were skipped. Removed an extra blank line between top-level declarations. This does not verify the `databaseFactoryFfiNoIsolate`/`tester.runAsync` timeout fix. Re-run CI and require the full Chunk 2 checks to pass before Chunk 3.


**16 December 2026 — Chunk 2 validation passed:** Flutter CI #209 (`49789608583`) passed dependency installation, formatting, analysis, all Flutter tests, Android debug APK build/upload and Web build on head `e12d443e69fc8a7cd4ac171a10a30b63894f4808`. The SRS review widget test, including its async SQLite/asset loading path, passed. CI #208 was cancelled during Flutter setup and is superseded by #209.

**16 December 2026 — Chunk 3 implementation:** added the feature-gated Android-only `/review` route and dashboard entry in both dashboard variants, with tests for platform eligibility. The route and entry require `FF_SRS=true`, native Android platform detection, and are hidden on Web, Windows and other platforms. Existing vocabulary placeholder and A1/auth flows remain unchanged. Validation is pending; keep PR #31 draft. Web/Windows database-factory compatibility is separate and blocks Phase 1 closure.


**16 December 2026 — CI #210 formatting failure and correction:** Flutter CI #210 (`49790731221`) checked out PR #31 merge commit `9b3f9857c6b4cfebfc47bdf8fe61526b566b6212`. Dependency installation passed; Dart formatting failed only in `lib/core/routing/app_router.dart`, where the conditional dashboard tuple needed formatter reflow. Analysis, Flutter tests, Android APK and Web build were skipped. Applied the formatting-only correction; behavior and educational content are unchanged. Fresh CI is required before Chunk 3 can be marked validated. PR #31 remains draft. Web/Windows database-factory compatibility remains a separate Phase 1 closure blocker.


**Validation note (17 December 2026):** Flutter CI #49960824199 (`49960824199`) on commit `8387b3a29a40b468fb9ad532991bd0cc4b5b782a` completed successfully. Dependency installation, Dart formatting, static analysis, full Flutter tests, Android debug APK build/upload and Web build all passed. No configured steps were skipped. This supersedes the formatting-only failure in CI #210. This is Android-only route/dashboard validation; it does not resolve Web/Windows database compatibility or close Phase 1.


**17 December 2026 — Chunk 4 implementation:** added session-state tests for loading, load error and retry, empty queue, wrong-answer feedback, save failure, completion and refresh. Added a route/demo-dashboard gate test, and CI now repeats routing tests with `FF_SRS=true`. Fixed two completion defects: refreshing retained the previous session's reviewed count, and a one-card session displayed the plural “words”. Validation is pending. Android device verification and Web/Windows database compatibility remain open; keep PR #31 draft.


**17 December 2026 — Chunk 4 validation and signed-in dashboard test:** Flutter CI #212 (`49972059296`) passed on head `b55aec0c3d86f5af98d5561a88758b6dd13e6c26`: dependency installation, formatting, analysis, all Flutter tests, routing tests with `FF_SRS=true`, Android debug APK build/upload and Web build all passed, with no configured steps skipped. Added a dedicated signed-in learner-dashboard test for the SRS tile gate; this additional test still requires CI validation. This does not resolve Android device verification or Web/Windows database compatibility, and Phase 1 remains open. PR #31 remains draft and unmerged.


**17 December 2026 — Signed-in dashboard regression validation:** Flutter CI #214 (`49973152822`) passed on head `7a9a09db88eae591f049591809cf6c55ecba4f4e`, including formatting, analysis, all Flutter tests, the additional `FF_SRS=true` routing suite, Android debug APK build/upload and Web build. The signed-in learner-dashboard feature-gate test is validated.

**17 December 2026 — Web/Windows storage extension (implementation pending CI):** the review feature gate now allows Android, Web and Windows when `FF_SRS=true`. A conditional database-factory selector keeps the native sqflite factory on Android/iOS/macOS, initializes `sqflite_common_ffi` on Windows and stores its database under `LOCALAPPDATA/deutsch_guide`, and selects `databaseFactoryFfiWeb` on Web (IndexedDB/shared worker). Added `sqflite_common_ffi_web` and promoted `sqflite_common_ffi` to a runtime dependency. Added Web worker/WASM setup to CI and platform-scaffold workflows, plus a Windows debug build job with SRS enabled. The SDK minimum is now Dart 3.14.0 to match the selected Web package. Before local Web builds, run `dart run sqflite_common_ffi_web:setup --force`.

**Automated validation passed:** Flutter CI #226 (`50220945475`) passed formatting, analysis, all Flutter tests, SRS-enabled routing tests, Android debug APK build/upload, Web SQLite setup and SRS-enabled Web build, plus the Windows SRS-enabled debug build, on code commit `1bd144f488f25f8e3a7a2f988eb884717c9b94da`.

**Remaining Phase 1 runtime closure gates:** (1) Android: complete a real review, force-close/reopen and verify the same item's persisted schedule; (2) Web: complete a review, reload the served app, verify IndexedDB persistence and confirm worker/WASM assets load and register; (3) Windows: complete a review, exit/relaunch and verify the same schedule under `LOCALAPPDATA/deutsch_guide`. Record device/browser/OS and observed values. The lockfile and automated CI gates are already validated; Web SQLite remains experimental, and a successful build is not runtime proof. Do not add a full offline-app run. PR #31 is merged; Phase 1 must not be marked fully closed until these runtime gates are evidenced.

**17 December 2026 — Dependency lockfile capture:** Flutter CI now includes the resolver-generated `pubspec.lock` in its Android build artifact. Commit the exact resolved lockfile from the artifact, then rerun validation against the committed lockfile. Until then, dependency locking remains pending.

**18 December 2026 — Formatting CI correction:** CI #224 (`50039655856`) passed dependency installation, failed the Dart formatting gate because 35 files needed the Dart 3.14 formatter output, and did not run later Linux checks (analysis, tests, SRS-enabled routing, Android or Web build). The Windows SRS-enabled build passed. Applied the supplied formatting-only patch to all 35 affected Dart files. Rerun the CI workflow to validate; do not count skipped checks as passed. The project SDK minimum is 3.14.0. Lockfile commit and manual review/persistence checks on Android, Web and Windows remain required. Phase 1 stays open; PR #31 remains draft and unmerged.

**18 December 2026 — SRS constructor lint correction:** CI #50220168944 passed Dart formatting, then failed static analysis on four `prefer_initializing_formals` diagnostics in `SrsService` and `SrsReviewRepository`. Updated both classes to delegate from their existing public constructors to private constructors that use initializing formals. This clears the lint pattern without changing the public named-parameter API used by tests and providers. The supplied patch's direct `_database`, `_vocabularyRepository` and `_srsService` named parameters would be private to the defining Dart library and inaccessible to test files. CI rerun is pending; test, Android and Web results from the failed run are skipped, not passed. Windows build passed.


**18 December 2026 — Full CI matrix passed; Phase 1 remains open:** Flutter CI #226 (`50220945475`) completed successfully on code commit `1bd144f488f25f8e3a7a2f988eb884717c9b94da`. Both jobs passed. The main job passed dependency installation, formatting, static analysis, full Flutter tests, SRS-enabled routing tests, Android debug APK build/upload, Web SQLite setup and Web build. The Windows job passed its SRS-enabled debug build. This supersedes the analyzer failure recorded for CI #50220168944. The branch's `pubspec.lock` is still identical to `main` and lacks `sqflite_common_ffi_web`; real persistence checks on Android, Web and Windows and Web worker/WASM serving verification remain outstanding. Phase 1 is not complete; PR #31 remains draft/unmerged.


**18 December 2026 — Documentation follow-up CI #227 passed:** both workflow jobs passed on documentation commit `d8a1c173e1b37915646e94a0aeedec37d28b21be`. Linux passed dependency installation, formatting, analysis, full tests, SRS-enabled routing, Android debug APK build/upload and Web SQLite setup/build; Windows passed its SRS-enabled debug build. The Android artifact contains the resolver-generated `pubspec.lock` (27,495 bytes; SHA-256 `f1210733aaa8db5b8ab5fe8ede44574ad94f808d061998431048ceb851c01674`), resolving `sqflite_common_ffi_web 1.3.2`, `sqflite_common_ffi 2.4.8` and `sqlite3 3.9.3`. The artifact has been inspected but its lockfile is not yet committed; the tracked branch lockfile still matches `main`. Phase 1 remains open until the artifact lockfile is committed and Android/Web/Windows review-and-reload checks plus served-Web worker/WASM verification are recorded.


**18 December 2026 — CI #228 passed; resolver-generated lockfile committed:** both CI #228 jobs passed on commit `c02f0ea70bf0bfce814e34e00ef1925e19353e19`. The exact lockfile from its Android build artifact is now added to this branch (27,495 bytes; SHA-256 `f1210733aaa8db5b8ab5fe8ede44574ad94f808d061998431048ceb851c01674`). It resolves `sqflite_common_ffi_web 1.3.2`, `sqflite_common_ffi 2.4.8`, `sqflite_common 2.5.18+1` and `sqlite3 3.9.3`, with Dart SDK constraint `>=3.14.0 <4.0.0`. Run CI again on this lockfile commit. Manual Android/Web/Windows review-and-reload checks and served Web worker/WASM verification remain outstanding; Phase 1 is still open.


**18 December 2026 — Lockfile CI #229 passed:** the Linux job passed dependency installation, Dart formatting, static analysis, full Flutter tests, SRS-enabled routing, Android debug APK build/upload, Web SQLite setup and SRS-enabled Web build. The Windows job passed the SRS-enabled debug build. The `pubspec.lock` commit is validated. Manual Android/Web/Windows persistence and Web worker/WASM checks remain the Phase 1 closure blockers.


**23 December 2026 — SRS-enabled platform artifacts:** the earlier Android APK and Windows debug artifacts from the platform-scaffold workflow were built without `FF_SRS=true`, so they could not expose the review route. This change adds the flag to both artifact build commands; the Web build already included it. After the change reaches `main`, use the new successful platform-scaffold workflow run's Android/Web and Windows artifacts for the runtime checks. This corrects artifact configuration only; it does not count as persistence evidence.


**24 December 2026 — Phase 1 runtime sign-off:** the owner explicitly confirmed that all manual verification is complete and the app works as intended. The accepted scope covers Android SRS persistence after restart and Vocabulary browser checks; served-Web SRS persistence after reload and worker/WASM checks plus Vocabulary browser checks; and Windows SRS persistence after restart. This is recorded as owner-confirmed acceptance. Exact device/browser versions, due-count transitions and database row values were not supplied, so no such details are asserted. Post-merge Flutter CI #292 and platform validation #88 both passed on `59d54453044db17b5f31d9f53297e9b3c37ac28b`. Phase 1 is closed; Phase 2 Chunk 3 may proceed under its existing per-record review and provenance requirements.
