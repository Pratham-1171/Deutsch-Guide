# Development Guide

Deutsch-Guide is currently in a **technical-foundation-first** milestone. The Android, Web and Windows platform projects are already committed. Existing sign-in, learner profile, A1 curriculum, vocabulary foundation and offline Dart NLP must remain functional while the shared infrastructure is strengthened.

Before adding more educational datasets or lesson content, follow [the Technical Foundation Audit](docs/TECHNICAL_FOUNDATION_AUDIT.md) and the revised [Master Advancement Roadmap](docs/ADVANCEMENT_ROADMAP.md).

## Required software

| Tool | Purpose |
|------|---------|
| Git | Version control |
| Flutter (includes Dart) | Application framework |
| Visual Studio Code | Editor with Flutter and Dart extensions |
| Android Studio | Android SDK, emulator and build tools |
| Supabase CLI | Local database migrations and SQL security tests |
| Docker | Required by the local Supabase stack and Python service container checks |

Useful links: [Flutter installation](https://docs.flutter.dev/get-started/install), [Visual Studio Code](https://code.visualstudio.com/), [Android Studio](https://developer.android.com/studio), [Supabase CLI](https://supabase.com/docs/guides/cli) and [Docker](https://docs.docker.com/get-docker/).

## First run

From the repository root:

```bash
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter run
```

Without Supabase build-time values, the app currently enters its local demo mode. This behavior is intended for development only; production configuration must be made fail-closed as part of the foundation work.

## Supabase configuration

For local runtime configuration, copy the root template to the ignored Flutter asset:

```bash
cp .env.example config.env
```

Set `SUPABASE_URL` and `SUPABASE_ANON_KEY` in `config.env`. The app loads this file before Supabase initialization. The existing `--dart-define` configuration remains a fallback for compatibility. The file is ignored by Git and bundled into the app at build time. These are public client values and can be extracted from the app; never place a Supabase secret/service-role key there. CI creates a placeholder `config.env` from `.env.example` when the template is present, so builds do not require production credentials.

The configured project is `german-learning-platform` in Mumbai (`ap-south-1`). Pass its URL and **publishable** key at build time:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://egjtrbxjvrdsgsamvctc.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_SB_PUBLISHABLE_KEY
```

Replace the placeholder with the active `sb_publishable_...` key from Project Settings → API Keys. A publishable key is designed for client use but does not replace Row Level Security. Never put a Supabase secret or service-role key in Flutter, workflow logs or Git.

For release builds, pass the same public configuration to the relevant `flutter build` command. Production startup validation is a pending foundation task.

## Authentication and learner profile

The app currently supports:
- Email/password sign-up and sign-in.
- Sign-out and session-aware route redirects.
- Password reset requests and password updates from a recovery session.
- Learner profile creation through a database trigger.
- Profile read/update, display-name onboarding and CEFR level selection.

See [AUTH_SETUP.md](AUTH_SETUP.md) for provider and callback configuration. Android email-confirmation/password-recovery and Web session flows still require full end-to-end verification. The current database authorization covers each learner's own profile; it does **not** yet provide a student/teacher role or classroom authorization model.

## Database changes

Committed SQL migrations live in `supabase/migrations/`; structural profile-security assertions live in `supabase/tests/`. Review every migration for:
- RLS enabled on user-owned tables.
- Explicit least-privilege grants and policies.
- Cross-user isolation and role-boundary tests.
- Safe, repeatable migration ordering.
- No client access to privileged trigger functions or service credentials.

The SQL tests are not yet part of the current Flutter CI workflow. Local Supabase test setup and SQL security CI are required foundation work. Do not add progress, classroom or assignment tables until their ownership and authorization contracts are reviewed.

## Current milestone: technical foundations

The order is:

1. Repository governance and CI hygiene.
2. App configuration, routing/lifecycle, error handling and diagnostics.
3. Identity, student/teacher authorization and database security.
4. Local persistence and reliable offline-first synchronization.
5. Automated testing, migration/security CI and cross-platform validation.
6. Release readiness and reusable operational UX.
7. Resume educational-content expansion after the foundation-ready checklist passes.

Existing A1 content and offline NLP remain in the repository and must not regress. Do not bulk-import more vocabulary, verbs, grammar, spoken patterns or exercises during this milestone. Do not implement teacher-facing controls before database-backed roles and access rules exist.

## Code quality

- Run the CI formatting check before committing.
- Resolve errors and warnings reported by `flutter analyze`.
- Run `flutter test` and add regression tests for new behavior.
- Add repository/domain tests for business rules and integration tests for important flows.
- Add SQL security assertions for every new user-owned table.
- Prefer immutable data models and `const` constructors where appropriate.
- Keep screens focused on presentation; place business rules in domain/services and data access in repositories.
- Never log passwords, tokens, publishable-key values, or learner writing.

## Branch and commit conventions

- Keep `main` in a buildable state.
- Use short-lived branches such as `feat/local-progress-store`, `fix/auth-callback`, `chore/ci-hardening` and `docs/foundation-audit`.
- Use Conventional Commit messages, for example:
  - `feat: add local progress storage`
  - `fix: restore auth callback routing`
  - `chore: harden Flutter CI`
  - `docs: update technical foundation audit`
  - `test: cover offline sync retries`
- Open a pull request for each coherent change and wait for CI before merging.

## Application identifier

The Android application ID is `com.pratham1171.deutsch_guide`. Treat it as permanent after distribution; changing it later affects app identity and upgrade paths.
