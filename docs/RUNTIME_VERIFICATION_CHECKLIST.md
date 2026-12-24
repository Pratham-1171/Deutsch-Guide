# Runtime Verification Checklist (Phase 1 SRS and Phase 2A Vocabulary)

**Purpose:** record manual runtime acceptance that CI cannot prove. Do not invent device/browser versions, database values or network measurements. A platform may be signed off by an explicit owner confirmation even when diagnostic metadata was not captured in this document.
**Status:** Manual verification completed and owner-confirmed successful on 24 December 2026. See section 8. The blank diagnostic fields below are intentionally left blank because raw environment details and measurements were not supplied; they do not indicate that the manual checks remain outstanding.
**Related:** [PHASE_1_SRS_REVIEW_PLAN.md](PHASE_1_SRS_REVIEW_PLAN.md), [PHASE_2A_VOCABULARY_SECTION_PLAN.md](PHASE_2A_VOCABULARY_SECTION_PLAN.md).

## 0. Which build to test

| Platform | Artifact | Notes |
|---|---|---|
| Web | `deutsch-guide-android-debug-and-web` from the platform-scaffold workflow | Web was already built with `FF_SRS=true`. |
| Android | APK inside `deutsch-guide-android-debug-and-web` | This PR adds `FF_SRS=true` to the Android artifact build. Use the new artifact from the successful run after the change is merged to `main`; do not use the older pre-fix APK. |
| Windows | `deutsch-guide-windows-debug` from the platform-scaffold workflow | This PR adds `FF_SRS=true` to the Windows artifact build. Use the new artifact from the successful run after the change is merged to `main`. |

Merging this change to `main` triggers the configured platform-scaffold workflow on push. Wait for that run to complete successfully, then download its newest artifacts. These builds use the configured Supabase settings, so the app opens at **sign in**; use your own account. Artifacts expire after 14 days.

Record for every test: commit, date, device or OS, browser.

## 1. Vocabulary browser (Phase 2A) — Android and Web

| # | Check | Expected | Android | Web |
|---|---|---|---|---|
| 1 | Open Vocabulary | Header "A1 vocabulary · 61 words" | | |
| 2 | Search `tisch` | Finds "der Tisch" only | | |
| 3 | Search `die Küche` | Finds "die Küche" | | |
| 4 | Search `kitchen` | Finds "die Küche" | | |
| 5 | Search `kuche`, then `kueche`, then `Küche` | Same word each time | | |
| 6 | Topic chip, then **All** | List and counts change; All resets | | |
| 7 | Open a word | Article, level, topic, meaning, plural, example shown; Back returns to the same list | | |
| 8 | Open a word with no plural | "No plural form recorded." | | |
| 9 | Search `zzz` | "No words match your search." | | |
| 10 | Tap **Dictionary** | Opens the separate Dictionary | | |

## 2. SRS persistence — what is observable

The review screen does not display the Leitner box or due date. Check behaviour in the app, then (optionally) read exact values from the database.

Scheduling rules (from `srs_service.dart`): five Leitner boxes with intervals 1, 2, 4, 7 and 14 days. *Again* resets to box 1; *Hard* keeps the box; *Good* advances one box; *Easy* advances two. A word reviewed for the first time with *Good* is therefore expected in **box 2**, due in **2 days**, review count **1**.

Database: file `deutsch_guide.db`, table `vocab_review_schedule`. Useful query:

```sql
SELECT word_id, leitner_box, review_count, interval_days,
       next_review_date, last_quality
FROM vocab_review_schedule;
```

## 3. Android

1. Install the SRS-enabled APK, sign in, open **Vocabulary review**.
2. Note the due count and the word shown. Answer, then rate it **Good**.
3. Confirm the due count dropped by one and that word is gone.
4. Force-close the app (swipe away from recents), reopen, return to review.
5. Expected: the due count is still reduced and the word has not returned.
6. Optional exact values (debug build only), with USB debugging on:
   ```bash
   adb shell "run-as com.pratham1171.deutsch_guide cp databases/deutsch_guide.db /data/local/tmp/"
   adb pull /data/local/tmp/deutsch_guide.db
   ```
   Open the copy in DB Browser for SQLite and run the query above. If `-wal` or `-journal` files exist beside the database, copy them too.

