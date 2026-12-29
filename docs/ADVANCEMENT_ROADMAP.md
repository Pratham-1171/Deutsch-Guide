# Deutsch Guide — Master Product & Engineering Roadmap

**Last updated:** 29 December 2026  
**Canonical branch:** `main`  
**Status baseline:** PRs #38–#43 are merged. PR #41 (Phase 1 runtime acceptance sign-off) merged as `5e4827810990361e5006786eb521201375acf483`; Flutter CI #294 passed. Post-merge Flutter CI #295 and platform validation #89 passed on that commit. PR #42 (Home & Household candidate audit) merged as `2bed327c2fc5cf3f58a117b4eec092f3e118b451`; Flutter CI #296 passed. Post-merge Flutter CI #297 and platform validation #90 both passed on the PR #42 merge commit. PR #43's initial Flutter CI #298 and final-head CI #299 passed both Linux and Windows jobs; PR #43 merged as `f0141fabe40958ce0eb7ef75dd5f9151444aeef0`. The owner confirms all manual verification passed and the app works as intended: SRS persistence/restart on Android, served Web and Windows, and Vocabulary browser checks on Android/Web. Device/browser version details and raw measurements were not supplied, so acceptance is recorded as owner-confirmed. Phase 1 runtime acceptance and Phase 2A manual checks are closed. The seven schema decisions are approved. Four selected JavaScript modules have documented byte identity and field mappings; RAR inner files and self-authored PDFs remain unverified, so the broader source audit remains partial.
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
- **PR #27:** local vocabulary review schedule foundation, SQLite v1→v2 migration and due-vocabulary query; feature-flagged.
- **PR #29:** persistent-file test verifies the real v1→v2 migration preserves cached vocabulary and creates the schedule table/index.
- **PR #30:** exact-answer grader, five-box Leitner scheduler, atomic local schedule writes, SQLite v2→v3 migration and tests. Merge commit: `ff6d6202583ee0e07398dee836c4f6e24375ac8f`. PR CI #185 passed formatting, analysis, tests, Android debug APK and Web build.
- SRS remains disabled by default and is enabled with `--dart-define=FF_SRS=true`.

### Current known gaps
- **PR #31 is merged** into `main` as `a5df751b5317e41ababe3357748ed3637c1cb996`. It delivers the A1 SRS catalog bridge, review screen, feature-gated `/review` route/dashboard entry, Android/Web/Windows database factories and the resolved Web SQLite dependency lockfile.
- Flutter CI #235 passed on PR head `ab60c2efcf30b2fe151dc871c37068b29f7a59b2`; post-merge Flutter CI #236 also passed on `main` merge commit `a5df751b5317e41ababe3357748ed3637c1cb996`. Formatting, analysis, full tests, SRS-enabled routing, Android debug APK, Web SQLite setup/build and Windows SRS-enabled debug build all passed.
- Post-merge platform scaffold/validation #74 passed Android, Web and Windows builds, platform generation, Supabase callback verification and artifact uploads on the same merge commit.
- The resolver-generated `pubspec.lock` (27,495 bytes; SHA-256 `f1210733aaa8db5b8ab5fe8ede44574ad94f808d061998431048ceb851c01674`) resolves `sqflite_common_ffi_web 1.3.2`, `sqflite_common_ffi 2.4.8` and `sqlite3 3.9.3`.
- The authentication runtime configuration correction is included in PR #31: auth/router/profile consumers use runtime `EnvConfig`, reject template placeholders, prefer valid build-time defines, share an injectable Supabase client, and the CI debug APK is configured from existing `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY` secrets without logging their values. The hermetic regression tests passed in CI #235 and #236.
- **Phase 1 implementation is merged, but runtime acceptance is not yet fully evidenced.** No hands-on review/restart persistence evidence is recorded for Android or Windows; no served-browser IndexedDB persistence or worker/WASM registration evidence is recorded for Web. Web SQLite support is experimental. These checks require running the app on a real Android device, a served browser deployment and Windows desktop; CI build success is not a substitute.
- No complete, reliable cross-device learner progress synchronization. The connectivity-gated sync manager is not proof of remote sync.
- The A2 implementation is a skeleton, not a curriculum. The reference archive contains A1/A2/B1 material but does not establish a complete B2–C2 curriculum.
- **Owner-authorized reference-dictionary exception (merged 21 December 2026):** PR #35 adds the 2,946-entry/80-topic read-only `/dictionary` using `course/vocabulary-data.js`, whose module bytes match the concatenated bundle and both uploaded ZIP snapshots. It preserves source A1/A2/B1 labels, article only when supplied, topic and English gloss; no POS, plural or example is inferred. The feature is merged to `main` as `cc0316d802172d5f6940644957ae6af1a5509875`; CI #50716525398 passed Linux and Windows. The RAR inner module and external archive checksum manifest remain unverified and are excluded from this source scope. The exception does not close Phase 1 or authorize curated A1 import, NLP/curriculum changes or SRS enrollment.
- Full offline-app execution remains intentionally out of scope.

