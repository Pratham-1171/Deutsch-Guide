# Vocabulary Schema v2 and ID Policy (Phase 2, Chunk 1)

**Status:** Proposal with recommended defaults for owner approval. The recommendations in section 13 are not approved policy until the owner confirms or edits them. Nothing here changes `a1_vocabulary.json`, the vocabulary repository or SRS.
**Plan:** [PHASE_2_VOCABULARY_SOURCE_PLAN.md](PHASE_2_VOCABULARY_SOURCE_PLAN.md) · **Baseline:** [PHASE_2_BASELINE.md](PHASE_2_BASELINE.md)
**Executable rules:** `test/support/vocabulary_schema.dart`, proved by `test/data/vocabulary_schema_test.dart` and `test/fixtures/vocabulary_schema/`.

## 1. Two artifacts, kept apart

| Artifact | Audience | Holds | Shipped in the app |
|---|---|---|---|
| Learner catalog (`assets/learning_content/…`) | App, SRS, NLP | Learner-facing fields only | Yes |
| Source manifest (a data file under `docs/`, not an asset) | Editors, reviewers | Provenance, source level, review decision | No |

Editorial notes never go in `meaningEn`, `exampleDe` or `exampleEn`.

## 2. v1 contract — frozen

The current production record has exactly these ten fields: `id`, `lemma`, `partOfSpeech` (`noun`), `level`, `article`, `plural` (text or null), `meaningEn`, `topicId`, `exampleDe`, `exampleEn`. The repository requires `schemaVersion` 1 and rejects anything else.

The first reviewed noun slice (Chunk 3) must use **exactly this contract**: no extra fields, no sense suffixes. All 61 current records satisfy it (tested).

## 3. v2 noun record

v2 = v1 plus:

| Field | Required | Values / rule |
|---|---|---|
| `numberBehavior` | Yes | `countable` (plural required), `singular_only` (plural null), `plural_only` (plural required, article `die`) |
| `senseGloss` | Only for sense IDs | Short English disambiguator, e.g. `lake` |

v2 needs a new `schemaVersion` and a repository adapter. Existing v1 assets keep working unchanged.

## 4. ID policy

1. **Existing IDs are permanent.** Never rename one, whatever its spelling, meaning or level. `noun.family` is the single legacy ID not derived from its lemma; it stays.
2. **New ID = `noun.` + slug of the German lemma.** Lowercase; `ä`→`ae`, `ö`→`oe`, `ü`→`ue`, `ß`→`ss`; spaces and hyphens → `-`; any other character means the lemma needs a manual decision (not guessed).
3. **Independent of CEFR level, topic, article and meaning.**
4. **Different lemmas that share a slug** (e.g. `Käse` / `Kaese`) are a collision. It is reported and resolved by review, never by silently merging or appending a number.
5. **Umlaut and ß spellings are not merged automatically.** `Straße` and `Strasse` are separate candidates until reviewed.
6. Other parts of speech get their own namespace (`verb.`, `adj.`, `phrase.` — reserved) and need their own schema first.

## 5. Lemma normalization

- Singular nominative, no article, no surrounding whitespace.
- Capitalised first letter (German nouns). Exceptions such as loanword brand forms need an allowlist decision.
- Composed Unicode only; decomposed combining marks are rejected. (Full NFC normalization is not available in plain Dart; the rule rejects the problem rather than converting it.)
- Matching for duplicates uses the exact text plus part of speech, case-insensitively. No fuzzy matching.

## 6. Homonyms and senses

- Records sharing a lemma must have distinct meanings; two identical meanings are a duplicate, not two senses.
- Exactly one record is the **primary** and keeps the bare ID (`noun.see`). Every other sense gets `noun.<slug>.<gloss>` plus a `senseGloss` (`noun.see.sea`). Order does not decide the suffix; the gloss does.
- Sense records are v2 only.

## 7. Part of speech

Only `noun` is supported now. `verb`, `adjective`, `adverb`, `phrase` and others are reserved and rejected by the validator until a dedicated schema (conjugation, separability, Perfekt auxiliary, etc.) is approved. Do not stretch the noun record to fit them.

