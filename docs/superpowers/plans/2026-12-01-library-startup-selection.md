# Library Startup and Selection Stability Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking. Preserve the requested AGY delegation method for bounded execution and Codex verification.

**Goal:** Open Library with fewer sequential network waits and preserve chapter/migration list position during selection.

**Architecture:** Adapt three pinned upstream commits onto the personal fork, without merging upstream. Reuse existing providers and keep the desktop toolbar wrapper stable. Finish and verify Library startup before selection stability.

**Tech Stack:** Existing Flutter SDK, Dart, hooks_riverpod, flutter_test, and custom Linux native runtime.

**Spec:** [Approved design](../specs/2026-12-01-library-startup-selection-design.md). Implementation authorized on 2026-12-01: "proceed to implementation".

## Global Constraints

- Baseline `main`: `dff6d1b2fc51b29059711a2feeef143dc999c85a`; recheck HEAD and local changes before execution.
- Low-refresh scrolling is already fixed. Preserve native high refresh, mouse/touchpad behavior, cover optimizations, fast close and disabled desktop pull-to-refresh.
- Preserve Library/category title counts and Updates unread-chapter counts, refresh controls, read-state reconciliation and position.
- No reader source/settings, engine, server, dependencies, logging or upstream-update-check changes. No PRs.
- Use individual upstream patches as references; preserve local edits and local test fixtures. Never replace whole files with upstream versions.
- The user approved implementation, candidate builds and verified installation. Existing permission to push verified work to `Y-astro/Suwayomi-Tsumiru` applies.

## Review Focus

1. Pending default-category lookup: online categories start once; offline cached reads avoid unnecessary network work. Task 1.
2. Failed request or provider disposal: retain normal error/fallback behavior without uncaught asynchronous failures or duplicate requests. Task 1.
3. Selection entered and cleared after scrolling: preserve scrollable identity and offset on both affected screens. Task 2.
4. Narrow, wide and merged-bar-disabled layouts: selection actions remain usable without overflow or remount regressions. Task 2.
5. Existing desktop behavior: native runtime, counts, Updates position and no overscroll refresh survive integration. Final acceptance.

## Execution preflight

- [ ] Recheck git status, launcher target and the current installed native-runtime hashes before editing. Preserve unrelated local changes if the baseline moved.
- [ ] Resolve the existing Flutter SDK used for the installed build; run `flutter --version`. Do not install or upgrade an SDK or dependencies. Use the existing ignored audit repository for pinned upstream source if still available.

## Task 1: Start independent Library requests together

**Files:**
- Modify `lib/src/features/library/presentation/library/library_screen.dart`.
- Modify `lib/src/features/library/presentation/category/controller/edit_category_controller.dart`.
- Modify `test/src/features/library/presentation/library/library_screen_desktop_test.dart`.
- Create `test/src/features/library/category_controller_parallel_test.dart` from the upstream test, adapted to local fixtures.

**Interfaces:** Keep `LibraryScreen.build(BuildContext context, WidgetRef ref)` and `CategoryController.build(): Future<List<CategoryDto>?>` unchanged. Consume `libraryMangaListProvider`, `defaultCategoryIdProvider.future`, and `CategoryRepository.getCategoryList()` through existing interfaces.

- [ ] Add the upstream delayed-category widget test: mount real `LibraryScreen` while category providers remain loading; assert `libraryMangaListProvider` starts exactly once before categories resolve. Keep local `MainAppScrollScope` and category-count assertions.
- [ ] Add category-controller tests: an unresolved default ID does not block one online request; completing both futures returns the expected list without a second request. Prove offline-first cached fallback does not eagerly request categories. Prove an eager request failure reaches existing fallback/error handling, and disposal while pending causes no uncaught error.
- [ ] Run the two targeted test files before production edits. Confirm failures reflect sequential request ordering, rather than broken mocks.
- [ ] Adapt #775 and #772 only. Add `ref.listen(libraryMangaListProvider, (_, _) {})` in the screen. Start a nullable eager category future only when online; attach its error observer, await the default ID, and reuse that future inside the existing fallback callback. Keep offline reads lazy. Do not import unrelated context hunks from the upstream screen.
- [ ] Run `flutter test test/src/features/library/category_controller_parallel_test.dart test/src/features/library/presentation/library/library_screen_desktop_test.dart`. All tests must pass, including local touchpad/tab and count tests.
- [ ] Review the diff and commit only Task 1 files, retaining upstream author attribution where practical and both full source SHAs in the commit body. Suggested subject: `perf: start library requests concurrently`.

