---
name: package-done
description: Checks that a change to a Fabrik package is ready to call done, using the four steps in AGENTS.md (analyze, tests, CHANGELOG and version, README and website page). Use before saying a package change is finished.
argument-hint: "[package name, e.g. fabrik_forms]"
---

# Package done check

Check whether the change to one Fabrik package meets the "Before calling a
change done" list in `AGENTS.md`. This skill reports. It does not publish,
commit or bump versions on its own. Fix a failing step only if the user asks.

## 1. Pick the package

- If `$ARGUMENTS` names a package, use `packages/$ARGUMENTS`.
- Otherwise find the packages with changes:
  `git diff --name-only main...HEAD` plus `git status --short`, keeping paths
  under `packages/`. Check each one. If none changed, say so and stop.

## 2. Analyze and test

From the package folder:

- `fabrik_result` is pure Dart: `dart pub get`, `dart analyze`, `dart test`.
- Every other package: `flutter pub get`, `flutter analyze`, `flutter test`.

Pass only if analyze reports no issues and every test passes. Then look at the
diff under `lib/`: new or changed behaviour needs a test under `test/` that
covers it. Name any change that has none.

## 3. CHANGELOG and version

- Read `version:` in `pubspec.yaml` and the first `## ` heading in
  `CHANGELOG.md`. They must match.
- That version must be newer than the one on `main`
  (`git show main:packages/<pkg>/pubspec.yaml`) when `lib/` changed.
- The CHANGELOG entry must describe the change in the diff.
- A breaking change to the public API needs a major version and a migration
  note in the CHANGELOG (AGENTS.md: no breaking changes without a major
  version).

## 4. Docs match the API

- List what the diff adds, renames or removes in the public API (exports from
  `lib/<pkg>.dart` and public members under `lib/src/`).
- Check each one against `packages/<pkg>/README.md` and
  `apps/website/src/content/docs/packages/<pkg>.mdx`. Both should show the new
  names and no removed ones.
- If the package's purpose changed, the short summary in
  `apps/website/astro.config.mjs` (starlight-llms-txt) needs the same change.

## 5. Package rules

- No `fabrik_*` package in `dependencies` of `pubspec.yaml`.
- `fabrik_result` has no Flutter import.
- New files import `package:flutter/widgets.dart`, not `material.dart`.
  Only `fabrik_theme` and `fabrik_snackbar` keep `material.dart`, each with
  `// ignore: deprecated_member_use`.

## Report

One line per step: pass or fail, and for a fail, what to change and in which
file. End with whether the package is ready. Never run `pub publish`.