### Main-branch validation baseline
- Flutter CI #191 passed formatting, analysis, all 47 tests, Android debug APK build and Web build.
- Platform validation #71 passed Android, Web and Windows builds, artifact uploads, platform generation and Supabase callback verification.
- Platform validation #70 had a transient Maven Central HTTP 429 during Android dependency resolution; subsequent #71 passed.
- Phase 0 main-branch health acceptance is satisfied. PR #31 is now merged; its post-merge checks are Flutter CI #236 and platform validation #74.

---

## 4. Master delivery sequence

Work in this order. Do not start a later phase while its stated prerequisite is unresolved unless the owner explicitly approves the exception.

### Phase 0 — Main-branch health and roadmap governance
**Status:** Satisfied — the main-branch Flutter CI #191 and platform validation #71 passed the original health checks; after PR #31 merged, Flutter CI #236 and platform validation #74 also passed on the merge commit. Phase 1 runtime persistence evidence is tracked separately below.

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
- **24 December 2026 — PR #39 merged:** the Android and Windows debug artifact build commands now include `FF_SRS=true` (Web already did). Flutter CI #288 passed formatting, analysis, tests, SRS-enabled navigation, Android APK build, SRS-enabled Web build and Windows SRS build on the final PR head before merge. These automated checks do not close the manual restart/persistence gates; record observed results in `RUNTIME_VERIFICATION_CHECKLIST.md`.
- **23 December 2026 latest main validation:** PR #38 (Phase 2A Vocabulary browser and word detail) is squash-merged as `842f2599895c0b99f3519dc45ffa7ada61807c93`. Flutter CI #287 (`50956663151`) and platform validation #86 (`50956663185`) passed on the merge commit. Automated validation is green; hands-on Android, served-Web and Windows SRS persistence evidence remains pending and is tracked in `docs/RUNTIME_VERIFICATION_CHECKLIST.md`.
- **21 December 2026 latest main validation:** PR #36 documentation updates are squash-merged as `36dcfc715af540827806572f11d710f47eb90d1d`. Flutter CI #50718263099 passed both Linux and Windows jobs. Platform validation #50718263120 passed Android/Web platform generation and validation and the additional Windows desktop job. Supabase Preview passed. This closes the post-merge automated validation gate only; hands-on Android, served-Web and Windows SRS persistence/reload acceptance remains pending and requires recorded device/browser evidence.
- **19 December 2026 post-merge validation:** PR #31 squash-merged as `a5df751b5317e41ababe3357748ed3637c1cb996`. Flutter CI #236 and platform validation #74 both passed on the merge commit. Automated validation is green; real Android/Windows restart persistence and served-Web IndexedDB/worker/WASM checks remain pending. See `docs/PHASE_1_SRS_REVIEW_PLAN.md` for the exact verification procedure.

**Status:** Implementation merged in PR #31 on 19 December 2026. PR #39 subsequently ensured the Android and Windows verification artifacts enable `FF_SRS=true`; Web already did. PR #40 merged on 24 December 2026. The owner has now confirmed that the complete manual verification set passed and the app works as intended: Android and Windows review/restart persistence, served-Web review/reload persistence and worker/WASM checks, and Android/Web Vocabulary browser checks. Flutter CI #292 and platform validation #88 also passed on the latest PR #40 merge commit. Phase 1 is **closed by owner-confirmed runtime acceptance**. Raw device/browser versions and low-level measurements were not supplied in this update. Web SQLite remains an experimental package integration; the successful manual check does not change that upstream qualification.

Detailed execution record: [Phase 1 SRS review implementation plan](PHASE_1_SRS_REVIEW_PLAN.md). SRS remains disabled by default.

