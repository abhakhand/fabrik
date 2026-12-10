# Fabrik: notes for AI agents

Fabrik is a set of independent Flutter and Dart packages, published to pub.dev
under the `fabriktool.com` publisher, with a documentation site at
<https://www.fabriktool.com>.

If you are using Fabrik in an app rather than working on this repository, read
<https://www.fabriktool.com/llms.txt> or
<https://www.fabriktool.com/ai-assistants/> instead.

## Layout

```text
packages/         Published packages, one folder each
apps/website/     Documentation site (Astro + Starlight), deployed to fabriktool.com
fabrik/, bricks/  Old CLI and mason bricks. Not maintained; do not change them.
```

| Package | What it is | Depends on |
| --- | --- | --- |
| `fabrik_theme` | Semantic color and typography tokens as `ThemeExtension`s | Flutter |
| `fabrik_layout` | Width-based breakpoints, `context.layout`, opt-in text scaling | Flutter |
| `fabrik_forms` | Form state and validators outside widgets | Flutter |
| `fabrik_snackbar` | Overlay-based snackbars and toasts, no `Scaffold` needed | Flutter |
| `fabrik_utils` | DateTime and String extensions, debounce, throttle | Flutter, `intl` |
| `fabrik_result` | `Either`, `Option`, `Unit` | Nothing (pure Dart) |
| `fabrik_calendar` | Headless calendar: month grids, selection, builders | Flutter, `intl` |

## Rules

- **Packages never depend on each other.** Do not add a Fabrik package as a
  dependency of another one, even when it would save a few lines.
- **Keep packages small.** Add a feature only when it handles something apps
  usually get wrong (date maths, overlays, accessibility, validation edge
  cases). A helper anyone can write correctly in a minute does not belong here.
- **Errors name the fix.** Where the type system cannot catch a mistake, throw
  or log a message that says what to change, as `FabrikForm.get` and
  `context.colors` already do.
- **No breaking changes without a major version** and a migration note in the
  package's `CHANGELOG.md`.
- **`fabrik_result` stays pure Dart.** No Flutter imports.
- **Import `package:flutter/widgets.dart` unless Material is really needed.**
  Since Flutter 3.47, `package:flutter/material.dart` is deprecated in favour
  of the separate `material_ui` package. `fabrik_theme` and `fabrik_snackbar`
  still import it on purpose: `material_ui` needs Flutter 3.47 or newer, and
  its `ThemeData` is a different type from the one apps get from
  `flutter/material.dart`. Each such import carries
  `// ignore: deprecated_member_use` with a pointer here. Moving to
  `material_ui` is a planned major-version change; do not do it piecemeal.

## Working on a package

Each package is self-contained. From its folder:

```bash
flutter pub get
flutter analyze
flutter test
```

`fabrik_result` is pure Dart: use `dart pub get`, `dart analyze` and
`dart test`.

Before calling a change done:

1. `flutter analyze` (or `dart analyze`) reports no issues.
2. Tests pass, and new behaviour has a test.
3. `CHANGELOG.md` has an entry under the next version, and `pubspec.yaml` has
   that version.
4. The package `README.md` and its page in
   `apps/website/src/content/docs/packages/` match the new API.

Do not run `pub publish`. The maintainer publishes.

## Website

```bash
cd apps/website
npm install
npm run build
```

The build also generates `/llms.txt`, `/llms-full.txt` and `/llms-small.txt`
from the docs through the `starlight-llms-txt` plugin. Its short package summary
lives in `astro.config.mjs`; keep it in step when a package's purpose changes.
