# German Learning Platform (A1–C2)

A cross-platform Flutter application for learning German across CEFR levels A1 to C2.

## Product language

The learner-facing interface and instructional explanations are in English, and German is the language being learned. Do not add additional interface languages, translated UI, or a language-preference setting unless the product owner explicitly changes this requirement.

> **Repository status (29 December 2026):** PRs #38–#43 are merged. PR #41 (Phase 1 runtime sign-off) merged as `5e4827810990361e5006786eb521201375acf483`; Flutter CI #294 passed. PR #42 (Home & Household source audit) merged as `2bed327c2fc5cf3f58a117b4eec092f3e118b451`; Flutter CI #296 passed. On PR #41's merge commit, post-merge Flutter CI #295 and platform validation #89 both passed. On the PR #42 merge commit, post-merge Flutter CI #297 and platform validation #90 both passed. PR #43's initial CI #298 and final-head CI #299 both passed Linux and Windows jobs; PR #43 merged as `f0141fabe40958ce0eb7ef75dd5f9151444aeef0`. The owner confirmed all manual verification is complete and the app works as intended: SRS persistence/restart checks on Android, served Web and Windows, plus Vocabulary browser checks on Android/Web. Phase 1 runtime acceptance and Phase 2A manual checks are closed by owner confirmation; device/browser versions and raw measurements were not supplied. The seven schema decisions are approved. Four selected JavaScript modules remain byte-verified and mapped, but archive-wide verification is partial: the RAR remains unextracted and self-authored PDFs/grammar materials remain unverified. The Home & Household audit lists 71 source-only candidates and a proposed ten-word shortlist, all `needs_review`. No candidate has been imported. Existing A1 lessons, answer keys, SRS IDs/schedules and NLP behavior remain protected.

## Planned platforms

- Android
- Web
- Windows desktop

## A2 lesson foundation

A2 currently has a feature-flagged structure only: typed lesson metadata, a repository contract, and a placeholder screen. No A2 lesson content is shipped yet. Enable it for development with `--dart-define=FF_A2_LESSONS=true`; the default is disabled. The existing A1 curriculum, lesson player and NLP rule engine are unchanged. The repository contract is designed for local persistence through `DatabaseHelper` and connectivity-gated work through `SyncManager`; full progress sync is not implemented.