## 8. CEFR level evidence

- `level` in the catalog is the **reviewed app level**.
- The **source level** (`A1`, `A2`, `B1` or `unlabeled`) is stored per source in the manifest and is evidence only.
- An approved manifest row needs `reviewedLevel` and at least one `levelEvidence` value: `source_label`, `curriculum_use`, `frequency_list` or `editorial_judgement`. A B1 source label with a reviewed A1 level is allowed and must be visible, not overwritten.
- One catalog file holds one level.

## 9. Topic identifiers

Lowercase words joined by `_` (`family_people`, `food_drink`, `home`, `places_transport`, `time_calendar`, `school_learning`, `personal_information` are in use). Topic IDs are permanent once released. Mapping archive topics to these is part of Chunk 2.

## 10. Source manifest row

| Field | Rule |
|---|---|
| `recordId` | Catalog ID |
| `decision` | `approved`, `rejected`, `deferred`, `needs_review` |
| `reviewedLevel` | CEFR level or null (required when approved) |
| `levelEvidence` | Required, non-empty, when approved |
| `reviewer`, `reviewedAt` | Required when approved |
| `sources[]` | At least one: `archive`, relative `path` (no `/`, `..`, `\`), `key`, `sourceLevel`, `sha256` (64 lowercase hex) |
| `note` | Optional editorial note |

Rejected and deferred rows keep their sources, so a decision is never lost.

## 11. Field map: current app asset → canonical

| Current field | Canonical | Notes |
|---|---|---|
| `id`, `lemma`, `level`, `article`, `plural`, `meaningEn`, `topicId`, `exampleDe`, `exampleEn` | Same name | Unchanged |
| `partOfSpeech` | `partOfSpeech` | `noun` only |
| — | `numberBehavior` | v2 only; derived by review, not guessed |
| — | `senseGloss` | v2 only |
| Catalog `contentVersion`, `schemaVersion`, `level` | Same | `schemaVersion` 2 needs adapter |

**Source archives:** the field map for `vocabulary-data.js`, `word-reference-data.js` and `phrase-reference-data.js` **cannot be completed** until the original archives are supplied and verified (see the baseline). Until then no source field is assumed, and every source field is "unmapped — pending".

## 12. When a v2 asset or adapter is required

Any of: a non-noun record, a sense/homonym record, a plural-only or singular-only noun that must be tagged, more than one valid article, a record with two levels. Otherwise stay on v1.

## 13. Unresolved decisions (not guessed)

1. **Plural for mass nouns.** The foundation says null; nine current records store the lemma as the plural (`Onkel`, `Zimmer`, `Fenster`, `Schlüssel`, `Käse`, `Reis`, `Wasser`, `Frühstück`, `Lehrer`). Some are valid zero-plural nouns, some may be mass nouns. Needs an editorial rule; existing records are not changed.
2. **Sense suffix style:** gloss slug (proposed) vs numbers.
3. **Variable articles** (e.g. `der`/`das` for one word): needs a field or exclusion.
4. **Capitalisation exceptions** for loanwords.
5. **Plural-only nouns at A1** (`Eltern`, `Leute`): allowed or deferred.
6. **Topic taxonomy** beyond the seven in use.
7. **Source field mapping** for all three archive data files.

### Recommended defaults for owner approval (not yet adopted)

| Decision | Recommendation for the first reviewed A1 noun slice | Boundary |
|---|---|---|
| 1. Mass nouns and plural | Use `plural: null` when the intended learner sense is uncountable and has no normal A1 plural. Keep `plural: lemma` only for count nouns with a genuine zero-marked plural (for example, `das Fenster → Fenster`). | Do not rewrite the existing 61 records. Review each candidate and meaning individually; do not infer a plural from spelling. |
| 2. Sense suffixes | Use the proposed concise English gloss slug: bare `noun.<lemma>` for the primary sense, then `noun.<lemma>.<sense-gloss>` with `senseGloss` for additional senses. | Stable suffixes must not depend on import order. A slug collision requires manual resolution, never automatic numbering. |
| 3. Variable articles | Exclude a lemma with genuinely variable articles from the v1 A1 noun slice unless the intended sense/region is authoritatively narrowed to one article. | Do not squeeze multiple articles into the single `article` field. Consider a dedicated v2 representation only in a separately approved design. |
| 4. Capitalisation exceptions | Retain standard German noun capitalisation. Preserve source spelling in provenance; allow a non-standard form only through a small, explicit, evidence-backed exception list. | No automatic lowercasing, title-casing or spelling normalization of source lemmas. |
| 5. Plural-only A1 nouns | Defer `Eltern`, `Leute` and similar plural-only entries from the first slice. | The current v1 contract models a singular lemma; do not invent a singular form. Revisit with an approved v2 number-behavior model. |
| 6. Topic taxonomy | Reuse the existing seven permanent topic IDs wherever they fit. Add a new topic only when no existing topic is accurate and the owner approves the permanent snake_case ID. | Do not create near-duplicate topic IDs to mirror every source topic label. Preserve the original source topic in provenance. |
| 7. Source field mapping | Map only the verified `course/vocabulary-data.js` fields for the first slice: source key, article marker, lemma, English gloss, source topic and source CEFR label. | Keep `word-reference-data.js`, `phrase-reference-data.js`, the RAR contents and unverified PDFs unmapped/out of scope until their exact files and provenance are verified. Do not infer POS, plural, examples or pronunciation from unrelated fields. |

These recommendations narrow the first slice without changing the frozen v1 contract or existing records. Owner approval is still required before Chunk 3. The reference-only dictionary already merged in PR #35 is a separate artifact and does not approve these learner-catalog decisions.

## 14. What is testable now

| Rule | Test |
|---|---|
| Production catalog satisfies v1 and the ID policy | `vocabulary_schema_test.dart` |
| Only `noun.family` breaks lemma-derived IDs | same |
| 29 record cases, 8 catalog cases, 14 provenance cases, 15 slug cases | fixtures |
| Baseline records unchanged | `phase2_baseline_test.dart` |

## 15. Separate reference-only vocabulary payload (not learner schema v2)

The owner-approved `/dictionary` reference payload is a different artifact. It is not a v2 learner catalogue, not eligible for SRS and not a source of inferred learner fields.

### Expanded entry contract

| Field | Type | Meaning |
|---|---|---|
| `sourceKey` | integer | Original unique key from `course/vocabulary-data.js`; retained for traceability, not used as a learner/SRS ID |
| `article` | `der` / `die` / `das` / null | Source article marker; source `-` is represented by null |
| `lemma` | string | German source text, retained exactly |
| `meaningEn` | string | English source gloss, retained exactly |
| `topic` | topic object | Topic name and `sourceLevel` from the source module |

Each topic has `name` and `sourceLevel` (`A1`, `A2` or `B1`). The compact JSON representation stores topics as `[name, sourceLevel]` and entries as `[sourceKey, article|null, lemma, meaningEn, topicIndex]`; the Dart repository expands these into typed read-only objects.

### Required safeguards

- Root payload must set `schemaVersion: 1` and `referenceOnly: true`.
- Declared topic and record counts must equal parsed counts; source keys must be unique; topic indices and article values must be valid.
- Preserve all original source fields; do not create POS, plural, example, reviewed CEFR, stable learner ID or SRS fields.
- Keep this asset and `ReferenceVocabularyRepository` separate from `VocabularyRepository`, `a1_vocabulary.json`, the curriculum and NLP lexicon.
- The `/dictionary` screen filters/searches only; it does not edit records or persist review state.
- The source CEFR is displayed explicitly as a source label. An article-bearing row is not a substitute for POS review.
- Integrity metadata is in `assets/learning_content/v1/reference_vocabulary_v1.manifest.json`; the concatenated base64 is split across eleven assets so the runtime can decode gzip JSON using `dart:convert`.

This reference contract is intentionally lossy only in representation (compact arrays); it retains the source meaning/topic/level/article/key data. Any future promotion to the curated A1 catalog must be a separate reviewed transformation with complete plural/POS/example/provenance validation and A1 baseline tests.