## Task 2: Keep selection changes from recreating lists

**Files:**
- Modify `lib/src/widgets/desktop/desktop_top_bar.dart`.
- Modify `lib/src/features/manga_book/presentation/manga_details/manga_details_screen.dart`.
- Modify `lib/src/features/migration/presentation/screens/migration_source_picker_screen.dart`.
- Modify `test/src/features/manga_book/presentation/manga_details/desktop_chapter_list_test.dart`.
- Modify `test/src/features/migration/migration_screens_mount_test.dart`.
- Modify `test/src/widgets/shell/desktop_top_bar_test.dart` for the helper contract if not covered by screen tests.

**Interfaces:** Extend `titleTopBarSlot` with optional `Object slotKey = 'default'`, forwarding it to `TopBarSlot`. Existing callers remain valid. Both screens use the same helper in selected and unselected states, supplying selection/default keys and the appropriate toolbar contents.

- [ ] Extend existing screen fixtures with enough rows to scroll. At a width where the merged bar is active and chapter layout is single-column, scroll to a nonzero offset. Enter selection by input and clear it through the actual toolbar. Assert the same `ScrollableState` remains mounted, offset changes by no more than one logical pixel, and selected-count/actions are correct. Repeat on the real `MigrationSourceMangaScreen` with fake repository data.
- [ ] Cover wide/two-column and merged-bar-disabled layouts with selection/clear interaction. Assert expected toolbar/actions and no framework exceptions or overflow. Resize once while selecting to exercise the layout boundary; exact offset across a layout change is not required.
- [ ] Run the affected tests before production edits. Confirm the selection regression fails because the list remounts or its offset resets.
- [ ] Adapt #767: forward the new helper parameter and remove the alternate bare `TopBarSlot` branches. Keep selection contents conditional within the stable helper call. Do not change the scroll controller, physics, reader or read-state code.
- [ ] Run `flutter test test/src/features/manga_book/presentation/manga_details/desktop_chapter_list_test.dart test/src/features/migration/migration_screens_mount_test.dart test/src/widgets/shell/desktop_top_bar_test.dart`.
- [ ] Review the diff and commit only Task 2 files, recording full source SHA `557fded819e2d7a127a7a87b447cc679920b068f` and upstream attribution. Suggested subject: `fix: retain list position when selection changes`.

## Final acceptance and delivery during authorized execution

- [ ] Run both tasks' test commands, then existing `test/widgets/main_app_scroll_scope_test.dart`, `test/widgets/app_refresh_indicator_test.dart`, `test/src/features/manga_book/updates/updates_page_window_test.dart`, and `test/src/features/manga_book/updates/updates_toolbar_test.dart`. Avoid repeating passing checks unless code changes.
- [ ] Run `flutter analyze` on the changed production/test paths and `git diff --check`. Preserve untouched formatting and fixtures. Confirm reader/native/server paths have no diff.
- [ ] Build the app once with the existing native runtime: `TSUMIRU_NATIVE_ENGINE_DIR="$PWD/build/linux_native/release" flutter build linux --release`. Compare bundled native engine/host/GTK hashes against the current installed baseline. Do not rebuild the native engine.
- [ ] Launch the candidate in the established isolated DBus/XDG profile. Exercise Library opening, delayed requests with test fixtures, chapter and migration selection/clear, narrow/wide layouts, Library/Updates/History scrolling and normal close. Record tests separately from live observations. Do not force-close the user's app or mutate live reading progress for a smoke test.
- [ ] On acceptance, install a new version beside the current one and preserve the GPU wrapper and log directory. Keep the previous version for rollback. Repoint the launcher only after candidate checks pass; confirm its resolved target. Physical scrolling feel requires user validation; do not claim it from widget tests.
- [ ] Push reviewed commits to the personal fork without a PR, verifying the remote SHA. Report exact commits, checks, install target and any unverified physical-input behavior. If a regression appears, retain the current launcher and report the failing acceptance condition instead of deploying.

## Planning self-review

The two requested outcomes map to Tasks 1 and 2. No public provider signatures or generated files change. All five review conditions have test or integration checks assigned. Deferred #777/#788 mirroring, cover decoding, networking and other upstream changes are explicitly excluded. Plan creation made no product changes. Execute the approved steps and record results in the task ledger.
