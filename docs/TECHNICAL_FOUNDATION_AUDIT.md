# Technical Foundation Audit

**Audit date:** 29 November 2026  
**Audited branch:** `main`  
**Audited commit:** `5a257229c043ba4cd1f4c299d85a9b34b9a14824` (merge of the approved master roadmap)  
**Scope:** repository structure, Flutter application code, Supabase migrations/tests, GitHub Actions, project documentation and declared dependencies.

This is a repository-code audit. It does not independently verify the live Supabase dashboard, production email delivery, real-device flows, or deployment-provider configuration.

## Executive decision

**Pause expansion of educational content. Build and verify the shared platform foundations first.**

The repository already has a useful Flutter foundation, working authentication/profile code, bundled A1 curriculum, an offline Dart NLP foundation and an initial vocabulary repository. These existing features should be preserved. The next work should make the application secure, durable, testable and maintainable enough to support all learning modules without each module inventing its own storage, sync, permissions or error handling.

Do not delete or rewrite the existing A1 assets, NLP rules or vocabulary work. Freeze bulk educational-content expansion until the foundation gates below pass.

## Current implementation inventory

| Area | Evidence in repository | Audit status |
|---|---|---|
| Flutter app structure | `lib/core`, feature-oriented `lib/features`, shared widgets, Riverpod, GoRouter and themes | **Present; needs consolidation standards** |
| Platform targets | Android, Web and Windows project folders are committed | **Present; build workflow still needs review** |
| App configuration | `AppConfig` reads URL, publishable key and environment through `--dart-define` | **Basic only; no strict production validation** |
| Feature flags | Compile-time flags exist; teacher workspace defaults to enabled | **Basic only; role/entitlement enforcement absent** |
| Authentication | Supabase email/password sign-up, sign-in, reset, update password, sign-out and route refresh | **Implemented; real-device/Web end-to-end verification remains** |
| Learner profile | Profile model/repository/providers, onboarding/dashboard and profile-based route gate | **Implemented for learner profile only** |
| Authorization | Profile table RLS restricts rows to `auth.uid()`; grants are column-limited | **Partial; no teacher/student role model or staff authorization** |
| Database migrations | Two profile-related migrations | **Minimal; no general migration test pipeline** |
| Database tests | Structural profile RLS/privilege assertions exist in `supabase/tests` | **Present but not wired into GitHub Actions** |
| Local persistence | Bundled curriculum/vocabulary JSON is available offline | **No learner-progress local database/store found** |
| Progress synchronization | No progress tables, event outbox, sync repository or conflict policy found | **Missing** |
| Content architecture | Versioned A1 curriculum and A1 vocabulary asset/repository | **Existing foundation; content expansion paused** |
| NLP | Offline Dart rule engine and optional Python service | **Existing; keep local path independent of network** |
| Automated Flutter tests | Six test files are present; Flutter CI runs format, analyze, tests, Android debug and Web build | **Useful baseline; coverage and integration depth need work** |
| Python service CI | Separate workflow runs pytest, Ruff and Docker build when service paths change | **Present** |
| Release automation | Package version is `0.1.0+1`; release guidance exists | **No tag-driven signed release pipeline found** |
| Repository governance | README, DEVELOPMENT, RELEASES and LICENSE exist | **CONTRIBUTING, SECURITY, issue/PR templates and Dependabot config not found** |
| Observability | No shared app logging/crash-reporting abstraction found in the inspected dependency and source inventory | **Missing/basic** |

## Findings that affect implementation order

### 1. Authentication is not the same as authorization

The current profile model supports learner identity and CEFR level. The database has no role/teacher membership model, classroom, assignment, or teacher-to-student relationship. The compile-time `teacherWorkspace` flag is not an authorization boundary. A teacher screen or flag must never grant access by itself.

**Required:** design role claims or a database-backed membership model, define who can create/manage classrooms and assignments, and enforce all access with RLS and server-side/database checks before implementing teacher functionality.

### 2. Offline content exists; offline learner data does not

Bundled JSON makes the existing curriculum and vocabulary assets available without a network. That is not equivalent to offline-first progress. No local progress store, durable write queue, retry worker, sync cursor, conflict resolver or account-merge flow appears in the audited source tree. The dependency manifest also does not declare a local database package.

**Required:** establish a local-first progress domain and storage contract, durable pending operations, idempotent remote writes, conflict rules, account sign-in merge behavior and multi-device tests before adding further learning modules that depend on progress.

### 3. Supabase security coverage is too narrow for product growth

The profile migration uses RLS and restricted grants, and the SQL test checks important structural properties. But only the profile table is represented in the migrations. The SQL assertions are not run by the current Flutter CI workflow. No role, progress, classroom or assignment security policies exist yet.

**Required:** adopt a migration review convention, local Supabase test setup, SQL security CI, least-privilege grants and explicit cross-user/role-boundary tests before adding new user-owned tables.

### 4. CI and platform generation have overlapping responsibilities

