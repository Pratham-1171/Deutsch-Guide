# Deutsch Guide — Master Product & Engineering Roadmap

**Last updated:** 17 December 2026  
**Canonical branch:** `main`  
**Status baseline:** PR #27, #29 and #30 merged; PR #30 merge commit `ff6d6202583ee0e07398dee836c4f6e24375ac8f`.  
**Owner direction:** Online-first application. Do not spend roadmap effort on running or validating the app as a fully offline application.

This is the single source of truth for the order, scope, constraints, acceptance criteria and status of future Deutsch Guide work. **Follow this file before starting every task. Update this file in every implementation step/PR/commit, however small, and update the README in the same change.** If a task changes the roadmap, update this document first in the same change set. Do not silently skip, reorder or broaden a phase. If a dependency or new issue requires a change, record the reason and obtain owner direction where product scope changes.

---

## 1. Product target

Build a reliable, cross-platform German-learning application covering CEFR A1–C2 over time, with:
- Student accounts and learner profiles.
- Structured reading, listening, writing, speaking, vocabulary and grammar learning.
- Reviewed exercises, answer keys, progress tracking and spaced repetition.
- German dictionary and useful word/verb reference data.
- A precise, curriculum-aware German NLP engine.
- Supabase-backed identity and cross-device learner progress.
- Android, Web and Windows support.

### Product language and content rules
- Learner-facing interface and instructional explanations are in **English**; German is the language being learned.
- Do not introduce Gujarati, another translated UI, or a language-preference setting.
- Preserve existing A1 lessons, authored educational content, answer keys and working NLP behavior. Add new capability alongside existing content; migrate only with explicit tests and a documented reason.
- Do not claim a CEFR level is complete until its curriculum, exercises, answer keys and quality checks are actually present.
- The preserved reference archive is a source for review, not permission to bulk-import or overwrite content.

## 2. Architecture decisions

| Area | Decision |
|---|---|
| Product operating model | **Online-first.** Sign-in, account-backed learning and cross-device progress are core product flows. |
| Offline app operation | Not a roadmap deliverable. Do not add a separate phase for offline launch, offline-run acceptance tests, or offline-first product behavior. |
| Local storage | Retain local SQLite/cache where it is useful for app performance, queued writes/retry, and the current SRS implementation. This does not imply a promise that the full app works offline. |
| Backend | Supabase Auth + PostgreSQL with RLS; Supabase is the source of truth for account-backed progress. |
| NLP | Existing on-device Dart rules remain available; remote NLP is optional and must not be required for core app navigation or account/progress operations. |
| Content | Versioned, reviewed curriculum and vocabulary data; stable IDs and explicit source provenance. |
| Delivery | Small, independently reviewable PRs, feature flags for unfinished features, tests and documentation updates. |

**Important distinction:** Removing full offline app operation does not mean deleting SQLite, the local SRS schedule, or local caching. Keep those only where they support a defined online-first workflow. Do not describe the app as fully offline-capable.

## 3. Current verified baseline

### Merged work
- **PR #26:** feature-flagged A2 lesson skeleton only; not a complete A2 curriculum.
- **PR #27:** local vocabulary review schedule foundation, SQLite v1→v2 migration, due-vocabulary query; feature-flagged.
- **PR #29:** persistent-file test verifies the real v1→v2 migration preserves cached vocabulary and creates the schedule table/index.
- **PR #30:** exact-answer grader, five-box Leitner scheduler, atomic local schedule writes, SQLite v2→v3 migration and tests. Merge commit: `ff6d6202583ee0e07398dee836c4f6e24375ac8f`. PR CI #185 passed formatting, analysis, tests, Android debug APK and Web build.
- SRS remains disabled by default and is enabled with `--dart-define=FF_SRS=true`.

### Known gaps — do not describe as completed
- A learner-facing SRS review screen is implemented on PR #31; route/dashboard integration and full Phase 1 acceptance remain outstanding.
- No completed integration of the reviewed reference vocabulary library into the review experience.
- No complete, reliable cross-device learner progress synchronization.
- The A2 implementation is a skeleton, not a curriculum.
- The reference archive contains useful A1/A2/B1 source material but does not establish a complete B2–C2 curriculum.
- The sync manager is not proof of working remote synchronization.
- The full offline app run is intentionally out of scope.