**Implemented and merged in PR #31:**
1. An idempotent catalog-to-cache/schedule repository enrolls the approved A1 noun catalog under stable IDs and preserves existing schedules.
2. A review session shows the German noun/article, accepts only the existing authored `meaningEn` answer through the deterministic grader, reveals approved content and records Again / Hard / Good / Easy through the existing SRS service.
3. The dedicated `/review` route and dashboard entries are hidden unless `FF_SRS=true` and the platform is supported.
4. Conditional storage setup keeps the native plugin factory on Android/iOS/macOS, initializes SQLite FFI on Windows, and uses IndexedDB through `sqflite_common_ffi_web` on Web.
5. Session loading/error/empty/completion/refresh behavior and signed-in/demo dashboard feature gates have automated test coverage.

**Automated validation passed in CI #226:**
- Dependency installation and Dart formatting.
- Static analysis and the full Flutter test suite.
- Routing tests with `FF_SRS=true`.
- Android debug APK build and artifact upload.
- Web SQLite setup and SRS-enabled Web build.
- Windows SRS-enabled debug build.

**Closure evidence (24 December 2026):**
- The resolver-generated `pubspec.lock` and SRS-enabled build/test matrix were validated in the earlier Phase 1 CI runs.
- The owner confirms that Android review/restart persistence, served-Web review/reload persistence and worker/WASM checks, and Windows review/restart persistence all passed.
- The owner also confirms the Phase 2A Vocabulary browser manual checks passed on Android and Web.
- Flutter CI #292 passed formatting, analysis, all tests, SRS-enabled navigation, Android APK build, Web SQLite setup/build and Windows SRS build on merge commit `59d54453044db17b5f31d9f53297e9b3c37ac28b`.
- Platform validation #88 passed platform generation, Android callback/application-ID verification, Android/Web builds and Windows build on the same merge commit.
- This is an owner-confirmed sign-off. Device/browser versions, due-count values and raw database measurements were not provided in the sign-off, so none are asserted here.
- Keep `FF_SRS` disabled by default; preserve the existing A1 lesson routes, curriculum, answer keys and NLP behavior.

Out of scope: full offline-app execution, cloud SRS sync, semantic grading, teacher assignments, progress analytics, and SRS availability on Linux/iOS/macOS/Fuchsia.

