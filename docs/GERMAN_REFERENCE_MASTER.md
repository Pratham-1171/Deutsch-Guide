# Deutsch Guide — Complete German Reference Pack

Prepared from the three reference archives uploaded for this project.

## What this pack contains

This is an archival reference bundle, not an import-ready change to the Deutsch Guide repository. It preserves the uploaded source archives and full extracted source snapshots so future work can consult the full German learning data and its supporting engine.

- **All three original uploads** are stored unchanged under `00_ORIGINAL_UPLOADS/`.
- **The full contents of both ZIP snapshots** are extracted under `01_SOURCE_SNAPSHOTS/`, each under its own original project root. No files from one snapshot overwrite another.
- **The original RAR** is retained unchanged. Its 47 listed file paths are all present in the expanded ZIP snapshot with matching file sizes; the RAR is still preserved separately as its own source.
- `02_REFERENCE_INDEX/` contains a navigation index, file manifest and RAR listing.

No educational content has been silently selected, rewritten, merged, corrected, translated, level-reassigned or discarded. Duplicates and older versions are retained in their source locations.

## Level coverage visible in the source material

The expanded source README identifies the course as **German A1–B1**. It includes dedicated grammar documents for:

- A1 — `docs/grammar/01_A1.md`
- A2 — `docs/grammar/02_A2.md`
- B1 — `docs/grammar/03_B1.md`

The grammar, vocabulary, exercise and engine modules also carry CEFR-level metadata. The pack preserves those tags as authored. It does **not** claim that the uploaded sources contain a complete B2, C1 or C2 curriculum; no dedicated grammar files for those levels were identified in the expanded ZIP inventory.

## Quick navigation — expanded source snapshot

Root: `01_SOURCE_SNAPSHOTS/02_FOR_MORE_INFO_ZIP/Sprachtreppe-Next-main/`

### Core learning data

- `course/vocabulary-data.js` — topic-based vocabulary records.
- `course/grammar-reference-data.js` — structured grammar lessons and examples.
- `course/grammar-expansion.js` — extended explanations, teaching notes and CEFR grammar coverage.
- `course/phrase-reference-data.js` — verb forms, collocations, connectors, patterns and phrase/reference data.
- `course/word-reference-data.js` — pronunciation rules, opposites, synonyms and word references.
- `docs/grammar/` — A1, A2 and B1 grammar notes.
- `docs/vocabulary/README.md` — compact vocabulary lists and revision guidance.
- `docs/writing/01_Email_and_Letter_Templates.md` — A1–B1 email/letter templates and phrase bank.

### Engine and exercise systems

- `course/german-core.js` — German grammar/morphology core, curated lexicon and clause-generation logic.
- `course/core-engine.js` and `course/engine-v8.js` — course engine modules.
- `course/exercises-v8.js` and `course/exercise-registry.js` — exercise generation/registry.
- `course/content-expansion.js` — expanded learning content.
- `course/reading-writing-v8.js` — reading and writing task generation.
- `course/achievement-data.js` and `course/enhancements.js` — course learning-support logic.

### Course UI and build references

- `course/views-grammar.js`, `course/views-vocabulary.js`, `course/views-practice.js`, `course/views-communication.js` — learning views.
- `course/navigation.js`, `course/template.html`, `course/base.css`, `course/theme.css` — course presentation and navigation.
- `scripts/build-course.py` and `scripts/build-course-lms.py` — course assembly/build scripts.
- `www/index.html` — bundled web build snapshot.
- `tests/` — application, engine, exercises, auth, SQL and navigation tests.

The expanded source also retains supporting project files, LMS/auth code, backend schema/migrations, Android shell, Flutter shell, workflow files and static assets. They remain in the source snapshot for completeness and context; their presence does not mean they should be copied into Deutsch Guide or applied to its Supabase project.

## Snapshot differences and preservation rules

The two ZIPs share many paths but are not byte-for-byte identical project snapshots. The expanded ZIP includes 45 paths not present in the earlier ZIP and has changed versions of some overlapping project/build/test files. Both complete snapshots are preserved separately. Do not treat one as an automatic replacement for the other.

The RAR contains a subset of paths also listed in the expanded ZIP (47 files; matching path and size inventory). The original RAR is kept intact for provenance.

## Safe future-use guidance

1. Treat this archive as the source-of-reference library for future German educational-content work.
2. Preserve each record's source level and source location. Do not promote B1 material to A2 or A1 without review.
3. When incorporating any data into Deutsch Guide, first compare it with the app's existing canonical vocabulary, curriculum, exercise and NLP data to avoid duplicates and regressions.
4. Do not copy the reference application's auth/LMS/backend migrations into Deutsch Guide automatically. Review and design any required platform behavior separately.
5. Keep the current Deutsch Guide requirements: English learner-facing explanations, German as the target language, offline-first learning, and preservation of existing A1 lessons and NLP behavior.
6. The material is preserved as supplied. This pack does not certify its grammar, CEFR placement, spelling, completeness, licensing or suitability for direct publication.

## File integrity

`02_REFERENCE_INDEX/SHA256SUMS.txt` provides checksums for the original uploaded archives and every extracted ZIP snapshot file. `02_REFERENCE_INDEX/FILE_MANIFEST.csv` records the source archive, original path, packed path, byte size and SHA-256 hash.