### Validation note

- Platform validation #68 ([run](https://github.com/Pratham-1171/Deutsch-Guide/actions/runs/49525177185)) passed Android debug APK, Web build, Windows desktop build, artifact uploads, platform generation, Android Supabase callback verification, dependency installation and code checks.
- Platform validation #69 ([run](https://github.com/Pratham-1171/Deutsch-Guide/actions/runs/49525203525)) passed the same platform checks.
- Flutter CI #188 was cancelled during setup; no Flutter checks ran in that workflow.
- Newer Flutter CI #191 ([run](https://github.com/Pratham-1171/Deutsch-Guide/actions/runs/49703623973)) passed Dart formatting, static analysis, all 47 tests, Android debug APK build and Web build.
- Newer platform validation #71 ([run](https://github.com/Pratham-1171/Deutsch-Guide/actions/runs/49703623981)) passed Android debug APK, Web and Windows builds, artifact uploads, platform generation and Supabase callback verification.
- Earlier platform validation #70 failed at Android Gradle dependency resolution because Maven Central returned HTTP 429 (Too Many Requests) while downloading Kotlin artifacts. The failure was external dependency throttling, not a source compile/test failure; the subsequent #71 run passed.
- **Current assessment:** latest main-branch Flutter CI #191 and platform validation #71 are both green. Phase 0 main-branch health gate is satisfied for these checks.

---

## 4. Master delivery sequence

Work in this order. Do not start a later phase while its stated prerequisite is unresolved unless the owner explicitly approves the exception.

### Phase 0 — Main-branch health and roadmap governance
**Status:** In progress / first gate.

Tasks:
1. Recheck post-merge workflows for the current `main` commit.
2. Resolve any actual CI or platform-validation failure; distinguish cancellation from a code failure.
3. Keep the README, this roadmap and technical audit consistent with the current repository.
4. Confirm current default branch, feature flags and merged PR state before opening new work.

Acceptance:
- Latest relevant main-branch workflows have clear conclusions.
- No pending check is described as passed.
- README links to this roadmap and reflects actual state.

### Phase 1 — Learner-facing vocabulary review
**Status:** In progress — Chunks 0–4 validated by Flutter CI #214 (`49973152822`) on head `7a9a09db88eae591f049591809cf6c55ecba4f4e`; the new Web/Windows database-factory extension is implemented in draft PR #31 and awaits CI. Android, Web and Windows persistence checks remain required before Phase 1 closure. Web SQLite support is experimental.

Detailed execution plan: [Phase 1 SRS review implementation plan](PHASE_1_SRS_REVIEW_PLAN.md). The implementation is being delivered in small, independently reviewable chunks. Keep the SRS feature flag disabled by default throughout this phase.

**Verified integration finding:** the A1 vocabulary asset already has stable IDs, articles, plural forms, English meanings, and approved German/English examples. The existing SRS query reads due rows joined to vocab_cache, but the current vocabulary repository did not enroll those A1 records into the cache or review schedule. Chunk 1 adds that bridge in the feature branch. Flutter CI #194 failed formatting in the repository and test files; #195–#197 flagged the test file. CI #198 passed formatting and dependency installation, then failed static analysis because `package:sqflite/sqflite.dart` duplicated exports already provided by `sqflite_common_ffi.dart`. The redundant import is removed. Flutter CI #199 then passed formatting, analysis, all Flutter tests, Android debug APK build/upload and Web build on the corrected branch head. This validates Chunk 1 only; the review UI is still not implemented. See PHASE_1_SRS_REVIEW_PLAN.md for implementation details.

