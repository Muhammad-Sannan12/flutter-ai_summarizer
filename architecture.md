# Architecture (`ai_summarizer`)

> **Current State Notice:** This repository is currently at its initial Flutter project baseline (`Initial Flutter project`). It contains the default Flutter counter template (`MyApp` / `MyHomePage`) and does **not** yet contain any AI summarization features, API integrations, or domain models. This document describes how the existing codebase actually works today and notes what layers remain to be built.

## 1. Tech Stack & Dependencies

Defined in `pubspec.yaml` and resolved in `pubspec.lock`:

- **App Package:** `ai_summarizer` (`version: 1.0.0+1`, `publish_to: 'none'`)
- **Dart SDK:** `^3.14.0` (`>=3.14.0 <4.0.0` in `pubspec.lock`)
- **Flutter SDK:** `>=3.47.0` (`stable` channel, revision `ab2912035e160d9cad6306df307576da6128ebdb` in `.metadata`)
- **Runtime Dependencies:**
  - `flutter` (SDK)
  - `material_ui: ^1.1.0` (locked at `1.12.0`; provides Material UI widgets/APIs used in `lib/main.dart`)
  - `cupertino_icons: ^1.0.8` (locked at `1.0.9`)
- **Dev Dependencies:**
  - `flutter_test` (SDK)
  - `flutter_lints: ^6.0.0` (enforced via `analysis_options.yaml`)

## 2. Project Structure

```text
flutter-ai_summarizer/
├── lib/
│   └── main.dart              # Application entry point, root widget, and counter screen
├── test/
│   └── widget_test.dart       # Widget smoke test for the counter flow
├── android/                   # Android platform runner
├── ios/                       # iOS platform runner
├── web/                       # Web platform runner
├── windows/                   # Windows desktop runner
├── macos/                     # macOS desktop runner
├── linux/                     # Linux desktop runner
├── pubspec.yaml               # Package metadata, SDK constraints, and dependencies
├── pubspec.lock               # Resolved dependency versions
├── analysis_options.yaml      # Linter rules (package:flutter_lints/flutter.yaml)
└── README.md                  # Default Flutter starter README
```

## 3. Application Architecture & Execution Flow

Currently, the entire runtime architecture lives in `lib/main.dart` as a single-screen widget hierarchy:

1. **Entry Point (`main`):**
   - Calls `runApp(const MyApp())` to mount the root widget.
2. **Application Root (`MyApp extends StatelessWidget`):**
   - Builds a `MaterialApp` titled `'Flutter Demo'`.
   - Configures the global `ThemeData` with a seed-based `ColorScheme` (`Colors.deepPurple`).
   - Sets `home` to `const MyHomePage(title: 'Flutter Demo Home Page')`.
3. **Home Screen (`MyHomePage extends StatefulWidget`):**
   - Accepts `final String title`.
   - Creates `_MyHomePageState` to hold mutable UI state.
4. **State & Build Cycle (`_MyHomePageState extends State<MyHomePage>`):**
   - Holds `int _counter = 0`.
   - `_incrementCounter()` calls `setState(() { _counter++; })`, marking the `State` dirty so Flutter re-runs `build(BuildContext context)` and updates the counter text on screen.

```text
main()
 └── MyApp (StatelessWidget)
      └── MaterialApp (ThemeData + home)
           └── MyHomePage (StatefulWidget)
                └── _MyHomePageState (_counter state + setState)
                     └── Scaffold (AppBar, Body Column, FloatingActionButton)
```

## 4. State Management & Data Flow

- **State Management:** Ephemeral local widget state (`StatefulWidget` + `setState`) inside `_MyHomePageState`. No external state management package (e.g., Provider, Riverpod, Bloc) is installed or used.
- **Data Flow:** Unidirectional within a single screen:
  1. User taps `FloatingActionButton`.
  2. `onPressed` invokes `_incrementCounter`.
  3. `setState` increments `_counter` and schedules a widget rebuild.
  4. `Text('$_counter')` renders the updated value.
- **Networking / Persistence / AI Services:** None implemented yet.

## 5. Testing & Static Analysis

- **Widget Test (`test/widget_test.dart`):**
  - Runs `'Counter increments smoke test'` using `flutter_test`.
  - Pumps `MyApp`, asserts `'0'` is shown and `'1'` is absent, taps `Icons.add`, calls `tester.pump()`, and asserts `'1'` is shown.
- **Static Analysis (`analysis_options.yaml`):**
  - Includes `package:flutter_lints/flutter.yaml`.
  - Excludes `build/**` and platform runner directories (`android/**`, `ios/**`, `web/**`, `windows/**`, `macos/**`, `linux/**`).

## 6. Architectural Gaps for Future AI Summarizer Work

To evolve this template into the intended **AI Summarizer** application, the following architectural components are not yet present and will need to be designed and added:

- **Feature / Presentation Layer:** Screens and widgets for text/document/URL input, summary options (length/format), result display, loading/error states, and history.
- **State Management:** Application-level state handling for async summarization requests, loading/error transitions, and saved summaries.
- **Service / Data Layer:** HTTP/SDK client for the chosen AI/LLM provider, input extraction (if supporting URLs or files), and local persistence/caching if history is required.
- **Configuration & Secrets:** Environment/API key management outside source control.
