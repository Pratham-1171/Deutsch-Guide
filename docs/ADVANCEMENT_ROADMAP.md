# Deutsch Guide — Master Product & Engineering Roadmap

**Last updated:** 15 December 2026  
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
- No learner-facing SRS review session UI.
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

### Phase 1 — Learner-facing vocabulary review (next implementation)
**Status:** Planned. Target: next focused PR.

Build the first usable SRS experience on top of PR #30:
1. Inspect current vocabulary data schema, existing review service, navigation, theme and state-management patterns before changing code.
2. Design a focused review session: German prompt, article where applicable, learner answer, reveal/feedback, English meaning and approved example.
3. Connect only reviewed vocabulary records with stable IDs. Do not invent or silently transform educational data.
4. Grade using the existing deterministic accepted-answer behavior; do not introduce semantic grading in this phase.
5. Offer Again / Hard / Good / Easy and persist the selected quality through `SrsService.recordReview`.
6. Show due count, session progress, completion and a useful empty state.
7. Keep `FF_SRS` disabled by default; do not change existing A1 lesson flow.

Tests:
- Review screen states: disabled, loading, due items, empty queue, answer feedback and completed session.
- Correct/incorrect answer boundaries and accepted variants.
- Schedule persistence and due-list refresh after an answer.
- Navigation and regression tests for existing A1 paths.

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