Build the first usable SRS experience on top of PR #30:
1. **Chunk 0 — Plan and audit (complete):** inspect the roadmap, SRS service, SQLite schema, feature flags, routing, theme, Riverpod usage, A1 vocabulary repository/asset, and current tests. Record the integration gap and implementation design in docs/PHASE_1_SRS_REVIEW_PLAN.md.
2. **Chunk 1 — Vocabulary-to-SRS connection (implemented and validated by CI #199):** load the existing reviewed A1 catalog; cache each record under its stable vocabulary ID; enroll previously unseen records in the local due queue exactly once; deserialize only the approved article, lemma, plural, English meaning and example fields. Repeated screen visits must not reset reviewed schedules.
3. **Chunk 2 — Review session UI (implemented and validated by Flutter CI #209):** show the German noun with its nominative article, capture an English answer, use the existing exact-match grader, reveal feedback/meaning/example, then offer Again / Hard / Good / Easy. Persist only through SrsService.recordReview.
4. **Chunk 3 — Navigation and feature gate (Android implementation validated by Flutter CI #49960824199; Web/Windows extension pending CI):** add a dedicated `/review` route and dashboard entry only when FF_SRS is enabled and a configured storage backend is available: Android, Web or Windows. Keep iOS, Linux, macOS and Fuchsia excluded until their storage backends are explicitly configured and validated. The route must not replace or alter the existing vocabulary placeholder or A1 lesson flow while the flag is off.
5. **Chunk 4 — Session completion and regression validation (validated by Flutter CI #214):** show due count, current/total progress, empty queue and completed session; verify schedule persistence, next-item progression, and existing A1/dashboard navigation. Tests cover loading/error/retry/empty/wrong-answer/save-failure/completion/refresh and route plus signed-in dashboard feature gates. CI runs navigation tests with `FF_SRS=true`.
6. **Content contract:** use only the already-bundled, reviewed A1 noun records with stable IDs. meaningEn is the only accepted answer in this phase; do not generate synonyms, translate content, or infer answers. The authored bilingual example is displayed only after the answer is revealed.
7. **Scope boundary:** no archive imports, new vocabulary, semantic grading, Leitner algorithm changes, cloud sync, teacher assignment, progress analytics or full offline-app execution. Keep FF_SRS disabled by default for all builds.

Tests:
- Chunk 1 repository tests prove first-time enrollment of approved A1 items, stable IDs/payload fields, no duplicate rows on repeated initialization, and schedule preservation after review.
- Review screen states: disabled, loading, due items, empty queue, answer feedback and completed session.
- Correct/incorrect answer boundaries; only the authored meaningEn value is accepted (case/whitespace normalization follows the existing grader).
- Again / Hard / Good / Easy persistence and due-list refresh after an answer.
- Navigation and regression tests prove the default feature flag keeps the review route/link hidden and existing A1 paths unchanged.
- Formatting, static analysis, full Flutter tests, Android debug APK and Web build pass; Windows build passes in the platform workflow where supported.

Not included: cloud SRS sync, semantic grading, teacher assignment, or changing the Leitner algorithm.

### Phase 2 — Vocabulary source audit and integration
**Status:** Planned; reference archive is available.

Tasks:
1. Compare archive vocabulary records against current app assets and existing A1 curriculum.
2. Record duplicates, conflicts, missing articles/plurals, CEFR labels, translations, examples and provenance.
3. Approve a canonical, versioned vocabulary schema and stable IDs.
4. Integrate reviewed records in small slices, preserving existing A1 content and answer keys.
5. Link each approved word to CEFR level, topic/lesson and relevant grammar/verb metadata where evidence exists.
6. Generate or update the NLP lexicon from the canonical data rather than maintaining competing dictionaries.

Acceptance:
- Automated unique-ID/schema/required-field validation.
- Duplicate and conflict report included with each data import.
- Human review for noun articles, plurals, verb forms, translations and examples.
- Data tests prove existing A1 content is unchanged unless an explicitly reviewed migration says otherwise.

### Phase 3 — Learner progress model and persistence
**Status:** Planned.

Design the account-backed progress model before implementing UI-wide analytics.

Tasks:
1. Inventory current profile, lesson, exercise and SRS identifiers and database tables.
2. Define progress entities and event semantics: lesson started/completed, exercise attempt, score/feedback, vocabulary mastery and review event.
3. Use stable curriculum IDs and explicit schema/content versions.
4. Persist account-backed progress through authenticated Supabase operations.
5. Retain only the local cache/queue needed for responsiveness and retry; Supabase remains canonical.
6. Add clear loading, retry, signed-out and error states.

Acceptance:
- Authenticated learner can resume progress on a second device.
- Duplicate submissions are idempotent.
- Progress records are scoped to the authenticated user.
- Database migrations and RLS tests cover every new table and operation.
- No offline-app launch or offline-completion test is required.

### Phase 4 — Reliable cross-device synchronization
**Status:** Planned; not implemented by the connectivity skeleton.

Tasks:
1. Define sync API contracts and versioned payloads.
2. Implement retryable, idempotent upload/download with bounded retries and observable failure states.
3. Define conflict behavior explicitly for each entity; do not assume one merge strategy fits lesson progress, attempts and review schedules.
4. Merge pre-authentication local records into the signed-in account safely, with duplicate prevention and clear account-switch behavior.
5. Handle sign-out, account changes, token expiry, partial failures and schema-version mismatch.
6. Add operational diagnostics without logging passwords, tokens or learner writing.

Acceptance:
- Same learner sees consistent progress across two authenticated devices.
- Repeated sync does not duplicate attempts or review events.
- Conflict and account-merge tests cover competing updates.
- RLS tests prove cross-user isolation.
- Retry failures are visible and recover without data loss.

### Phase 5 — Authentication, security and platform readiness
**Status:** Ongoing audit; close gaps alongside Phases 3–4.

Tasks:
1. Verify registration, email confirmation, sign-in, password reset, sign-out and session restoration on supported platforms.
2. Review Supabase RLS, grants, policies, triggers and migration order.
3. Add SQL security tests to CI for every learner-data table.
4. Verify development/production configuration and ensure no service-role key or provider secret is shipped to the client.
5. Validate Android, Web and Windows builds and authentication callback configuration.
6. Add structured error handling and safe diagnostics.

Acceptance:
- Auth journeys verified on supported platforms.
- Cross-account access tests fail as expected.
- Production config rejects missing required public configuration.
- CI checks formatting, analysis, tests and relevant platform builds.

### Phase 6 — A1 curriculum completion and quality
**Status:** Existing A1 protected; audit before adding content.

Tasks:
1. Audit current ten-unit A1 lessons and grammar coverage.
2. Use the A1 grammar gap audit and reviewed reference materials to identify specific gaps.
3. Add only missing, approved grammar and exercise material without rewriting existing lesson content.
4. Support new exercise types only when needed and tested.
5. Keep answer keys authoritative; map NLP feedback only to reviewed rule IDs.

Acceptance:
- Regression snapshots/counts preserve existing A1 lesson content and answers.
- Every new exercise has a stable ID, CEFR objective, canonical answer, accepted variants and English feedback.
- Content lint checks IDs, references and required fields.

### Phase 7 — Complete A2 curriculum
**Status:** Planned; current A2 code is only a skeleton.

Tasks:
1. Define the A2 curriculum map and lesson outcomes.
2. Build A2 units and lessons using the established curriculum contract.
3. Cover appropriate A2 grammar, vocabulary, reading, listening and writing.
4. Add answer keys, accepted variants, English explanations and CEFR metadata.
5. Integrate A2 into progress tracking and SRS only after data validation.

Acceptance:
- Full A2 scope is reviewed and mapped before the level is labelled complete.
- Lesson, exercise, answer-key and navigation tests pass.
- A1 remains unchanged.

### Phase 8 — B1 curriculum
**Status:** Planned.

Tasks:
1. Audit B1 reference materials and identify source gaps.
2. Define a coherent B1 progression and learning outcomes.
3. Author and validate content in small unit-level PRs.
4. Add reading/listening/writing/speaking tasks, grammar practice and vocabulary links.
5. Track content version and provenance.

Acceptance:
- B1 content has a reviewed scope, not merely imported data.
- Exercises have tested answers and feedback.
- UI accurately reports which units are available.

### Phase 9 — Dictionary and verb reference
**Status:** Planned.

Tasks:
1. Define word lookup and detail contracts based on the canonical vocabulary data.
2. Add search for German headwords, umlauts and useful inflected forms.
3. Show articles, plurals, English meaning, CEFR/topic and approved examples.
4. Add reviewed verb conjugation, separable-prefix and Perfekt metadata.
5. Integrate dictionary lookup with lesson text and vocabulary review.

Acceptance:
- Search and detail tests cover umlauts, case, inflections and missing data.
- Every displayed record has provenance and passes schema checks.
- No copyrighted dictionary illustrations/text are copied.

### Phase 10 — Listening, speech and pronunciation
**Status:** Planned.

Tasks:
1. Verify device German de-DE TTS availability and provide a clear fallback.
2. Add controlled playback for words, phrases and approved lesson content.
3. Add listening-choice and dictation exercises with authored transcripts and answers.
4. Add pronunciation/speaking feedback only after evaluating accuracy, privacy and platform support.
5. Use only licensed or original audio.

Acceptance:
- Audio controls have accessible labels and platform tests.
- Listening exercises are transcript/answer-key validated.
- Network availability is not a prerequisite for local TTS, but full offline app operation is not a product requirement.

### Phase 11 — German NLP quality and expansion
**Status:** Existing Dart NLP must be preserved.

Tasks:
1. Inventory current NLP rules and their lesson mappings.
2. Establish a versioned golden corpus with correct and incorrect examples.
3. Add one narrowly scoped rule family per PR (e.g. negation, accusative, verb-second, separable verbs, dative prepositions, Perfekt).
4. Measure precision/recall and maintain a strict false-positive budget.
5. Keep NLP suggestions supplemental; never silently override authored answer keys.
6. Evaluate optional online NLP adapters only with licensing, privacy, security, cost and quality gates.

Acceptance:
- Each new rule has metadata, positive/negative tests and documented limitations.
- No regression to existing A1 NLP behavior.
- Learner text is not logged or uploaded without an explicit, reviewed product decision.

### Phase 12 — B2–C2 scope discovery
**Status:** Future; no complete curriculum currently established.

Tasks:
1. Identify licensed, high-quality source material and expert review capacity.
2. Define CEFR-aligned outcomes for each level.
3. Estimate content authoring, exercise, audio and assessment requirements.
4. Approve a separate roadmap slice before implementation.

Acceptance:
- Do not label B2, C1 or C2 as available until the corresponding curriculum and assessments are complete and reviewed.

### Phase 13 — Release quality and operational maturity
**Status:** Continuous.

Tasks:
1. Maintain Android, Web and Windows CI/build pipelines.
2. Add release notes, versioning and artifact provenance.
3. Configure signing and secrets only in GitHub Actions secrets.
4. Add dependency/security scanning and pin third-party Actions where practical.
5. Track crashes, API failures and sync health with PII minimisation.
6. Document backup/restore, migration rollback and incident procedures.

Acceptance:
- Release artifacts are reproducible and tied to a commit.
- No client secrets are present.
- Release and rollback steps are documented and exercised.

---

## 5. Work order at a glance

| Order | Work item | Depends on |
|---:|---|---|
| 0 | Recheck main CI and platform validation | Current main commit |
| 1 | Learner-facing SRS review UI | PR #30 engine |
| 2 | Vocabulary audit and approved integration | Reference archive + current app schema |
| 3 | Learner progress model and persistence | Auth/profile/database audit |
| 4 | Cross-device progress synchronization | Phase 3 data contracts |
| 5 | Security/auth/platform readiness closure | Phases 3–4, existing CI |
| 6 | A1 gap completion | Content audit + regression safety |
| 7 | Complete A2 | Curriculum contract + progress |
| 8 | B1 curriculum | Reviewed source and authoring pipeline |
| 9 | Dictionary and verb reference | Canonical vocabulary |
| 10 | Listening/speech | Approved content/audio |
| 11 | NLP expansion | Golden corpus + A1 regression suite |
| 12 | B2–C2 discovery | Source and expert review |
| 13 | Release/operations hardening | Continuous across all phases |

The next implementation task after the main-branch health check is **Phase 1: learner-facing SRS review UI**. Do not begin Phase 2 data import or progress-sync implementation in the same PR as the review UI.

## 6. Mandatory workflow for every task

This section is binding for all future repository work.

1. **Read this roadmap first.** Identify the active phase, dependencies, exclusions and acceptance criteria.
2. **Inspect current main and relevant code.** Never assume the previous implementation or schema is unchanged.
3. **Define a narrow change.** State files/areas affected, tests required and what is explicitly out of scope.
4. **Update the roadmap during each step.** At minimum, update the task status, decisions, blockers and next action whenever work advances or a finding changes the plan. Never leave a stale roadmap while implementation proceeds.
5. **Implement in a focused branch/PR.** Do not combine unrelated phases.
6. **Update both `docs/ADVANCEMENT_ROADMAP.md` and `README.md` in the same PR/commit** for every change, including small fixes, tests, CI or documentation-only changes. Update a phase/architecture document too when its scope changes.
7. **Validate and report exact results.** Separate formatting, analysis, tests, Android/Web/Windows builds and post-merge checks. Do not claim skipped, cancelled or pending checks passed.
8. **Merge only with owner authorization.** If the owner says “merge if successful”, merge only after all required checks pass; otherwise leave the PR open.
9. **After merge, update the roadmap and README on main** with merge commit, validation result, delivered scope, limitations and next task.
10. **Re-read this roadmap before starting the next task.**

### Required per-step status record

For each implementation step, update the relevant phase with:
- Status: Planned / In progress / Blocked / In review / Merged.
- Date and PR/commit reference when available.
- Files/features changed.
- Tests and builds actually run, with pass/fail/cancelled/pending status.
- Known limitations and deferred scope.
- Exact next action.

## 7. Global definition of done

A task is complete only when:
- It follows this roadmap and does not violate product constraints.
- Scope and acceptance criteria are met.
- Relevant tests and applicable builds pass.
- Existing A1 lessons, answer keys and NLP are regression-safe.
- Database changes include migration and RLS/security tests where applicable.
- README and this roadmap are updated in the same change.
- Feature flags/default behavior are documented.
- The final report states what changed, what was validated, what remains, and the next roadmap item.

**Never treat a plan, skeleton, placeholder, connectivity check, local database table or passing unit test as proof that an end-to-end feature is complete.**


**16 December 2026 validation update:** Flutter CI #198 passed dependency installation and Dart formatting, then failed static analysis for one `unnecessary_import` in `test/features/srs_review_repository_test.dart`. The test's `sqflite` import is redundant because `sqflite_common_ffi` exposes the required members. The redundant import is removed in the current branch correction; do not advance until fresh CI validates analysis, tests and builds.


**16 December 2026 — SRS Chunk 1 validation passed:** Flutter CI #199 completed successfully on `1db02a6c8e51b1172b21b8e261cbc33b2c20ea88`. Dependency installation, Dart formatting, static analysis, Flutter tests, Android debug APK build/upload and Web build all passed. This closes Chunk 1's CI gate only; Phase 1 remains in progress and Chunk 2 (review session UI) is next. PR #31 remains a draft and has not been merged.


**16 December 2026 — PR #31 merge attempt:** GitHub reported the PR branch mergeable, but the merge API rejected the attempt with HTTP 405 because PR #31 is still a draft. Per owner direction, leave it open and continue the next implementation chunk rather than changing its draft status. Chunk 2 review UI has been implemented in the same draft PR; route/dashboard navigation remains deferred to Chunk 3.

**16 December 2026 — SRS Chunk 2 formatting check:** Flutter CI #202 (`d788d93e66fd54fc1ce923a52361ca5bbf3829cf`) failed at `dart format --output=none --set-exit-if-changed lib test`. The formatter identified only `srs_review_screen.dart` and `srs_review_screen_test.dart`. Dependency installation passed; analysis, Flutter tests, Android APK and Web builds were skipped because formatting failed. The current commit applies formatting-only corrections and records this validation outcome. No functional change is intended.


**16 December 2026 — SRS Chunk 2 second formatting failure and correction:** Flutter CI #203 (`49782058311`) ran against head `a6921a7a15585367452ed3e8ac58bb47add77933`. Dependency installation passed; Dart formatting failed because `lib/features/vocabulary/presentation/srs_review_screen.dart` still had one `Text` widget requiring formatter reflow. Static analysis, Flutter tests, Android debug APK and Web build were skipped. Applied that exact formatting-only correction and updated README/Phase 1 tracking in the same commit. Do not advance until a fresh CI run validates the corrected head.


**16 December 2026 — SRS Chunk 2 owner-supplied patch applied:** applied the supplied `srs-ci-fix.patch` to the screen and widget test: interpolation replaces string concatenation, the feedback conditional is formatter-aligned, and the test imports Material components from `material_ui`. Updated README status to reflect the implemented-but-unvalidated review screen. No educational content, grading semantics, SRS scheduling, route behavior or default feature flag changed. Fresh CI is required before Chunk 3.


**16 December 2026 — SRS Chunk 2 widget-test timeout diagnosis and patch:** Flutter CI #205 (`49784678600`) passed dependency installation, Dart formatting and static analysis. The full test suite reported 53 passed and one failed: `shows A1 noun, checks answer and saves quality` timed out after 10 minutes; Android APK and Web builds were skipped. The supplied `srs-widget-test-fix.patch` is being applied to use `databaseFactoryFfiNoIsolate`, execute real asynchronous repository/SQLite work through `tester.runAsync`, and replace unbounded `pumpAndSettle` loading waits with a bounded `pumpUntil` helper. This targets test scheduling/isolate behavior only; it does not change production SRS logic or educational content. Fresh CI is required to verify the fix.

**Chunk 3 platform scope decision (16 December 2026):** keep navigation/dashboard integration Android-only and narrow: add the separately gated review route and dashboard entry without changing existing A1 or vocabulary navigation. Treat Web and Windows SQLite/database-factory compatibility as a separate follow-up task, not part of Chunk 3. Phase 1 must not be marked complete until that separate database-support task is resolved and the required platform validations pass. Do not claim Web/Windows SRS support based on Android-only checks.


**16 December 2026 — SRS Chunk 2 CI #206 failure and formatting correction:** Flutter CI #206 (`49789090437`) on PR #31 head `7657a737cd1437bac6c35926ae723075f6e4fef0` passed dependency installation and failed only at Dart formatting. The formatter identified `test/features/srs_review_screen_test.dart`; analysis, Flutter tests, Android APK and Web build were skipped. Removed the extra blank line between the widget helper and `pumpUntil` declaration. This is a formatting-only change; it does not validate the asynchronous widget-test fix or production SRS behavior. Fresh CI must pass formatting, analysis, tests and configured builds before Chunk 3 begins. PR #31 remains draft and unmerged.


**16 December 2026 — SRS Chunk 2 validation passed:** Flutter CI #209 (`49789608583`) passed dependency installation, Dart formatting, static analysis, all Flutter tests, Android debug APK build/upload and Web build on head `e12d443e69fc8a7cd4ac171a10a30b63894f4808`. This validates the review screen and the asynchronous widget-test fix. CI #208 was cancelled during Flutter setup; #209 supersedes it. Chunk 2 is complete.

**16 December 2026 — SRS Chunk 3 implementation:** added the dedicated `/review` route and a dashboard entry in both demo and Supabase learner dashboard experiences. A shared platform gate exposes them only when `FF_SRS=true`, the build is not Web, and the runtime platform is Android. Added pure platform-policy tests covering flag-off, Android-on, Web and other native platforms. Existing `/vocabulary`, A1 lesson routes and auth/onboarding redirects are unchanged. CI is pending. Web/Windows SQLite/database-factory compatibility remains a separate blocker before Phase 1 closure; do not claim cross-platform SRS support.


**16 December 2026 — SRS Chunk 3 CI #210 formatting failure and correction:** Flutter CI #210 (`49790731221`) checked out PR #31 merge commit `9b3f9857c6b4cfebfc47bdf8fe61526b566b6212`. Dependency installation passed; Dart formatting failed only because `lib/core/routing/app_router.dart` needed the conditional dashboard tuple kept on one formatted line. Static analysis, Flutter tests, Android APK and Web build were skipped. Applied the formatter-only correction; no routing behavior or learning content was changed. Re-run CI #210-equivalent validation on the updated PR head before declaring Chunk 3 validated. PR #31 remains draft and unmerged. Web/Windows database-factory compatibility remains a separate Phase 1 closure blocker.

**17 December 2026 — Chunk 4 implementation:** added session-state regression tests for loading, load error/retry, empty queue, wrong-answer feedback, save failure, completion and refresh. Added a route/dashboard feature-gate test and a CI step that reruns navigation tests with `FF_SRS=true`. Fixed the review screen so refresh resets the reviewed count, reveal state and answer field, and completion text uses singular “word” for one reviewed card. Validation is pending. Android device verification and Web/Windows database support remain open; PR #31 stays draft and Phase 1 remains open.


**17 December 2026 — Chunk 4 validation and signed-in dashboard coverage:** Flutter CI #212 (`49972059296`) passed on PR #31 head `b55aec0c3d86f5af98d5561a88758b6dd13e6c26`. Dependency installation, Dart formatting, static analysis, the full Flutter test suite, the additional routing suite with `FF_SRS=true`, Android debug APK build/upload and Web build all passed; no configured steps were skipped. Added `test/core/routing/srs_review_dashboard_test.dart` to exercise the signed-in Supabase learner dashboard and verify the Vocabulary review tile follows the feature gate while the existing Vocabulary tile remains. The new test's validation is pending. Android device verification and Web/Windows SQLite/database-factory compatibility remain open; Phase 1 stays open and PR #31 remains draft/unmerged.


**17 December 2026 — SRS dashboard regression validation:** Flutter CI #214 (`49973152822`) passed on PR #31 head `7a9a09db88eae591f049591809cf6c55ecba4f4e`: dependency installation, Dart formatting, static analysis, full Flutter tests, routing tests with `FF_SRS=true`, Android debug APK build/upload and Web build all passed. This validates the signed-in dashboard feature-gate test as well as prior Chunk 4 coverage.

**17 December 2026 — Web and Windows SRS storage extension (implementation pending CI):** added a conditional database-factory selector. Android retains the sqflite plugin factory; Windows initializes `sqflite_common_ffi` and stores the database under the user's `LOCALAPPDATA/deutsch_guide`; Web selects `databaseFactoryFfiWeb` and uses IndexedDB. Added the Web worker/WASM setup command to CI and platform-scaffold workflows, added a Windows debug build job, and expanded the feature gate to Android, Web and Windows. The Web package requires Dart 3.14+, so the declared Dart SDK minimum is raised to 3.12.0. Run `dart run sqflite_common_ffi_web:setup --force` before local Web builds. This is local database persistence, not a promise of full offline app execution or cloud sync. CI, lockfile regeneration and real Android/Web/Windows persistence checks are pending. Phase 1 remains open; PR #31 remains draft/unmerged.


**17 December 2026 — Dependency lockfile capture:** the Flutter CI Android build artifact now includes the resolved `pubspec.lock`. This is a temporary handoff to regenerate the checked-in lockfile from the exact CI resolver output; do not consider dependency setup complete until that lockfile is committed and validated.

**18 December 2026 — PR #31 formatting correction prepared:** CI #224 (`50039655856`) failed at `dart format --output=none --set-exit-if-changed lib test`, which reported 35 files for reformatting. The Windows SRS-enabled debug build passed; static analysis, Flutter tests, SRS-enabled routing, Android APK and Web setup/build were skipped after the Linux formatting failure. Applied the supplied Dart 3.14 formatting-only patch to those 35 files; no behavior change is intended. Rerun CI before treating formatting as validated. The declared Dart SDK minimum is 3.14.0. `pubspec.lock` regeneration/commit and real Android/Web/Windows persistence checks are still pending; Phase 1 remains open and PR #31 remains draft/unmerged.

**18 December 2026 — SRS analyzer lint correction prepared:** CI #50220168944 passed dependency installation and Dart formatting (`66 files, 0 changed`), then failed `flutter analyze` on four `prefer_initializing_formals` diagnostics: one in `SrsService` and three in `SrsReviewRepository`. The correction uses private initializing-formal constructors behind public redirecting constructors. This keeps existing public named arguments (`database`, `vocabularyRepository`, `srsService`) intact; the supplied patch's direct private named parameters would have broken test callers in separate Dart libraries. Windows SRS-enabled build passed. Tests, SRS routing, Android and Web builds were skipped. Rerun CI to validate the correction. Lockfile and manual persistence checks remain pending; Phase 1 remains open, PR #31 stays draft/unmerged.
