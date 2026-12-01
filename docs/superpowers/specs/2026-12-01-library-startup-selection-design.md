# Library startup and selection stability: approved design

Status: approved by the user on 2026-12-01: "proceed to implementation".

## Intent

Import two focused upstream improvements into the personal Linux fork: start Library's independent requests together, and retain chapter/migration list position when selection changes. Low-refresh scrolling is already fixed. Neither change is a scrolling-performance repair.

Baseline: clean `main` at `dff6d1b2fc51b29059711a2feeef143dc999c85a`. The desktop launcher points to the matching installed version through `tsumiru-gpu-compat`.

## Approaches

- **Recommended: adapt the three reviewed upstream commits individually.** Keep local scrolling, counts, refresh controls and existing tests. Record upstream authorship/provenance in each resulting commit.
- **Reimplement independently:** same small changes, but loses the direct relationship to reviewed upstream fixes without adding user value.
- **Merge upstream wholesale:** includes unrelated reader, networking and update-check changes. Outside the requested scope.

The user approved the recommended selective-import approach by requesting implementation of the plan.

## Behavior

1. Library starts its title-list provider when the screen mounts, before categories finish loading. Category requests start alongside the default-category lookup when online. Reuse the same request; offline-first behavior remains lazy. Request failures still reach the existing error/fallback path.
2. With the merged desktop top bar and a single-column chapter list, entering or clearing selection retains the scrollable element and offset. Migration source-title selection does the same. Selection actions and toolbar contents continue to work in other layouts.

## Scope and constraints

- Import only #775 (`85fbbe6cb0e4eec4a0cfb5ebc1bdfccf06321e61`), #772 (`b496ad2df067d712fe80d822d67ecbead018a9d6`), and #767 (`557fded819e2d7a127a7a87b447cc679920b068f`).
- Preserve native high refresh, smooth mouse/touchpad behavior, optimized cover grids, fast close, and disabled desktop pull-to-refresh.
- Preserve Library/category title counts, Updates unread-chapter counts, and Updates read-state/position behavior.
- Do not edit reader source/settings, native engine, server, dependency versions, update checks, logging or unrelated UI.
- Reuse current Flutter/Riverpod patterns. No new dependencies or generated-provider changes are needed.
- Implement Library startup first, then selection stability, as independently reviewable commits. No PRs.

## Acceptance

Delayed-category tests demonstrate title fetching starts before categories resolve. Delayed-default-category tests demonstrate one concurrent category request, retained offline fallback, and visible errors. Input-driven widget tests on the actual chapter and migration screens prove nonzero scroll offset and scrollable identity survive selection and clearing. Existing desktop scrolling, counts, Updates and responsive-layout checks remain green.

An isolated app build must retain the installed native engine/host/GTK files and GPU wrapper. Use the existing native runtime; rebuilding the engine is outside scope. Verify startup, selection, scrolling and close in the isolated app before replacing the launcher during authorized execution. Synthetic tests do not establish physical touchpad feel or display refresh rate.
