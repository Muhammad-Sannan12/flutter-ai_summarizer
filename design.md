# Design (`ai_summarizer`)

> **Current State Notice:** This repository is currently at its initial Flutter project baseline (`Initial Flutter project`). The UI and visual design documented below reflect what is actually implemented in `lib/main.dart` and `pubspec.yaml` today (the default Flutter counter screen using `material_ui`). No AI Summarizer screens, components, or custom assets exist yet.

## 1. UI Framework & Visual System

- **UI Toolkit:** `package:material_ui/material_ui.dart` (`material_ui: ^1.1.0` in `pubspec.yaml`, locked at `1.12.0`).
- **Icons:** Material Design icons (`uses-material-design: true` in `pubspec.yaml`) plus `cupertino_icons: ^1.0.8` dependency.
- **Assets & Fonts:** No custom image assets or custom font families are configured in `pubspec.yaml`.

## 2. Theme & Color Scheme

Configured on `MaterialApp.theme` in `lib/main.dart`:

- **Color Scheme:** `ColorScheme.fromSeed(seedColor: Colors.deepPurple)` (written with Dart shorthand `.fromSeed(seedColor: Colors.deepPurple)`).
- **AppBar Surface:** `Theme.of(context).colorScheme.inversePrimary`.
- **Typography:** Uses the default `ThemeData` text theme; the counter value explicitly uses `Theme.of(context).textTheme.headlineMedium`.

## 3. Screen & Widget Layout

There is currently one screen, `MyHomePage`, rendered as the `home` of `MaterialApp`:

- **`Scaffold`:**
  - **`appBar` (`AppBar`):**
    - `backgroundColor`: `colorScheme.inversePrimary`
    - `title`: `Text(widget.title)` (displays `'Flutter Demo Home Page'`)
  - **`body` (`Center` -> `Column`):**
    - `Column` uses `mainAxisAlignment: .center` to vertically center its children.
    - Child 1: `const Text('You have pushed the button this many times:')`
    - Child 2: `Text('$_counter', style: Theme.of(context).textTheme.headlineMedium)`
  - **`floatingActionButton` (`FloatingActionButton`):**
    - `onPressed`: `_incrementCounter`
    - `tooltip`: `'Increment'`
    - `child`: `const Icon(Icons.add)`

```text
+---------------------------------------+
| [AppBar: inversePrimary]              |
| Flutter Demo Home Page                |
+---------------------------------------+
|                                       |
|                                       |
|  You have pushed the button this      |
|           many times:                 |
|                0                      |
|                                       |
|                                       |
|                                 (+)   |
+---------------------------------------+
```

## 4. Interaction Behavior

- **Primary Action:** Tapping the floating `+` button (`Icons.add`) triggers `_incrementCounter()`, incrementing `_counter` by `1` and immediately updating the displayed number via `setState`.
- **Accessibility:** The `FloatingActionButton` sets `tooltip: 'Increment'`.
- **Navigation / Multi-Screen Flow:** None implemented; single-screen layout only.
- **Async States (Loading / Empty / Error):** Not implemented yet.

## 5. Multi-Platform Targets

The project includes generated runner folders for all six Flutter targets (`android/`, `ios/`, `web/`, `windows/`, `macos/`, `linux/`), though no responsive breakpoints or platform-adaptive layouts are implemented in `lib/main.dart` yet.

## 6. Design Gaps for Future AI Summarizer Work

When designing the actual **AI Summarizer** experience on top of this starter project, the following UI/UX elements will need to be defined:

- **Brand & Theme:** App title (`'AI Summarizer'`), light/dark theme support, and custom color/typography tokens.
- **Core Views:** Input view (paste text, URL, or file picker), summary output view (bullet points, TL;DR, copy/share actions), and optional history/settings screens.
- **Feedback States:** Loading/streaming indicators during summarization, validation for empty input, and user-friendly error banners/dialogs.
- **Responsive Layout:** Adapting layouts across mobile (`android/`, `ios/`) and desktop/web (`windows/`, `macos/`, `linux/`, `web/`).
