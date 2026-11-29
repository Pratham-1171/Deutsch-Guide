# Contributing to Deutsch-Guide

Thank you for helping improve Deutsch-Guide. Keep changes focused, preserve existing learner-facing behavior, and do not add or modify educational content unless the task explicitly asks for it.

## Branch naming

Create a short-lived branch from the latest `main`. Use one of these prefixes:

- `feat/<short-description>` — new application functionality.
- `fix/<short-description>` — bug fixes.
- `chore/<short-description>` — maintenance, dependencies, tooling and CI.
- `docs/<short-description>` — documentation-only changes.
- `test/<short-description>` — test-only changes.
- `refactor/<short-description>` — internal restructuring without intended behavior changes.

Use lowercase words separated by hyphens. Examples:

- `feat/offline-progress-store`
- `fix/auth-callback`
- `chore/foundation-governance-ci`

Do not commit directly to `main`.

## Before opening a pull request

1. Keep the change small and scoped to one purpose.
2. Add or update tests when behavior changes.
3. Run the relevant checks locally:

```bash
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

4. Review the diff and ensure no credentials, tokens, signing keys, local environment files, or generated build artifacts are included.
5. Update README or relevant technical documentation when the change materially changes setup, architecture, or project status.

## CI requirement

**All required CI checks must pass before a pull request is merged.** Do not bypass failing checks without an explicit maintainer decision and a documented reason. If CI fails, inspect the failing step, fix the underlying issue, and push the correction to the same branch.

The Flutter CI workflow validates formatting, static analysis, tests, and supported build targets. Other workflows may run when their relevant paths change.

## Security and configuration

- Never commit `.env`, Supabase secret/service-role keys, passwords, access tokens, signing keys, or private certificates.
- Use `.env.example` only for non-secret placeholders and variable names.
- Flutter client builds may contain a Supabase publishable/legacy anon key; authorization must still be enforced by database Row Level Security.
- Do not send learner writing to external services unless the product owner has explicitly approved that architecture.

## Pull request expectations

- Use a descriptive title and explain the reason for the change.
- Include validation evidence.
- Complete the repository pull-request checklist.
- Avoid unrelated formatting or content changes.