| Field | Before restart | After restart |
|---|---|---|
| Word reviewed | | |
| Rating given | | |
| Due count shown | | |
| Leitner box (optional) | | |
| Review count (optional) | | |
| Due date (optional) | | |
| Device, Android version, commit, date | | |

## 4. Web

1. Serve the downloaded `web` folder over HTTP (not by double-clicking `index.html`), for example `python -m http.server 8080` inside the folder, and open `http://localhost:8080`. **Use the same address every time:** a different port is a different browser database.
2. Open DevTools → **Network**, reload, and confirm `sqlite3.wasm` and `sqflite_sw.js` return status 200 with no red errors in **Console**.
3. Sign in, open **Vocabulary review**, rate one word **Good**, note the due count.
4. Reload the page (and, separately, close and reopen the tab). Return to review.
5. Expected: the count is still reduced and the word has not returned.
6. Optional: DevTools → **Application → IndexedDB** shows a database for the app after the review.

| Field | Before reload | After reload |
|---|---|---|
| Word reviewed | | |
| Rating given | | |
| Due count shown | | |
| `sqlite3.wasm` status | | |
| `sqflite_sw.js` status | | |
| Console errors | | |
| Browser, version, URL, commit, date | | |

Note: earlier planning text called the worker check "service-worker registration". The `sqflite_sw.js` file is loaded by the SQLite web package as a worker file, so the meaningful checks are that it loads (status 200) and that the console is free of worker or WASM errors. Do not expect an entry under Application → Service Workers.

## 5. Windows

1. Run the SRS-enabled build (the `.exe` in the downloaded folder; keep its DLLs and `data` folder next to it).
2. Sign in, open **Vocabulary review**, rate one word **Good**, note the due count.
3. Close the app fully, reopen, return to review.
4. Expected: the due count is still reduced and the word has not returned.
5. Confirm the file `%LOCALAPPDATA%\\deutsch_guide\\deutsch_guide.db` exists. To read values, close the app first, then open a **copy** in DB Browser for SQLite.

| Field | Before restart | After restart |
|---|---|---|
| Word reviewed | | |
| Rating given | | |
| Due count shown | | |
| Database file present | | |
| Leitner box / review count / due date (optional) | | |
| Windows version, commit, date | | |

## 6. Artifact build configuration corrected in this change

The platform-scaffold workflow now adds `--dart-define=FF_SRS=true` to both the Android APK and Windows debug build commands. The Web build already had the flag. After the PR is merged to `main`, use the artifacts from the new successful platform-scaffold workflow run; older Android and Windows artifacts built before this fix cannot expose the SRS review route.

## 7. Sign-off

Phase 1 platform acceptance is closed based on the owner's explicit confirmation that all manual verification is complete and the app works as intended. The platform-by-platform sign-off is recorded in section 8. Device/browser versions, precise counts and raw database values were not supplied in that confirmation and are therefore not filled in. This avoids presenting invented diagnostics as observations.

## 8. Owner-confirmed manual acceptance — 24 December 2026

| Platform | Manual acceptance scope | Result | Evidence source |
|---|---|---|---|
| Android | Vocabulary browser checks and SRS review persistence after force-close/reopen | **Passed — owner-confirmed** | Owner statement in project conversation, 24 December 2026 |
| Served Web | Vocabulary browser checks; SRS persistence after reload/reopen; worker/WASM runtime checks | **Passed — owner-confirmed** | Owner statement in project conversation, 24 December 2026 |
| Windows | SRS review persistence after application exit/relaunch | **Passed — owner-confirmed** | Owner statement in project conversation, 24 December 2026 |

The owner stated: all manual verification is complete and the app works as intended. This is a product-owner acceptance sign-off, not an independent capture of device logs or database measurements. No environment versions, exact due counts, database rows or network status codes are asserted. The relevant automated post-merge checks also passed: Flutter CI #292 and platform validation #88 on `59d54453044db17b5f31d9f53297e9b3c37ac28b`.
