# OpenAI summarization setup

NoteAI reads the OpenAI API key from a compile-time Dart define. The key is not stored in the source code.

```powershell
flutter pub get
flutter run -d chrome --dart-define=OPENAI_API_KEY=your_api_key_here
```

Chrome may block a direct browser request to OpenAI. For reliable API testing,
run the app on an Android device. Chrome requires a backend proxy; configure it
with `OPENAI_ENDPOINT`:

```powershell
flutter run -d chrome `
  --dart-define=OPENAI_API_KEY=your_api_key_here `
  --dart-define=OPENAI_ENDPOINT=https://your-backend.example.com/v1/responses
```

For a local presentation without Android SDK, this project includes a small
localhost proxy. Open a second PowerShell window and run:

```powershell
$env:OPENAI_API_KEY = "your_api_key_here"
dart run tool/openai_proxy.dart
```

Keep that window open. In the project window, run:

```powershell
flutter run -d chrome `
  --dart-define=OPENAI_ENDPOINT=http://127.0.0.1:8787/v1/responses
```

The proxy is bound to localhost only and keeps the key out of the web build.

The model defaults to `gpt-6-luna`. It can be changed without editing Dart code:

```powershell
flutter run -d chrome --dart-define=OPENAI_API_KEY=your_api_key_here --dart-define=OPENAI_MODEL=gpt-6-luna
```

Important: `--dart-define` is configuration, not secure key storage. A key included in a distributed APK or web build can be extracted. This direct client-side integration is suitable for a university prototype only. A production app should call OpenAI through a server that keeps the API key private.