The Flutter CI workflow runs on pushes and pull requests and checks formatting, analysis, tests, Android debug build and Web build. A second workflow runs on pushes to `main`, checks/generates platform projects, builds Android/Web, commits generated changes back to the selected branch, then builds Windows. This makes the push pipeline harder to reason about and can create self-triggered runs when it commits.

The workflows currently pass the public Supabase publishable key as a literal command-line value. A publishable key is intended for client use and is not a service-role secret, but it should still be managed consistently through repository/environment variables rather than duplicated in workflow YAML. No privileged Supabase key is present in the inspected workflow.

**Required:** separate one-time platform scaffolding from ordinary CI, avoid bot commits from routine validation, centralize Flutter version/configuration, and add SQL migration/security tests to CI.

### 5. Production configuration needs a fail-closed contract

When Supabase values are absent, the app deliberately runs demo mode. This is useful for local development. However, `APP_ENV=prod` currently does not itself enforce that required values are present or valid.

**Required:** production builds must fail early when mandatory configuration is missing or malformed; demo mode must be explicitly development-only. Validate URLs and environment names without logging keys.

### 6. Release and repository governance are incomplete

The package already declares `0.1.0+1`, and release instructions describe manual builds and signing. The repository has no tag-driven release workflow or signed release artifact process. No contribution/security policy, issue templates or Dependabot configuration was found in the audited tree.

**Required:** establish contribution/security guidance and issue templates, dependency update policy, a version/tag convention, artifact provenance and signing-secret handling before calling the project production-ready.

## Recommended technical-first sequence

The sequence below supersedes content-expansion work in the older roadmap ordering. Existing educational assets remain in place, but no new bulk content should be added until the foundation gates are complete.

1. **Repository governance and CI hygiene**
   - Add CONTRIBUTING and SECURITY guidance, issue/PR templates and Dependabot.
   - Separate platform scaffolding from normal validation.
   - Remove hard-coded configuration values from workflow files in favor of GitHub variables where appropriate.
   - Make Flutter, Android, Web and Python checks deterministic and document their exact scope.

2. **Application core and configuration**
   - Define dev/test/prod configuration and fail-closed production startup.
   - Standardize routing, auth refresh lifecycle, dependency injection, error states and logging.
   - Audit feature flags; keep them presentation/rollout controls, never authorization.
   - Add explicit app startup and configuration tests.

3. **Identity, roles and database security**
   - Specify student, teacher and future admin boundaries before creating role UI.
   - Design database-backed memberships and authorization policies.
   - Add migration conventions, local Supabase test configuration and SQL CI.
   - Verify auth callbacks, session restoration, password recovery and sign-out on Android and Web.

4. **Offline data and synchronization**
   - Define progress entities and stable identifiers.
   - Choose local persistence after a documented comparison (SharedPreferences is suitable only for small preferences; structured progress and queryable history need a database).
   - Add an outbox, retry/backoff, idempotency keys, sync status, conflict policy and account-merge rules.
   - Enforce user-scoped RLS and prove cross-device sync with two accounts/devices.

5. **Testing and quality gates**
   - Add domain, repository, widget, integration and database security coverage.
   - Establish coverage targets for critical domain logic and test offline/reconnect/error scenarios.
   - Add dependency/security checks and verify Android/Web/Windows build paths.

6. **Release readiness and operational UX**
   - Add version/tag release workflow, unsigned test artifacts first, then secure signing only after credentials are configured.
   - Add diagnostics that avoid collecting learner text or secrets.
   - Complete responsive/accessibility, loading/empty/error, connectivity and sync-status patterns.
   - Verify clean-install, upgrade and recovery paths.

7. **Only then resume educational expansion**
   - Continue with curriculum, dictionary, vocabulary, audio, exercises and NLP improvements using the shared platform contracts.
   - Keep authored answer keys authoritative and local NLP offline-first.
   - Do not introduce Gujarati or another learner-interface language.

## Definition of foundation-ready

Educational-content expansion can resume when all of these are true:

- [ ] Development and production configuration are distinct; production fails closed without valid required config.
- [ ] Student/teacher authorization is specified and enforced in the database, not by UI flags.
- [ ] Auth flows pass Android and Web end-to-end checks.
- [ ] Local progress survives app restart and network loss.
- [ ] Sync is retryable, idempotent and safe under duplicate/out-of-order events.
- [ ] Two-user RLS tests prove isolation; teacher access is limited to assigned learners.
- [ ] Database migration/security tests run in CI.
- [ ] Flutter tests cover critical domain/repository flows and offline/reconnect states.
- [ ] Android and Web CI builds pass; Windows build is verified on its supported runner.
- [ ] Repository governance, dependency updates and release procedures are documented.

## Explicit non-goals for this audit

- Do not import more German vocabulary, verbs, grammar, spoken patterns or lesson PDFs.
- Do not build a teacher dashboard before the role and classroom security model.
- Do not deploy the optional Python NLP service or add paid hosting.
- Do not add ONNX/model downloads before offline data, app lifecycle and release foundations are stable.
- Do not remove or break the currently working sign-in, learner profile, A1 curriculum, vocabulary repository or offline Dart NLP.