SRS is opt-in via `--dart-define=FF_SRS=true` and disabled by default. The merged [PR #27](https://github.com/Pratham-1171/Deutsch-Guide/pull/27) adds a local review schedule and read-only due-vocabulary query; [PR #29](https://github.com/Pratham-1171/Deutsch-Guide/pull/29) verifies the v1-to-v2 migration against a persistent SQLite file. [PR #30](https://github.com/Pratham-1171/Deutsch-Guide/pull/30) is merged and adds exact-answer grading, local Leitner schedule writes and a v2-to-v3 migration. Its successful CI #185 covered formatting, analysis, tests, Android debug APK and Web build. SRS remains disabled by default. Cross-device progress sync remains separate work.

## Learning features

- CEFR learning paths (A1–C2)
- Reading, listening, writing and speaking practice
- Vocabulary, grammar, verbs and exercises
- Searchable German dictionary
- German text-to-speech and listening audio
- Learning progress and spaced repetition
- NLP-assisted sentence analysis, grammar feedback and answer evaluation
- Contextual vocabulary learning and adaptive exercises
- AI-supported German conversation practice

## Curated learning content

- A bundled, offline A1 noun catalog is present as a separate versioned content asset; it stores grammatical article, plural, English meaning, topic and bilingual example sentence. It is a curated starter set, not the complete reference vocabulary.
- The existing ten-unit A1 lesson curriculum remains unchanged while vocabulary becomes a reusable source for future grammar, verb, speaking-pattern and exercise modules.
- The self-authored German vocabulary, irregular-verb, *sein* Perfekt, separable-verb and spoken-pattern PDFs are approved source material for this project. The visual dictionary is reference-only; do not copy its protected illustrations or text.
- See [Learning content foundation](docs/LEARNING_CONTENT_FOUNDATION.md) for the data contract, source policy and staged integration status.


## German reference library

The repository now includes the index to the preserved German source library: [Complete German reference pack](docs/GERMAN_REFERENCE_MASTER.md). The original ZIP/RAR archives and extracted snapshots remain in the separate master reference archive; the full archive is not duplicated into this Git repository.

The reference collection preserves vocabulary, grammar, verb/phrase data, pronunciation references, exercise-generation modules, reading/writing systems, course UI and supporting engine code. The source material explicitly documents A1, A2 and B1 grammar. It does not establish a complete B2–C2 curriculum.

**Reference-only status:** `main` contains the read-only `/dictionary` backed by `course/vocabulary-data.js`. It preserves 2,946 source records across 80 topics with source keys, article markers, German text, English gloss, topic and source CEFR labels only; it does not infer POS, plurals, examples or reviewed CEFR placement, and no reference entry is enrolled in SRS. `word-reference-data.js`, `phrase-reference-data.js` and `german-core.js` have now been byte-matched across the two supplied ZIP snapshots and the concatenated bundle, with their structures documented in `docs/PHASE_2_FIELD_MAPPING.md`. They remain reference/future-schema material, not inputs to the curated learner catalogue or NLP lexicon. The RAR contents and the self-authored PDFs remain unverified. Preserve existing A1 lesson content and answer keys. Keep learner-facing explanations in English and do not introduce Gujarati or another interface language.

## Upcoming plans

The canonical, ordered product and engineering plan is [docs/ADVANCEMENT_ROADMAP.md](docs/ADVANCEMENT_ROADMAP.md). **All repository work must follow that file.** PR #42's Home & Household audit is merged. Flutter CI #296 passed; post-merge Flutter CI #297 and platform validation #90 both passed on the PR #42 merge commit. Earlier post-merge Flutter CI #295 and platform validation #89 passed. The audit lists 71 source-only candidates. The slice-1 editorial review approved ten records for a future additive import and deferred eleven flagged candidates; the remaining 50 stay `needs_review`. Nothing has been imported. The next gate is a separate additive catalog PR with a content-version increment and regression tests; owner sign-off is required before merge. The seven schema decisions are approved. The wider source audit remains partial: no owner checksum manifest is available, the RAR is unextracted, and self-authored PDFs/grammar materials remain unverified. Preserve the current 61 records, A1 lessons, answer keys, SRS schedules and NLP behavior.

The roadmap explicitly adopts an online-first product model. A fully offline app run is not a planned deliverable. Local SQLite/cache remains only where it supports defined workflows such as the current SRS schedule, responsiveness or retry handling. Supabase is the source of truth for account-backed progress and cross-device synchronization.

- **16 December 2026 — Platform validation checked:** platform validation #68 and #69 passed Android debug APK, Web and Windows builds, artifact uploads, platform generation, Supabase callback verification and code checks. Flutter CI #188 was cancelled during setup, so its formatting, analysis, tests and builds remain unverified. The master roadmap records these exact outcomes; a completed Flutter CI run is still required for an all-checks-green claim.
- **16 December 2026 — Main CI health gate cleared:** Flutter CI #191 passed formatting, analysis, all 47 tests, Android debug APK and Web build. Platform validation #71 passed Android, Web and Windows builds, uploads, platform generation and Supabase callback checks. Platform run #70 had a transient Maven Central HTTP 429 during Android dependency resolution; the subsequent #71 run passed. The roadmap records the full run-by-run status. Phase 0 is satisfied; next is Phase 1, learner-facing SRS review UI.
- **16 December 2026 — Phase 1 SRS review plan:** added docs/PHASE_1_SRS_REVIEW_PLAN.md and expanded the master roadmap with a five-chunk delivery sequence. Code audit confirmed the A1 vocabulary catalog has stable IDs and reviewed bilingual noun fields, while the SRS due query reads from vocab_cache without an existing catalog-enrollment bridge. Chunk 0 is complete; Chunk 1 will connect the existing catalog to the queue without adding or rewriting educational content. No application code has changed in this planning chunk.

- **16 December 2026 — SRS Chunk 1 implementation:** added a repository that enrolls existing reviewed A1 nouns into the SRS due queue using stable catalog IDs, approved fields and one SQLite transaction. Repeated initialization refreshes the catalog payload but preserves existing review schedules; SRS-disabled builds return before database work. Added tests for enrollment, payload round-trip, idempotency, disabled behavior, malformed data and rollback. No vocabulary asset or A1 lesson was changed. CI validation is pending; see docs/PHASE_1_SRS_REVIEW_PLAN.md.

- **16 December 2026 — SRS Chunk 1 test refinement:** kept the transaction-rollback test on its fixture database connection so the test does not create a second in-memory database instance with an ambiguous lifetime. Application behavior and vocabulary data are unchanged; CI validation remains pending.

- **16 December 2026 — SRS Chunk 1 formatting correction:** Flutter CI #194 installed dependencies successfully but failed the Dart formatting gate in `srs_review_repository.dart` and `srs_review_repository_test.dart`; analysis, tests and builds were skipped. Applied formatter-required wrapping corrections in those two files. The updated PR head is awaiting a fresh CI result; no runtime behavior changed.

- **16 December 2026 — SRS Chunk 1 second formatting attempt:** Flutter CI #195 passed dependency installation and formatter-checked the branch, but the test file still required a Dart formatter change. The production repository file was no longer flagged. Shortened three test descriptions to keep their test declarations on one line. Analysis, tests and builds remain unrun until formatting passes.

- **16 December 2026 — SRS Chunk 1 third formatting failure and correction:** Flutter CI #196 again passed dependency installation but failed the Dart formatting gate on `test/features/srs_review_repository_test.dart`; analysis, tests, Android and Web builds were skipped. The previous test-name shortening did not fix the formatter discrepancy. Reworked the two awaited schedule lookups to store query results before reading `.single`, avoiding the formatter-sensitive chained expression. A new CI run is pending; no application behaviour or learning content changed.

- **16 December 2026 — SRS Chunk 1 fourth formatting failure and correction:** Flutter CI #197 passed setup and dependency installation but again failed Dart formatting in `test/features/srs_review_repository_test.dart`; analysis, tests and Android/Web builds were skipped. Separating awaited query results from `.single` access did not resolve the formatter discrepancy. The remaining split method chain in the malformed-payload fixture is now replaced by a precomputed timestamp. A fresh CI run is pending; no application behaviour or learning content changed.

- **16 December 2026 — SRS Chunk 1 analysis failure and correction:** Flutter CI #198 passed dependency installation and Dart formatting, then failed `flutter analyze` because `package:sqflite/sqflite.dart` was unnecessary; `sqflite_common_ffi.dart` already exports the used members. Flutter tests and Android/Web builds were skipped. Removed the redundant import and updated the roadmap/Phase 1 plan. A fresh validation run is pending; no runtime behaviour or learning content changed.

## README update log and maintenance rule

**24 December 2026 — Phase 2 schema decisions and JavaScript field mapping:** the seven editorial decisions in `VOCABULARY_SCHEMA_V2.md` are approved by owner delegation. Four selected modules were verified byte-for-byte across both uploaded ZIPs and the `german_data_and_engine.js` bundle; their structures and non-mappings are recorded in `PHASE_2_FIELD_MAPPING.md`. This completes the module-level mapping subtask only, not the broader archive/PDF audit. No production vocabulary, A1 lessons, answer keys, SRS, Dictionary or NLP data changed. At this checkpoint, Phase 1 runtime evidence was still pending; it was subsequently closed by the owner-confirmed sign-off recorded below.

- **23 December 2026 — Phase 2A first slice merged and validated:** PR #38 squash-merged as `842f2599895c0b99f3519dc45ffa7ada61807c93`. Flutter CI #287 (`50956663151`) and platform validation #86 (`50956663185`) passed on the merge commit. The Vocabulary browser and word detail screens are on `main` with automated validation complete. Manual Vocabulary checks on Android and Web and the Phase 1 SRS persistence checks on Android, Web and Windows are still outstanding; see `docs/RUNTIME_VERIFICATION_CHECKLIST.md`. No application code or learning data changed in this documentation update.
- **21 December 2026 — Final post-merge main validation passed:** on main commit `36dcfc715af540827806572f11d710f47eb90d1d`, Flutter CI [#50718263099](https://github.com/Pratham-1171/Deutsch-Guide/actions/runs/50718263099) passed Linux formatting, analysis, all tests, SRS-enabled routing, Android APK build/upload, Web SQLite setup/build and Windows SRS build. Platform validation [#50718263120](https://github.com/Pratham-1171/Deutsch-Guide/actions/runs/50718263120) passed Android/Web platform generation and validation plus the additional Windows desktop build. Supabase Preview passed. All configured post-merge automated checks are green. This does not replace Phase 1 hands-on persistence/reload verification on Android, served Web and Windows; those runtime gates remain open. The seven schema choices remain proposals awaiting owner approval.

- **21 December 2026 — PR #35 merged and post-merge tree verified:** squash-merged as `cc0316d802172d5f6940644957ae6af1a5509875`. The squash message names PR #35 and says it includes PR #34's vocabulary schema lint fix. Flutter CI [#50716525398](https://github.com/Pratham-1171/Deutsch-Guide/actions/runs/50716525398) passed Linux and Windows jobs on the final PR head; Supabase Preview was skipped because this branch has no Supabase preview. The main tree SHA matches the validated PR head's tree exactly. The PR #34 README and roadmap notes each appear once, and the README has no conflict markers. Phase 1 Android/Web/Windows runtime persistence checks and seven schema decisions remain open; no curated A1 noun or SRS import was made.

- **19 December 2026 — Reference dictionary validation passed:** Flutter CI [#276](https://github.com/Pratham-1171/Deutsch-Guide/actions/runs/50484196063) passed the Dart format gate, analysis, all tests (including complete reference-asset count and comparison regression), SRS-enabled navigation, Android debug APK build/upload, Web SQLite setup and SRS-enabled Web build, and Windows SRS build. The comparator reports 56 `meaning_coverage_match`, 3 `meaning_disagreement`, 2 `app_only`; flags disclose 2 additional-source-sense cases and 1 parenthetical nuance. PR #35 remains open/draft and unmerged while the separate PR #34 dependency is resolved; no dictionary change has been merged to `main`.


- **19 December 2026 — Comparator formatting cleanup:** CI #271 found two Dart files changed by the final classification rename (`tool/phase2_compare_lib.dart` and `test/data/phase2_source_comparison_test.dart`). The one-time formatter workflow #5 ran Flutter 3.50.1 `dart format lib test tool`, passed and committed the formatting output; that temporary workflow was then removed. The next full PR CI run is pending. PR #35 remains draft/unmerged.


- **19 December 2026 — A1 comparison and regression-test correction:** CI #269 passed formatting and analysis; the only remaining failure was a stale assertion expecting 53 exact/5 disagreement rows when the comparator found 56 app-meaning coverage matches and 3 meaning disagreements. Renamed the classification to `meaning_coverage_match`, explicitly flags 2 cases where the source has extra senses, retains 1 parenthetical `meaning_nuance` flag, and updated the machine-checked test and `docs/PHASE_2_A1_COMPARISON_REPORT.md`. The UI filter tests use a deterministic in-memory fixture; the repository test still checks all 2,946 real records. Updated PR CI is pending. No source candidates were imported and the PR remains draft/unmerged.


- **19 December 2026 — Reference dictionary and source audit prepared (draft PR #35):** added a read-only /dictionary backed by a separate reference-only asset with 2,946 entries across 80 topics (A1 1,331; A2 1,031; B1 584). The bundle module was byte-matched to the same module in both uploaded ZIP snapshots; the RAR contents and an external checksum manifest remain unverified. Added an integrity manifest, corrected comparison report, reproducible Dart comparator (`tool/phase2_compare.dart` and `tool/phase2_compare_lib.dart`), repository/model, search and level/topic/article filters, and regression tests. Source fields are retained without inventing POS, plurals or examples. Existing 61-entry A1 catalogue, lessons, answer keys and NLP lexicon are unchanged; no reference data enters SRS. **CI failures and fixes:** #256 identified the missing cross-platform gzip decoder and eight unformatted Dart files; these were fixed with `archive 4.7.1`, a regenerated lockfile and Flutter 3.50.1 formatting. CI #262 then identified a missing `ValueKey` import, an overly strict gloss comparison (59 disagreements instead of the expected 5) and a UI filter test that depended on loading the full asset within a short timeout. Added the missing import, changed comparator matching to source-sense coverage while retaining additional-sense flags, and made screen filter tests use a four-record in-memory fixture. The separate repository test still validates all 2,946 source entries and article/level totals. Both one-time formatter runs passed and their temporary workflows were removed. CI #267's only analysis diagnostic was a redundant `flutter/widgets.dart` import in the fixture-based screen test; that import has been removed. PR #35 remains draft; the next full CI run is pending and nothing has been merged.


- **19 December 2026 — Vocabulary schema flow-control lint correction:** added braces to the three single-statement `if` blocks flagged by `curly_braces_in_flow_control_structures` in `test/support/vocabulary_schema.dart`. This is formatting-only: validation conditions, error identifiers, fixtures and production data are unchanged. Focused checks and Flutter CI are pending; Phase 1 runtime acceptance gates remain as previously recorded.


- **19 December 2026 — Phase 1 status wording aligned:** clarified that Chunk 4 and the lockfile/automated validation are complete and merged, while only the three hands-on runtime persistence/served-Web gates remain open. Removed stale present-tense wording that described PR #31 as unmerged. No application code or learning content changed.

- **19 December 2026 — PR #31 merged and post-merge validation passed:** squash-merged as `a5df751b5317e41ababe3357748ed3637c1cb996`. Flutter CI #236 passed all configured Linux and Windows steps; platform validation #74 passed Android, Web and Windows build/callback/artifact checks. Updated this README, the master roadmap and Phase 1 plan. Runtime persistence checks on Android/Windows and served-Web IndexedDB plus worker/WASM verification remain pending; no manual result is claimed.

Keep this log current with short, dated entries. **Every repository change, including a small bug fix, formatting correction, CI adjustment or documentation-only change, must update this README and [docs/ADVANCEMENT_ROADMAP.md](docs/ADVANCEMENT_ROADMAP.md) in the same PR/commit. Follow the roadmap before every task and update it at every implementation step.** Record what changed, the affected area, validation actually run, and any outstanding follow-up. Update the relevant phase/architecture document too when its scope changes. Never describe pending work as shipped or pending CI as passed.

- **14 December 2026 — Reference index:** added docs/GERMAN_REFERENCE_MASTER.md. The full archive remains a separate reference pack; no learning data or engine code was imported into the app.
- **14 December 2026 — CI maintenance:** PR #28 merged; platform validation now creates dotenv assets from the committed example templates on Linux and Windows before running checks.
- **15 December 2026 — SRS foundation merged:** merged PR #27 as `2fb65aa8c2b73e89afe89c3888873bd2085f25dc`. Added the feature-flagged local review schedule, SQLite v1-to-v2 migration, read-only due-vocabulary query and tests. Pre-merge Flutter CI passed formatting, analysis, tests, Android debug and Web build. Grading, schedule updates and progress sync remain future work.
- **15 December 2026 — Migration verification merged:** merged PR #29 as `e8109295b5ea1a4621abe89390cfbce06d161ca2`. Its persistent-file test opens a real v1 database as v2 through the app's migration callback and verifies cached vocabulary, the review table, due-date index and database version. PR #29 CI #178 passed.

- **15 December 2026 — Master roadmap replaced:** rewrote `docs/ADVANCEMENT_ROADMAP.md` as the canonical online-first product and engineering sequence. Removed full offline app execution from planned deliverables; retained local SQLite only for defined supporting workflows. Added verified baseline, phase dependencies, acceptance criteria, mandatory per-step update workflow and definition of done. Next implementation: main-branch health check, then learner-facing SRS review UI. Post-README Flutter CI #186 was cancelled during Flutter setup (checks skipped); platform validation #66 was still running at the last inspection.

## Technology

### Existing application

- Flutter / Dart
- Riverpod for state management
- GoRouter for navigation and authentication redirects
- Supabase for authentication, PostgreSQL, storage and backend functions
- `flutter_dotenv` for local public client configuration via the ignored `config.env` asset (see [Development Guide](DEVELOPMENT.md))
- GitHub Actions for continuous integration and builds

### On-device German NLP (offline-first)

- Dart rule engine for local tokenisation, selected lemmatisation/POS hints and conservative A1–B1 grammar feedback
- Learner-facing offline checker at `/grammar`
- Curriculum-aware feedback in selected A1 lesson exercises, linked to stable local NLP rule IDs
- Optional ONNX Runtime Mobile model adapter planned only after German model licensing, Android operator compatibility and device benchmarks are verified
- Supabase remains responsible for authentication and progress sync; learner text is not sent to the server for local analysis
- The current rule engine is deliberately limited and does not claim complete German grammar correction or statistical parsing

See [On-device German NLP architecture](docs/ON_DEVICE_GERMAN_NLP.md) for implementation scope, validation status and model acceptance criteria.

### Optional online German NLP service

- Python and FastAPI for a separately deployed NLP API
- spaCy 3.8.18 with the CPU-oriented German `de_core_news_sm` 3.8.0 pipeline for tokenization, lemmatization, part-of-speech, morphology and syntax
- LanguageTool for spelling and grammar suggestions (candidate; not integrated yet)
- OpenThesaurus and other licence-approved lexical resources for word relations
- Sentence Transformers or another benchmarked German-capable embedding model for semantic similarity
- Optional LLM provider integration for tutor conversations and controlled content assistance
- Docker-based deployment, with the service hosted in or near the Supabase Mumbai region where practical

The Python spaCy service remains an optional online integration. The on-device Dart engine works without it. ONNX inference, lexical datasets, semantic evaluation, LLM and speech technologies remain candidates subject to licence, compatibility and quality review. See `services/german-nlp/THIRD_PARTY_NOTICES.md` for model provenance and licensing notes. The Flutter application must never contain server-side secrets or model-provider keys.

## German NLP architecture and integration flow

The application keeps Flutter as the presentation/client layer and Supabase as the identity and learner-data platform. German NLP runs locally by default; the Python service is optional.

```text
Flutter app (Android / Web / Windows)
        |
        +--> Local Dart German NLP + curriculum-aware grammar rules
        |       +--> tokenisation and selected lemmas/POS hints
        |       +--> offline grammar feedback and explanations
        |       +--> optional future ONNX Runtime Mobile model
        |
        +--> Supabase Auth / PostgreSQL / RLS (identity and progress sync)
        |
        `--> Optional online FastAPI service (spaCy / LanguageTool adapters)
                only when explicitly enabled and available
```

### Request flow

1. The learner enters German text in the Flutter app.
2. The on-device Dart NLP engine analyses it locally; no network request or learner-text upload is required.
3. Flutter displays rule findings, offsets and explanations.
4. Supabase is used separately for authentication and permitted progress synchronisation.
5. An optional remote NLP adapter may be enabled in a future release; it must authenticate requests, enforce limits and return versioned responses without persisting raw learner text by default.

### Planned NLP capabilities

- **Sentence analysis:** tokenization, lemmas, part of speech, morphology, verb forms and syntax.
- **Vocabulary intelligence:** articles, plurals, conjugations, synonyms, antonyms, word families, collocations and contextual examples.
- **Grammar and writing feedback:** spelling, grammar, word order, case and learner-friendly explanations.
- **Semantic answer evaluation:** identify plausible equivalent answers without treating similarity as proof of grammatical correctness.
- **Exercise intelligence:** create and validate level-constrained tasks using approved vocabulary and grammar content.
- **AI tutor:** guided conversations and explanations using controlled prompts and curriculum context.
- **Speech extensions:** transcription, listening and pronunciation feedback in a later stage.

### Integration principles

- Keep the on-device Dart engine as the default analysis path. Never ship service-role credentials, provider keys or privileged NLP secrets in Flutter. Optional remote processing must be explicitly enabled and must not block offline learning.
- Keep the authored curriculum as versioned, reviewable content and treat it as the educational source of truth.
- Use deterministic rules and curated answer keys for exact grammar tasks; use semantic models only where meaning-based evaluation is appropriate.
- Apply CEFR constraints and human-reviewed quality tests to generated content.
- Require JWT verification, RLS, rate limits, input validation, timeouts and safe error responses.
- Minimise retention of learner writing and tutor conversations; define retention and deletion rules before storing them.
- Cache only safe, non-user-specific analysis results unless cache isolation is explicitly designed.
- Verify the licence and permitted use of every package, model and dataset before adoption.
- Preserve existing authentication and learner flows; introduce changes incrementally behind tested API contracts.

### NLP implementation roadmap

The detailed scope, acceptance criteria and delivery gates are maintained in [German NLP Integration Plan](docs/GERMAN_NLP_INTEGRATION_PLAN.md).

1. **Phase 0 — Foundation:** compatibility review, licence register, CEFR data standards, API contracts and benchmark design.
2. **Phase 1 — Service infrastructure:** FastAPI, Docker, Supabase JWT verification, versioned endpoints, rate limiting, observability and deployment.
3. **Phase 2 — Linguistic engine:** German sentence tokenization, lemmatization, POS, morphology and syntax.
4. **Phase 3 — Vocabulary intelligence:** lexical data, word relations, inflections, examples and CEFR metadata.
5. **Phase 4 — Grammar and writing:** grammar service integration, error classification and learner-friendly feedback.
6. **Phase 5 — Semantic evaluation:** embeddings, answer equivalence, confidence thresholds and false-positive controls.
7. **Phase 6 — Exercise intelligence:** constrained generation, validation, ambiguity checks and answer-key tests.
8. **Phase 7 — AI tutor:** contextual conversations, safe provider integration and structured tutor responses.
9. **Phase 8 — Speech:** speech recognition, text-to-speech and pronunciation/listening workflows.
10. **Phase 9 — Flutter integration:** client repositories, feature screens, loading/error states and progressive rollout.
11. **Phase 10 — Production hardening:** security, CEFR quality benchmarks, load tests, monitoring and release validation.

**Current status:** The primary shipped path is the local Dart A1 rules engine, now modularised in PR #12. Selected A1 lesson exercises surface supplemental offline feedback from explicitly mapped rule IDs; authored answer keys remain authoritative. It provides limited tokenisation, selected verb agreement, conservative article-form compatibility, capitalisation and a narrow word-order check. It is not a complete grammar checker. A separate authenticated FastAPI/spaCy sentence-analysis service exists in the repository but is not deployed or required by the app. LanguageTool remains an optional, unmerged adapter; no paid hosting or online NLP dependency is part of the current offline-first release.

## Prerequisites

- **Flutter 3.50.1 (stable)** and the Dart SDK bundled with it.
- Git and an editor such as Visual Studio Code.
- Android Studio with the Android SDK and platform tools for Android builds.
- A Supabase account and project for online authentication and learner-data services. Supabase is optional when running the existing local demo mode.

## Local Setup

1. Clone the repository and open its root directory.
2. Create your local environment file from the public template:
   ```bash
   cp .env.example .env
   ```
3. The existing default `lib/main.dart` entry point reads `config.env`; copy the same local values there:
   ```bash
   cp .env config.env
   ```
4. Install dependencies and run the app:
   ```bash
   flutter pub get
   flutter run
   ```

Set `SUPABASE_URL` and `SUPABASE_ANON_KEY` (or `SUPABASE_PUBLISHABLE_KEY`) in the local file. These are public client credentials, not secrets. Never put a Supabase service-role/secret key in a Flutter asset or Git.

### Development and production entry points

The separate entry points use their matching dotenv assets:

```bash
cp .env.dev.example .env.dev
flutter run --target lib/main_dev.dart

cp .env.prod.example .env.prod
flutter build apk --release --target lib/main_prod.dart
```

Fill in the appropriate public Supabase URL and key before using either environment. Development can run in local demo mode when no Supabase values are supplied. Production startup requires valid Supabase configuration. The local `.env`, `config.env`, `.env.dev` and `.env.prod` files are ignored by Git; commit only the `.example` templates.

For automated Android releases, push a version tag such as `v1.0.0`. The release workflow requires the repository Actions secrets `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY`, runs analysis and tests, builds the production APK, and attaches it to the GitHub Release.

## Architecture

- **Flutter / Dart:** cross-platform learner application, with Riverpod state management and GoRouter navigation.
- **Supabase:** authentication and PostgreSQL-backed learner services. Access to user data must be enforced with database Row Level Security; see [docs/SECURITY.md](docs/SECURITY.md).
- **Offline persistence and sync:** `sqflite` provides the local SQLite foundation and `connectivity_plus` gates the sync skeleton. Full progress queueing, conflict resolution and remote sync are not implemented yet.
- **Build flavors:** `lib/main_dev.dart` and `lib/main_prod.dart` select `.env.dev` and `.env.prod` respectively, using a shared `SupabaseService` bootstrap.
- **Release automation:** GitHub Actions runs validation and publishes an Android APK when a `v*` tag is pushed.

See [CONTRIBUTING.md](CONTRIBUTING.md) for branch, review and quality-check expectations, and [docs/SECURITY.md](docs/SECURITY.md) for the Supabase security baseline.

## Authentication and learner profile

The app provides email/password registration, sign-in, password reset, sign-out and session-based route guards. A new account receives a learner profile and is guided through display-name and CEFR-level onboarding. Profile data is read and updated through authenticated Supabase access with row-level security. See [AUTH_SETUP.md](AUTH_SETUP.md) for email-provider and redirect configuration. Physical-device email confirmation and recovery still need end-to-end verification.

## Roadmap and project documentation

- [Phase 4 plan — platform readiness and learner profile](docs/PHASE_4_PLAN.md)
- [Phase 5 plan — curriculum and first A1 learning path](docs/PHASE_5_PLAN.md)
- [German NLP integration plan — architecture, phases and acceptance criteria](docs/GERMAN_NLP_INTEGRATION_PLAN.md)
- [Phase 6 plan — complete A1 curriculum](docs/PHASE_6_PLAN.md)
- [A1 grammar gap audit — source comparison and recommendations](docs/A1_GRAMMAR_GAP_AUDIT.md)
- [PR #13 — merged A1 curriculum](https://github.com/Pratham-1171/Deutsch-Guide/pull/13)

## Quality checks

Run these checks before opening a pull request:

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

The Flutter CI workflow runs these checks and conditionally builds Android and Web when their platform folders are present.

## Release builds

The Android, Web and Windows project folders are generated by the platform scaffold workflow. Run release builds only after that workflow has completed:

```bash
flutter build apk --release
flutter build appbundle --release
flutter build web --release
flutter build windows --release
```

See `RELEASES.md` for release preparation and signing guidance.

## License

This project is licensed under the MIT License. See [LICENSE](LICENSE).

- **15 December 2026 — SRS engine implementation prepared:** `feat/srs-review-engine` adds case-insensitive, whitespace-normalized exact-answer grading; a five-box offline Leitner scheduler (1/2/4/7/14-day intervals); atomic local schedule writes; and a v2-to-v3 SQLite migration that preserves existing schedule rows. Tests cover grading boundaries, quality transitions, disabled-feature behaviour and migration preservation. PR #30 Flutter CI #183 failed at the formatting gate because one SRS test assertion needed Dart formatter reflow; analysis, tests and builds were therefore skipped. The assertion has been reformatted in commit `8f8796739094609420605da7b0c2bdd9063f96df`; a fresh CI run for the updated head is pending. SRS remains disabled by default; no review UI, semantic grading or cloud progress sync is included.

- **15 December 2026 — Offline Leitner SRS engine merged:** merged PR #30 as `ff6d6202583ee0e07398dee836c4f6e24375ac8f`. Added exact-match vocabulary answer grading, atomic five-box Leitner review scheduling (1/2/4/7/14-day intervals), SQLite v2-to-v3 migration preserving existing rows, and tests for grading, progression, disabled behaviour and migration. Flutter CI #185 passed formatting, analysis, tests, Android debug APK build/upload and Web build. SRS remains disabled by default; learner-facing review UI, vocabulary-source integration and cloud progress sync remain future work.

- **16 December 2026 — SRS Chunk 1 CI validated:** Flutter CI #199 passed on commit `1db02a6c8e51b1172b21b8e261cbc33b2c20ea88`: dependency installation, Dart formatting, static analysis, Flutter tests, Android debug APK build/upload and Web build all completed successfully. This validates the Chunk 1 repository bridge on the feature branch; it does not complete Phase 1. PR #31 remains draft. Next: implement Chunk 2 review session UI in a separate documented step.

- **16 December 2026 — SRS Chunk 2 review screen started:** added the first learner-facing A1 noun review session screen on the feature branch. It presents the article and noun, accepts the existing exact-match English meaning, reveals approved meaning/example content, offers Again/Hard/Good/Easy and persists the selected quality through the existing SRS service. Loading, disabled, error, no-due and completion states are included. Added widget coverage for the answer/quality flow and disabled state. The route and dashboard entry are intentionally deferred to Chunk 3. CI validation is pending; PR #31 remains a draft because GitHub rejects merge attempts while a PR is draft.

- **16 December 2026 — SRS Chunk 2 formatting correction:** Flutter CI #202 on `d788d93e66fd54fc1ce923a52361ca5bbf3829cf` passed dependency installation and failed the Dart formatting check in `srs_review_screen.dart` and `srs_review_screen_test.dart`. Static analysis, Flutter tests, Android APK and Web builds were skipped. Applied formatter-only changes to the two flagged files and recorded the failure in the master roadmap and Phase 1 plan. A fresh check of the corrected head is required; no functional behavior or learning content was intentionally changed.


- **16 December 2026 — SRS Chunk 2 second formatting check:** Flutter CI #203 on `a6921a7a15585367452ed3e8ac58bb47add77933` passed dependency installation but failed the Dart formatting gate because `srs_review_screen.dart` still contained one formatter-reflowed `Text` widget. Analysis, tests, Android APK and Web builds were skipped. The exact remaining formatting change is applied in this commit; runtime behavior is unchanged. Await a fresh CI run before advancing to Chunk 3.


- **16 December 2026 — SRS Chunk 2 patch applied:** applied `srs-ci-fix.patch` to the review screen and widget test. Replaced string concatenation with interpolation, reformatted the feedback conditional, and switched the test Material import to `material_ui`. This is a targeted formatting/lint/import correction; no learning content, grading rules, scheduling behavior or feature defaults changed. Fresh CI validation is pending.


**16 December 2026 — SRS Chunk 2 widget-test timeout diagnosis and patch:** Flutter CI #205 (`49784678600`) passed dependency installation, Dart formatting and static analysis. The full test suite reported 53 passed and one failed: `shows A1 noun, checks answer and saves quality` timed out after 10 minutes; Android APK and Web builds were skipped. The supplied `srs-widget-test-fix.patch` is being applied to use `databaseFactoryFfiNoIsolate`, execute real asynchronous repository/SQLite work through `tester.runAsync`, and replace unbounded `pumpAndSettle` loading waits with a bounded `pumpUntil` helper. This targets test scheduling/isolate behavior only; it does not change production SRS logic or educational content. Fresh CI is required to verify the fix.

**16 December 2026 — SRS Chunk 3 scope:** Chunk 3 is restricted to Android route/dashboard integration behind the default-off SRS flag. Web and Windows database support is a separate task and a blocker before Phase 1 can close; Android checks alone will not establish cross-platform SRS readiness.


- **16 December 2026 — SRS Chunk 2 formatting correction (CI #206):** Flutter CI #206 (`49789090437`) passed dependency installation but failed Dart formatting only in `test/features/srs_review_screen_test.dart`. Analysis, tests, Android APK and Web build were skipped. Removed the extra blank line identified in that test file; no runtime or learning-content behavior changed. README, master roadmap and Phase 1 plan record this failure and the pending revalidation. The async widget-test fix is not yet validated; do not proceed to Chunk 3 until CI passes.


- **16 December 2026 — SRS Chunk 2 validation passed:** Flutter CI #209 (`49789608583`) on branch head `e12d443e69fc8a7cd4ac171a10a30b63894f4808` passed dependency installation, Dart formatting, static analysis, all Flutter tests, Android debug APK build/upload and Web build. This includes the SRS review widget test that timed out in CI #205. CI #208 was cancelled during Flutter setup and is superseded by #209. Chunk 2 is validated; Phase 1 remains open.
- **16 December 2026 — SRS Chunk 3 Android-only integration:** added a dedicated `/review` route and dashboard entry for both demo and Supabase learner dashboards. Both are visible only when `FF_SRS=true` and the runtime platform is Android; Web and other native platforms remain excluded. Added platform-gate tests. Existing `/vocabulary`, A1 routes, auth redirects and default-off feature behavior are preserved. Validation is pending on the updated branch. Web/Windows SQLite/database-factory compatibility remains a separate Phase 1 closure blocker.


- **16 December 2026 — SRS Chunk 3 CI #210 formatting correction:** Flutter CI #210 (`49790731221`) passed dependency installation and failed only the Dart formatting gate in `lib/core/routing/app_router.dart`; analysis, tests, Android APK and Web build were skipped. Applied the formatter-only conditional-tuple reflow and recorded the exact result in the master roadmap and Phase 1 plan. Fresh PR validation is pending; Chunk 3 is not yet validated and PR #31 remains draft/unmerged.


- **17 December 2026 — SRS Chunk 3 validation passed:** Flutter CI #49960824199 (`49960824199`) on `8387b3a29a40b468fb9ad532991bd0cc4b5b782a` passed dependency installation, Dart formatting, static analysis, all Flutter tests, Android debug APK build/upload and Web build. All configured steps passed; no steps were skipped. The Android-only `/review` route/dashboard gate is validated. Web/Windows database compatibility remains unresolved and Phase 1 stays open. PR #31 remains draft and unmerged.


- **17 December 2026 — SRS Chunk 4 implementation:** added session-state tests for loading, load error/retry, empty queue, wrong-answer feedback, save failure, completion and refresh. Added a route/dashboard feature-gate test and a CI step that runs routing tests with `FF_SRS=true`. Fixed refresh to reset the reviewed count/reveal/answer state and corrected singular completion wording. Validation is pending. Android device verification and Web/Windows database compatibility remain open; PR #31 remains draft.


- **17 December 2026 — Chunk 4 validated; signed-in dashboard test added:** Flutter CI #212 (`49972059296`) passed on `b55aec0c3d86f5af98d5561a88758b6dd13e6c26`, including formatting, analysis, full Flutter tests, the `FF_SRS=true` routing suite, Android debug APK build/upload and Web build. Added a signed-in learner-dashboard feature-gate regression test; validation of this new test is pending. Android device verification and Web/Windows database compatibility remain open; PR #31 remains draft and unmerged.


- **17 December 2026 — Signed-in dashboard test validated:** Flutter CI #214 (`49973152822`) passed formatting, analysis, all Flutter tests, the `FF_SRS=true` routing suite, Android debug APK build/upload and Web build on head `7a9a09db88eae591f049591809cf6c55ecba4f4e`. The signed-in dashboard SRS feature-gate test is validated.

- **17 December 2026 — Web/Windows SRS storage extension:** added platform-specific database factories (Windows FFI in `%LOCALAPPDATA%\deutsch_guide`; Web IndexedDB via `sqflite_common_ffi_web`), enabled the SRS gate on Android/Web/Windows, added Web worker/WASM setup to CI, and added a Windows debug build job. The Web dependency requires Dart 3.14+, so the SDK minimum was raised to 3.14.0. Local Web builds require `dart run sqflite_common_ffi_web:setup --force`. The implementation is awaiting CI and `pubspec.lock` regeneration; real Android/Web/Windows persistence checks remain required. This is not full offline-app support or cloud sync. PR #31 remains draft and unmerged.

- **CI dependency provenance:** the Android build artifact now also carries the resolved `pubspec.lock`, so the exact dependency resolution used by CI can be committed and reviewed after the platform-storage build passes.

- **18 December 2026 — PR #31 formatting correction prepared:** applied the supplied Dart 3.14 formatter patch to 35 Dart source/test files after CI #224 (`50039655856`) failed only at the formatting check. The Windows SRS-enabled debug build passed in that run; analysis, tests, Android build and Web setup/build were skipped because formatting stopped the Linux job. The formatting patch is intended to be non-functional. Revalidation is pending. `pubspec.lock` and real Android/Web/Windows persistence checks remain outstanding; Phase 1 stays open and PR #31 remains draft/unmerged.

- **18 December 2026 — SRS analyzer lint correction prepared:** CI #50220168944 confirmed Dart formatting passes and the Windows SRS build passes, but `flutter analyze` stopped on four `prefer_initializing_formals` diagnostics in the SRS constructors. The correction uses private initializing-formal constructors behind public redirecting constructors, preserving the existing `database:`, `vocabularyRepository:` and `srsService:` call-site API. Revalidation is pending; tests and Android/Web builds were skipped in that run. Phase 1 remains open; PR #31 remains draft and unmerged.


- **18 December 2026 — PR #31 automated validation passed:** Flutter CI #226 (`50220945475`) passed dependency installation, formatting, analysis, all Flutter tests, SRS-enabled routing tests, Android debug APK build/upload, Web SQLite setup and Web build, plus the Windows SRS-enabled debug build on code commit `1bd144f488f25f8e3a7a2f988eb884717c9b94da`. This validates the configured build/test matrix, not browser/device persistence. The checked-in `pubspec.lock` remains identical to `main` and does not include the new Web SQLite dependency; manual Android/Web/Windows review-and-reload checks and Web worker/WASM serving verification remain open. Phase 1 stays open; PR #31 remains draft/unmerged.
- **18 December 2026 — Phase 2 planning:** added `docs/PHASE_2_VOCABULARY_SOURCE_PLAN.md` for a source-audit-first, versioned vocabulary integration. It inventories the preserved reference archive against existing app data, requires provenance and human review, and protects A1 lessons/answer keys and current NLP behavior. No educational records or engine code were imported. Phase 2 implementation is blocked until Phase 1 is closed and merged.

- **18 December 2026 — Documentation follow-up CI passed and lockfile resolver output captured:** Flutter CI #227 (`50222494719`) passed all configured Linux steps (dependency installation, formatting, analysis, full tests, SRS-enabled routing, Android debug APK upload, Web SQLite setup/build) and the Windows SRS-enabled debug build on commit `d8a1c173e1b37915646e94a0aeedec37d28b21be`. Its Android artifact contains the resolver-generated `pubspec.lock` (27,495 bytes; SHA-256 `f1210733aaa8db5b8ab5fe8ede44574ad94f808d061998431048ceb851c01674`) resolving `sqflite_common_ffi_web 1.3.2`, `sqflite_common_ffi 2.4.8` and `sqlite3 3.9.3`. The artifact lockfile has been inspected but is not yet committed to the PR branch; the tracked lockfile still matches `main`. Real Android/Web/Windows persistence and served Web worker/WASM verification remain outstanding, so Phase 1 stays open.

- **18 December 2026 — Resolver-generated dependency lockfile committed:** CI #228 (`50224107446`) passed both Linux and Windows jobs. Committed the exact 27,495-byte `pubspec.lock` from its Android build artifact; artifact SHA-256 is `f1210733aaa8db5b8ab5fe8ede44574ad94f808d061998431048ceb851c01674`. It resolves `sqflite_common_ffi_web 1.3.2`, `sqflite_common_ffi 2.4.8`, `sqflite_common 2.5.18+1` and `sqlite3 3.9.3`, with Dart SDK constraint `>=3.14.0 <4.0.0`. A fresh CI run is required on this lockfile commit. Manual Android/Web/Windows persistence after reload and served Web worker/WASM checks are still outstanding; Phase 1 remains open.

- **18 December 2026 — Lockfile CI #229 passed:** on PR #31 head `1b62ab4657f2b159afa3df1bf65f72f0ce5c4692`, Linux passed dependency installation, formatting, analysis, all tests, SRS-enabled routing, Android APK build/upload, Web SQLite setup and SRS-enabled Web build; Windows passed the SRS-enabled debug build. Artifact: `deutsch-guide-debug-apk`. The committed resolver lockfile is now validated. Manual Android/Web/Windows persistence and Web worker/WASM serving checks remain open.
- **18 December 2026 — Authentication runtime configuration defect identified and corrected in the PR branch:** startup loaded `config.env`, but route/auth/profile consumers checked `AppConfig.hasSupabase`, which only reads compile-time `--dart-define` values. The CI APK therefore bypassed sign-in and entered demo mode despite having initialized Supabase. Updated the router, auth/profile providers and auth page frame to use `EnvConfig.hasSupabase`; introduced a shared injectable Supabase client provider and added a routing regression test for dotenv-configured builds with no compile-time defines. CI validation of this fix is pending; physical-device sign-in/session checks remain part of the authentication release gate.

- **18 December 2026 — Roadmap validation record corrected:** removed the stale Phase 1 item that still listed the lockfile check as pending. CI #229 already passed on the lockfile commit; only real Android/Web/Windows SRS persistence and Web worker/WASM browser checks remain for Phase 1 closure.

- **18 December 2026 — Authentication fix formatting check:** Flutter CI #230 (`50291367133`) installed dependencies and then failed only the Dart format gate, reporting one line in `lib/core/routing/app_router.dart`. Static analysis, tests, Android/Web builds were skipped. The Windows debug build was cancelled when the documentation follow-up advanced the PR head. Applied the exact formatter-required line wrap; no behavior changed. The new auth regression test is not validated yet.

- **18 December 2026 — Authenticated debug build configuration:** verified `.env.example` contains template placeholders. Updated `EnvConfig` to ignore placeholder values and prefer real `--dart-define` settings over dotenv fallbacks. Updated Flutter CI to create `config.env` from the existing `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY` repository secrets without printing them; the build stops rather than publish an authenticated APK if either is absent. Added tests for placeholder rejection and valid runtime configuration. Validation is pending.

- **18 December 2026 — Auth regression test lifecycle correction:** Flutter CI #232 completed Windows build successfully; Linux dependency installation, formatting and analysis passed, but the full suite reported 63 passed / 1 failed because the test's temporary `SupabaseClient` started a periodic token-refresh timer. The test client now disables auto-refresh and registers disposal; production auth auto-refresh is unchanged. CI #233 was running before this test-only correction; a fresh run is required.


- **19 December 2026 — Auth/config regression-test correction applied:** updated `test/env_config_test.dart` to use a non-placeholder test hostname (`learner-test.supabase.co`), preserving the existing placeholder rejection policy. Replaced the real Supabase client in `test/core/routing/auth_runtime_config_test.dart` with a signed-out fake client that has no network, timers or storage, and replaced unbounded `pumpAndSettle()` with five bounded pumps. This directly addresses the three failures in Flutter CI #234; the change is committed to PR #31 and awaits fresh CI. No production auth behavior, credentials, educational content or SRS logic changed.

- **19 December 2026 — Phase 2 Chunk 0 started:** recorded the app baseline in `docs/PHASE_2_BASELINE.md` and added a frozen baseline fixture, `tool/phase2_baseline.dart` and `test/data/phase2_baseline_test.dart` to protect A1 vocabulary IDs, the A1 curriculum and the NLP lexicon. Chunk 0 is not complete: the original source archives and checksum manifest have not been supplied, and the Android, Web and Windows Phase 1 manual checks are still open. CI validation of the new test is pending.

- **19 December 2026 — Phase 2 Chunk 1 drafted:** proposed the canonical vocabulary schema, ID policy, provenance manifest and source register (`docs/VOCABULARY_SCHEMA_V2.md`, `docs/PHASE_2_SOURCE_REGISTER.md`) with executable validators and fixtures (`test/support/vocabulary_schema.dart`, `test/data/vocabulary_schema_test.dart`). Production data is unchanged and all 61 current records satisfy the frozen v1 contract. Awaiting owner approval; archive field mapping and seven editorial decisions remain open. CI validation pending.

- **Phase 2 source-audit status:** module verification and field mapping are complete for `vocabulary-data.js`, `word-reference-data.js`, `phrase-reference-data.js` and `german-core.js`; see `docs/PHASE_2_FIELD_MAPPING.md`. Phase 1 runtime acceptance is closed by owner confirmation. The wider archive audit remains partial because the RAR contents and self-authored PDFs/grammar materials are not verified. The seven schema decisions are approved. Home & Household Chunk 3 candidate comparison is documented in `docs/PHASE_2_CHUNK3_HOME_HOUSEHOLD_CANDIDATE_AUDIT.md`: 71 source-only article-bearing candidates. Slice 1 has ten records approved for a future additive import and eleven flagged candidates deferred; the other 50 remain `needs_review`. Nothing has been imported. The next gate is the separate additive import PR, including provenance, content-version increment and regression tests.

- **19 December 2026 — Phase 2A first slice (Vocabulary tab):** replaced the Vocabulary placeholder with a searchable browser and word detail screen over the reviewed 61-word A1 catalog (`docs/PHASE_2A_VOCABULARY_SECTION_PLAN.md`). The Dictionary stays separate and read-only; the catalog, SRS, lessons and NLP are unchanged. Learned/needs-revision marks, expansion beyond the 61 words and a level filter are deferred behind the Phase 1 persistence checks and the schema approval. CI validation pending.


- **24 December 2026 — Phase 1 runtime acceptance closed by owner confirmation:** the owner confirmed all manual verification passed and the app works as intended, covering Android, served Web and Windows SRS persistence/restart checks plus Android/Web Vocabulary browser checks. Raw environment versions and database measurements were not supplied and have not been fabricated. This sign-off was merged in PR #41 as `5e4827810990361e5006786eb521201375acf483`; Flutter CI #294 passed. The Home & Household candidate audit subsequently completed and is recorded in `docs/PHASE_2_CHUNK3_HOME_HOUSEHOLD_CANDIDATE_AUDIT.md`. See `docs/RUNTIME_VERIFICATION_CHECKLIST.md` and `docs/PHASE_2_VOCABULARY_SOURCE_PLAN.md`.


- **24 December 2026 — Phase 2 Chunk 3 Home & Household candidate audit:** independently extracted `course/vocabulary-data.js` from both supplied ZIP snapshots and confirmed the module SHA-256 `9028460b1815a832b25efd958600b8bb6baf8d4c783e2d36eea3de78a90b810a`. The Home & Household topic contains 94 rows, 82 with article markers; 11 exact pairs already exist in the 61-word catalog, leaving 71 source-only candidates. The 71 pairs were checked against all 80 source topics for exact duplicates/article conflicts. A ten-word shortlist was researched against Goethe Deutsch Online A1 Chapter 8 and Duden; every candidate remains `needs_review` pending editorial sign-off. No learner-catalog, manifest approval, SRS, curriculum, answer-key or NLP data changed. See `docs/PHASE_2_CHUNK3_HOME_HOUSEHOLD_CANDIDATE_AUDIT.md`.

- **29 December 2026 — Phase 2 Chunk 3 editorial review of Home & Household slice 1:** ten nouns (Wohnzimmer, Schlafzimmer, Badezimmer, Sofa, Waschmaschine, Miete, Terrasse, Erdgeschoss, Herd, Schrank) were reviewed individually against the Goethe A1 course glossary, the Start Deutsch 1 word list and Duden, and approved for a future import. Eleven flagged words are deferred with reasons. The Duden "B1 vocabulary" marker on Terrasse, Erdgeschoss and Wohnzimmer is recorded as a disagreement and resolved to A1. Provenance manifest rows and content tests are added (`docs/PHASE_2_CHUNK3_HOME_HOUSEHOLD_EDITORIAL_REVIEW.md`). **Nothing is imported:** the app catalog is unchanged at 61 records. The import is a separate PR that needs owner approval.
