# OpenAI summarization setup

NoteAI reads the OpenAI API key from a compile-time Dart define. The key is not stored in the source code.

```powershell
flutter pub get
flutter run -d chrome --dart-define=OPENAI_API_KEY=your_api_key_here
```

The model defaults to `gpt-6-luna`. It can be changed without editing Dart code:

```powershell
flutter run -d chrome --dart-define=OPENAI_API_KEY=your_api_key_here --dart-define=OPENAI_MODEL=gpt-6-luna
```

Important: `--dart-define` is configuration, not secure key storage. A key included in a distributed APK or web build can be extracted. This direct client-side integration is suitable for a university prototype only. A production app should call OpenAI through a server that keeps the API key private.