### Phase 2 — Vocabulary source audit and integration
**Status:** The read-only reference dictionary (PR #35) and A1 Vocabulary browser (PR #38) are merged; Phase 1 runtime acceptance is closed by owner confirmation and PR #41. The seven schema/editorial decisions in `VOCABULARY_SCHEMA_V2.md` are approved. Module-level byte verification and field mapping are complete for the four selected JavaScript modules; the broader source audit remains partial because no owner checksum manifest is available, the RAR inner files are not extracted, and self-authored PDFs/grammar materials remain unverified. Only `course/vocabulary-data.js` feeds the first reviewed noun slice. The Home & Household candidate audit is documented in `PHASE_2_CHUNK3_HOME_HOUSEHOLD_CANDIDATE_AUDIT.md`: 94 topic rows, 82 article-bearing, 11 exact matches already in the learner catalog and 71 source-only candidates. Ten Home & Household records have completed editorial review and are approved for a future additive import; eleven flagged candidates are deferred and the remaining 50 remain `needs_review`. No learner-catalog or SRS change has been made. Next: a separate additive import PR with content-version, provenance and regression checks; owner sign-off is required before merge.

**Outcome:** create a reviewed, versioned vocabulary source for Deutsch Guide by comparing the preserved German reference archive against the current A1 vocabulary asset, A1 lesson curriculum and Dart NLP lexicon. Integrate only reviewed records in small slices. The source archive is evidence for review, not permission for bulk import.

**Limited reference view already authorized:** the uploaded vocabulary source module may be surfaced in /dictionary as read-only lookup data with its original source metadata. It remains separate from learner catalogue schema v1/v2 and SRS. No article-bearing row is automatically certified as a noun, and no POS/plural/example data is inferred.

**Execution chunks:**
1. **Source inventory and baseline:** obtain the exact preserved source snapshots and checksums referenced by `GERMAN_REFERENCE_MASTER.md`; inventory vocabulary records and capture current app-data baselines without modifying content.
2. **Canonical data contract:** confirm noun fields, CEFR/provenance metadata, stable-ID policy, duplicate/sense handling and versioning. Keep the existing A1 v1 reader/SRS contract backward-compatible; use a new schema version or adapter for any wider record shape.
3. **Comparison report:** compare source candidates against `a1_vocabulary.json`, `a1.json` and `GermanLexicon`; report exact/near duplicates, conflicting articles/plurals, meanings, examples, CEFR differences, source-only and app-only records. Do not auto-resolve conflicts.
4. **Reviewed A1 noun slice:** integrate only owner-approved, evidence-supported A1 nouns; preserve existing IDs and content; retain source provenance and increment the catalog content version.
5. **NLP lexicon bridge:** derive only validated lexical metadata from the canonical catalog; keep current hand-authored rules/forms where evidence is absent and prove behavior parity with regression tests.
6. **Validation and handoff:** run schema/ID/duplicate/CEFR checks, content regression tests, NLP tests and Flutter CI; publish the audit report and next small content slice.

**Acceptance:**
- A reproducible inventory and duplicate/conflict report identifies source path, archive/version, source CEFR and review decision.
- Canonical schema and stable-ID policy are documented; existing IDs never change silently.
- Human review approves articles, plurals, meanings, examples and CEFR placement for every imported record.
- Automated checks validate required fields, supported levels, unique IDs/lemmas and source provenance.
- Existing A1 lesson curriculum and answer keys are unchanged unless a separately approved migration is documented and tested.
- SRS continues to use only approved records and the current exact-answer contract; no unreviewed synonyms are added.
- NLP regression tests prove that derived lexicon changes do not remove existing terms or alter established feedback.
- README, roadmap and this plan record each data-import chunk and its actual validation.

Not included: bulk import of A2/B1 curricula, phrase-pattern and grammar lesson engines, copying the reference app/LMS/backend code, new learner UI, semantic grading, cross-device sync, or full offline-app execution.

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
**Status:** Ongoing audit; the runtime configuration mismatch that bypassed sign-in on dotenv-configured builds has been corrected on the PR #31 branch, with a routing regression test awaiting CI. Physical-device sign-in/session restoration and callback checks remain open.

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

**17 December 2026 — Web and Windows SRS storage extension (implementation pending CI):** added a conditional database-factory selector. Android retains the sqflite plugin factory; Windows initializes `sqflite_common_ffi` and stores the database under the user's `LOCALAPPDATA/deutsch_guide`; Web selects `databaseFactoryFfiWeb` and uses IndexedDB. Added the Web worker/WASM setup command to CI and platform-scaffold workflows, added a Windows debug build job, and expanded the feature gate to Android, Web and Windows. The Web package requires Dart 3.14+, so the declared Dart SDK minimum is raised to 3.14.0. Run `dart run sqflite_common_ffi_web:setup --force` before local Web builds. This is local database persistence, not a promise of full offline app execution or cloud sync. CI, lockfile regeneration and real Android/Web/Windows persistence checks are pending. Phase 1 remains open; PR #31 remains draft/unmerged.


**17 December 2026 — Dependency lockfile capture:** the Flutter CI Android build artifact now includes the resolved `pubspec.lock`. This is a temporary handoff to regenerate the checked-in lockfile from the exact CI resolver output; do not consider dependency setup complete until that lockfile is committed and validated.

**18 December 2026 — PR #31 formatting correction prepared:** CI #224 (`50039655856`) failed at `dart format --output=none --set-exit-if-changed lib test`, which reported 35 files for reformatting. The Windows SRS-enabled debug build passed; static analysis, Flutter tests, SRS-enabled routing, Android APK and Web setup/build were skipped after the Linux formatting failure. Applied the supplied Dart 3.14 formatting-only patch to those 35 files; no behavior change is intended. Rerun CI before treating formatting as validated. The declared Dart SDK minimum is 3.14.0. `pubspec.lock` regeneration/commit and real Android/Web/Windows persistence checks are still pending; Phase 1 remains open and PR #31 remains draft/unmerged.

**18 December 2026 — SRS analyzer lint correction prepared:** CI #50220168944 passed dependency installation and Dart formatting (`66 files, 0 changed`), then failed `flutter analyze` on four `prefer_initializing_formals` diagnostics: one in `SrsService` and three in `SrsReviewRepository`. The correction uses private initializing-formal constructors behind public redirecting constructors. This keeps existing public named arguments (`database`, `vocabularyRepository`, `srsService`) intact; the supplied patch's direct private named parameters would have broken test callers in separate Dart libraries. Windows SRS-enabled build passed. Tests, SRS routing, Android and Web builds were skipped. Rerun CI to validate the correction. Lockfile and manual persistence checks remain pending; Phase 1 remains open, PR #31 stays draft/unmerged.


**18 December 2026 — PR #31 full automated validation passed:** Flutter CI #226 (`50220945475`) passed dependency installation, Dart formatting, static analysis, full Flutter tests, routing tests with `FF_SRS=true`, Android debug APK build/upload, Web SQLite setup and SRS-enabled Web build, and the Windows SRS-enabled debug build on code commit `1bd144f488f25f8e3a7a2f988eb884717c9b94da`. This is a green automated build/test matrix, not proof of runtime persistence. The checked-in `pubspec.lock` on the PR branch is byte-for-byte identical to `main` and lacks the newly declared Web SQLite package; Android/Web/Windows review-and-reload checks and browser worker/WASM serving verification remain open. Phase 1 stays in progress and PR #31 remains draft/unmerged.

**18 December 2026 — Phase 2 plan prepared:** added [PHASE_2_VOCABULARY_SOURCE_PLAN.md](PHASE_2_VOCABULARY_SOURCE_PLAN.md). The plan begins with exact source inventory, provenance, schema/ID policy and a conflict report before any import. It protects the current A1 lesson curriculum, answer keys and Dart NLP behavior. This is documentation only; Phase 2 implementation is blocked until Phase 1 is closed and merged.


**18 December 2026 — Documentation follow-up CI passed:** Flutter CI #227 (`50222494719`) passed on documentation commit `d8a1c173e1b37915646e94a0aeedec37d28b21be`. The Linux job passed dependency installation, Dart formatting, static analysis, full Flutter tests, SRS-enabled routing, Android debug APK build/upload, Web SQLite setup and SRS-enabled Web build. The Windows job passed the SRS-enabled debug build. The Android artifact includes the exact resolver-generated `pubspec.lock` (27,495 bytes; SHA-256 `f1210733aaa8db5b8ab5fe8ede44574ad94f808d061998431048ceb851c01674`) with `sqflite_common_ffi_web 1.3.2`, `sqflite_common_ffi 2.4.8` and `sqlite3 3.9.3`. The lockfile is inspected but remains uncommitted; the tracked branch lockfile is still identical to `main`. Phase 1 stays open pending lockfile commit and manual persistence/served-Web checks.


**18 December 2026 — CI #228 passed and the dependency lockfile was committed:** CI #228 (`50224107446`) passed every configured Linux step (dependency install, formatting, analysis, full tests, SRS-enabled routing, Android debug APK upload, Web SQLite setup/build) and the Windows SRS-enabled debug build on documentation commit `c02f0ea70bf0bfce814e34e00ef1925e19353e19`. The exact 27,495-byte resolver-generated `pubspec.lock` was committed from the CI Android artifact. SHA-256: `f1210733aaa8db5b8ab5fe8ede44574ad94f808d061998431048ceb851c01674`. Resolved versions include `sqflite_common_ffi_web 1.3.2`, `sqflite_common_ffi 2.4.8`, `sqflite_common 2.5.18+1` and `sqlite3 3.9.3`; Dart SDK floor is 3.14.0. Run the full CI matrix again on this lockfile commit. Manual Android/Web/Windows review-and-reload persistence checks and served-Web worker/WASM verification remain the only non-lockfile Phase 1 closure blockers. Keep PR #31 draft until those checks pass.


### 18 December 2026 — Lockfile CI and authentication routing correction

- Flutter CI #229 (`50287830196`) passed all configured Linux and Windows jobs on PR #31 lockfile commit `1b62ab4657f2b159afa3df1bf65f72f0ce5c4692`. The exact resolver-generated lockfile is now validated; Phase 1's remaining blockers are hands-on Android/Web/Windows SRS persistence and browser worker/WASM serving checks.
- The tested APK exposed a dual-source auth configuration defect. `main.dart` loads `config.env` through `EnvConfig`, but route/auth/profile consumers checked `AppConfig.hasSupabase` (compile-time defines), which were absent in the CI APK; this selected the demo dashboard. A second issue was that `.env.example` contains placeholders, not live credentials. The PR branch now aligns consumers with runtime `EnvConfig`, rejects placeholder values, prefers valid build-time defines, centralizes the injectable Supabase client and adds sign-in/config regression tests. The Flutter CI debug APK workflow writes `config.env` from the existing `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY` repository secrets, failing when either is absent.
- The PR branch now uses `EnvConfig.hasSupabase` consistently, shares the client through an injectable Riverpod provider, and adds a regression test that expects a configured dotenv build to redirect `/` to the sign-in screen. This change is committed; CI result is pending. It does not change the intended no-backend demo mode when valid runtime configuration is absent.

- Flutter CI #230 (`50291367133`) checked auth-fix commit `d31f67e3bf0d9427b230c2146ed96bee3d692248`: dependency installation passed, then Dart formatting failed because `app_router.dart` needed one line wrapped. Analysis, tests, routing regression, Android/Web builds were skipped. Windows dependency installation passed, but its build was cancelled after the PR head advanced to the documentation correction. The formatter-required change is applied; CI on the corrected head is pending.

- The authenticated debug APK workflow uses repository secrets `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY` to generate its bundled `config.env`, without printing values. It fails closed when either value is missing. This prevents a CI APK from appearing configured while containing only `.env.example` placeholders. `EnvConfig` ignores common placeholder tokens and prefers valid build-time defines over dotenv.

- Flutter CI #232 (`50291898694`) on commit `36b4ef67de33a37a5f3a602135b07641bd63363d`: Windows SRS-enabled debug build passed. Linux passed setup, dependency installation, formatting and analysis; the full Flutter test suite had 63 passes and one failure in `auth_runtime_config_test.dart`. The test constructed a Supabase client with automatic token refresh enabled, leaving a periodic timer in Flutter's fake-async widget-test zone. The regression test now disables refresh for its isolated fake client and registers `dispose`; production token-refresh behavior is unchanged. CI #233 was superseded by the latest configuration update; the corrected test awaits fresh validation.


**19 December 2026 — Auth/config regression-test correction applied:** Flutter CI #234 failed two config fixtures because `https://example.supabase.co` was rejected by the intentional placeholder filter, and the auth-routing widget test timed out after 10 minutes. Applied the targeted test-only correction on PR #31: use `learner-test.supabase.co` in both config fixtures; replace the real Supabase client with a fake signed-out client exposing only the auth state required by routing; and use five bounded 100 ms pumps instead of `pumpAndSettle()`. Production auth/config behavior is unchanged. The new commit awaits fresh CI; the three failures are not considered resolved until that run passes. PR #31 remains draft/unmerged. Next action: inspect the fresh CI result, including formatting, analysis, full tests, SRS-enabled routing and platform builds; retain the existing manual Android/Web/Windows persistence and served-Web worker/WASM closure gates.

**19 December 2026 — Phase 2 Chunk 0 started:** recorded the app baseline in `docs/PHASE_2_BASELINE.md` and added a frozen baseline fixture, `tool/phase2_baseline.dart` and `test/data/phase2_baseline_test.dart` to protect A1 vocabulary IDs, the A1 curriculum and the NLP lexicon. Chunk 0 is not complete: the original source archives and checksum manifest have not been supplied, and the Android, Web and Windows Phase 1 manual checks are still open. CI validation of the new test is pending.

**19 December 2026 — Phase 2 Chunk 1 drafted:** proposed the canonical vocabulary schema, ID policy, provenance manifest and source register (`docs/VOCABULARY_SCHEMA_V2.md`, `docs/PHASE_2_SOURCE_REGISTER.md`) with executable validators and fixtures (`test/support/vocabulary_schema.dart`, `test/data/vocabulary_schema_test.dart`). Production data is unchanged and all 61 current records satisfy the frozen v1 contract. Awaiting owner approval; archive field mapping and seven editorial decisions remain open. CI validation pending.

- **19 December 2026 — Vocabulary schema flow-control lint correction:** added braces to the three single-statement `if` blocks flagged by `curly_braces_in_flow_control_structures` in `test/support/vocabulary_schema.dart`. This is formatting-only: validation conditions, error identifiers, fixtures and production data are unchanged. Focused checks and Flutter CI are pending; Phase 1 runtime acceptance gates remain as previously recorded.

**Historical checkpoint after PR #35 (superseded 24 December 2026):** the Phase 1 Android/served-Web/Windows runtime checks were subsequently completed by owner confirmation and recorded in PR #41; the seven schema decisions were approved in PR #40. Chunk 3 is now open. Keep it restricted to verified `course/vocabulary-data.js` and per-record human review; the RAR inner files and broader archive set remain unverified. The reference-only /dictionary does not count as curated import or SRS enrollment.

**19 December 2026 — Owner-authorized reference vocabulary dictionary prepared:** uploaded bundle german_data_and_engine.js (SHA-256 338a4ae8f9d2e58c8e768b0ae97fee3febc613ac7ab60037edc082a9b224f4e2) contains course/vocabulary-data.js (SHA-256 9028460b1815a832b25efd958600b8bb6baf8d4c783e2d36eea3de78a90b810a). That module byte-matches both uploaded ZIP module snapshots. Parse: 80 topics, 2,946 entries (A1 1,331; A2 1,031; B1 584); article markers: der 692, die 825, das 377, absent 1,052. The RAR inner module and external checksum manifest remain unverified. Added a separate compressed reference asset, integrity manifest, /dictionary page, corrected A1 comparison report and tests on branch feat/reference-vocabulary-dictionary. No curated A1 record, A1 lesson/answer key, NLP lexicon or SRS behavior is changed. Draft PR #35 is open against main and is stacked on PR #34 so the normal PR CI workflow can run. Flutter CI on PR #35 is pending. PR #34 CI #242 passed both OS jobs and PR #34 remains open/unmerged.


**19 December 2026 — PR #35 CI failure corrected:** Flutter CI #256 failed at formatting (eight new/changed Dart files) and the Windows build (`gzip` undefined in the reference repository). Added the direct `archive: ^4.7.1` dependency, switched to checksum-verifying `GZipDecoder` from the platform-compatible archive package, regenerated `pubspec.lock`, and formatted `lib`, `test` and `tool` with Flutter 3.50.1's Dart formatter. One-time repair workflow #1 passed and was removed; no formatter automation remains in the repository. PR #35 stays draft pending the normal CI run on the updated source. No main-branch merge or runtime acceptance claim is made.


**19 December 2026 — PR #35 test failures corrected:** normal CI #262 passed dependency resolution, Dart formatting and analysis; its test suite identified (1) a missing Flutter widget import for `ValueKey`, (2) a comparator that required app/source gloss sets to be identical rather than allowing the app gloss to be a covered subset of the source gloss, and (3) an asset-load timing dependency in the screen filter test. The missing import is added; comparison now requires every app gloss component to be present in the source gloss while parenthetical nuance is flagged only when normalized meaning sets match; the screen tests use a small injected fixture while repository tests continue validating the full source asset. The two temporary formatter workflows passed and were removed. PR #35 remains draft pending full CI on the latest head; no merge or runtime acceptance claim is made.


**19 December 2026 — PR #35 analyzer-only correction:** CI #267 confirmed the latest comparator and deterministic UI fixture changes passed Dart formatting, but analysis reported that `material_ui` already exports `ValueKey`/widget symbols, making the explicit `flutter/widgets.dart` import redundant. Removed that import only. No application behavior or data changed; a fresh full CI run is pending.


**19 December 2026 — PR #35 comparator classification corrected:** CI #269 passed formatting and analysis; the test failure was a stale count expectation. The comparison now labels 56 records `meaning_coverage_match`, 3 `meaning_disagreement`, and 2 `app_only`; two coverage matches have `source_has_additional_senses` flags and one has `meaning_nuance`. The static comparison report, regression test and Phase 2 plan reflect these totals. The UI filter tests use a fixed in-memory fixture; the repository test still validates the actual full reference bundle. Latest normal CI is pending. No candidate has been promoted into curated A1 content or SRS.


**19 December 2026 — PR #35 formatting cleanup after comparison rename:** normal CI #271 reached the formatter and identified two modified Dart files. One-time Flutter 3.50.1 formatter workflow #5 passed and committed the formatting changes; its temporary workflow was removed immediately afterward. The next normal Flutter CI run must validate the fully formatted comparator, updated classification-count regression test, UI test fixture, Android/Web and Windows builds. PR #35 remains draft; no merge has occurred.


**19 December 2026 — PR #35 reference dictionary validation passed:** Flutter CI #276 passed formatting, Flutter analysis, full tests, SRS-enabled navigation, Android APK build/upload, Web SQLite setup and SRS-enabled Web build, and Windows SRS build. The final A1 comparison totals are 56 `meaning_coverage_match`, 3 `meaning_disagreement` and 2 `app_only`, with separate flags for two extra-source-sense cases and one parenthetical nuance. PR #35 remains draft/open and unmerged while the separate PR #34 dependency is resolved. The feature is on `feat/reference-vocabulary-dictionary`, not `main`. This does not close the Phase 1 hands-on Android, served-Web or Windows persistence gates, and it does not authorize curated vocabulary import or SRS enrollment.


**21 December 2026 — PR #35 squash-merged and validated:** PR #35 merged into `main` as `cc0316d802172d5f6940644957ae6af1a5509875`. The squash commit message names PR #35 and explicitly records that it includes PR #34's vocabulary schema lint fix. Flutter CI #50716525398 passed the Linux and Windows jobs on final PR head `6464806f129575abcd9b17651064a0405e54b591`; Supabase Preview was skipped because the branch has no Supabase preview. The main tree SHA equals the validated PR head tree SHA `f76e23c5a413876d14e745dfe36c43fc6b8a99eb`. The PR #34 roadmap note appears exactly once. Phase 1 runtime persistence checks and seven schema decisions remain open; no curated A1 records or SRS rows were imported.


**21 December 2026 — Final post-merge automated validation passed:** on main commit `36dcfc715af540827806572f11d710f47eb90d1d`, Flutter CI #50718263099 passed formatting, static analysis, full tests, SRS-enabled navigation, Android debug APK build/upload, Web SQLite setup and SRS-enabled Web build, and Windows SRS build. Platform validation #50718263120 passed Android/Web platform generation and validation plus the additional Windows desktop build. Supabase Preview passed. No manual persistence/reload checks are implied by these automated results. Phase 1 runtime acceptance remains open; owner approval of the seven schema recommendations remains required before Chunk 3.

**19 December 2026 — Phase 2A first slice (Vocabulary tab):** replaced the Vocabulary placeholder with a searchable browser and word detail screen over the reviewed 61-word A1 catalog (`docs/PHASE_2A_VOCABULARY_SECTION_PLAN.md`). The Dictionary stays separate and read-only; the catalog, SRS, lessons and NLP are unchanged. Learned/needs-revision marks, expansion beyond the 61 words and a level filter are deferred behind the Phase 1 persistence checks and the schema approval. CI validation pending.

**23 December 2026 — Phase 2A first slice merged and validated:** PR #38 is on `main` at `842f2599895c0b99f3519dc45ffa7ada61807c93` with its 19 tests, README, roadmap and Phase 2A plan. Flutter CI #287 and platform validation #86 passed, replacing the earlier "CI validation pending" status. Manual Vocabulary checks (Android, Web) and the Phase 1 SRS persistence checks (Android, Web, Windows) remain open and are not claimed. Catalogue expansion stays blocked on the persistence checks and owner approval of the schema decisions.


**24 December 2026 — Phase 2 schema approval and module mapping:** the seven editorial decisions are approved by owner delegation. Four JavaScript modules (`vocabulary-data.js`, `word-reference-data.js`, `phrase-reference-data.js`, `german-core.js`) were independently hashed from both supplied ZIPs and matched byte-for-byte to the uploaded bundle. `PHASE_2_FIELD_MAPPING.md` documents their structures and explicitly marks fields that are absent or out of scope. This completes the verified-module mapping subtask only; archive-wide/PDF audit remains partial, and no production learner data changed. At this checkpoint Phase 1 runtime evidence was still pending; the later PR #41 sign-off closed it.


**24 December 2026 — Phase 1 runtime acceptance closed:** the owner confirmed successful manual checks across Android, served Web and Windows, including SRS persistence/restart, and Vocabulary browser checks on Android/Web. PR #41 documents that sign-off and is merged as `5e4827810990361e5006786eb521201375acf483`; Flutter CI #294 passed. The PR #41 post-merge Flutter CI #295 and platform validation #89 later passed. The Phase 2 gate is open for the first reviewed A1 noun slice. The next Home & Household audit produced 71 source-only candidate rows, not pre-approved nouns or an import target. Do not alter the existing 61 records, A1 curriculum, answer keys, SRS schedules or NLP behavior.

**24 December 2026 — Phase 2 Chunk 3 Home & Household candidate audit:** the exact `course/vocabulary-data.js` module was extracted from both preserved ZIP snapshots and matched its recorded SHA-256. The topic contains 94 rows: 82 with article markers; 11 exact article/lemma pairs already exist in the learner catalog; 71 source-only pairs remain candidates. The audit checked those pairs against all 80 source topics, excluded the 12 no-article rows from the noun candidate register, and identified a ten-word proposed shortlist with source references and new example drafts. All candidate and shortlist rows remain `needs_review`; no learner data changed. See `PHASE_2_CHUNK3_HOME_HOUSEHOLD_CANDIDATE_AUDIT.md`.

**29 December 2026 — Phase 2 Chunk 3 editorial review of Home & Household slice 1:** ten nouns (Wohnzimmer, Schlafzimmer, Badezimmer, Sofa, Waschmaschine, Miete, Terrasse, Erdgeschoss, Herd, Schrank) were reviewed individually against the Goethe A1 course glossary, the Start Deutsch 1 word list and Duden, and approved for a future import. Eleven flagged words are deferred with reasons. The Duden "B1 vocabulary" marker on Terrasse, Erdgeschoss and Wohnzimmer is recorded as a disagreement and resolved to A1. Provenance manifest rows and content tests are added (`docs/PHASE_2_CHUNK3_HOME_HOUSEHOLD_EDITORIAL_REVIEW.md`). **Nothing is imported:** the app catalog is unchanged at 61 records. The import is a separate PR that needs owner approval.
