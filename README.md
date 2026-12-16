# 📝 NoteAI – Flutter Smart Notes Summarizer

**NoteAI** is a Flutter-based mobile application designed to help students and users create, organize, and manage summaries of their notes easily. The application provides a modern interface where users can enter text, select a summary length, view generated summaries, and save them in their personal library.

The project focuses on making note management easier through a clean UI, simple navigation, and AI-powered summarization as a planned backend integration.

---

## 📱 Project Overview

- **Project Name:** NoteAI – Flutter Smart Notes Summarizer
- **Platform:** Android (Flutter-based)
- **Framework:** Flutter
- **Programming Language:** Dart
- **UI Design:** Material 3
- **Project Type:** University Group Project

---

## ✨ Key Features

- Modern and user-friendly interface.
- Splash screen and onboarding experience.
- Home dashboard for quick access to features.
- Create summaries from text input.
- Character count for entered text.
- Summary length options:
  - Short
  - Medium
  - Detailed
- Processing screen with loading animation.
- Summary result screen.
- Save summaries to the personal library.
- Copy summary text.
- Search saved summaries.
- Filter summaries by category.
- Mark summaries as favorites.
- Settings and user preferences.
- Empty states and error handling interfaces.

---

## 📲 12 Screens – Fully Implemented UI

The application includes the following 12 screens:

### 1. Onboarding Flow

| # | Screen | Description |
|---|---|---|
| 1 | Splash Screen | Displays the app branding when the application starts. |
| 2 | Onboarding | Three-page introduction explaining the app's features. |
| 3 | Home Dashboard | Main dashboard providing access to application features. |

### 2. Summary Creation

| # | Screen | Description |
|---|---|---|
| 4 | Create Summary | Allows users to enter text and choose a summary length. |
| 5 | Processing | Displays a processing animation while a summary is being prepared. |
| 6 | Summary Result | Displays the generated summary and available actions. |

### 3. Library & Management

| # | Screen | Description |
|---|---|---|
| 7 | My Library | Displays saved summaries. |
| 8 | Settings | Provides application preferences and settings. |
| 9 | Save Confirmation | Confirms that a summary has been saved. |
| 10 | Empty Library | Displays when the user has no saved summaries. |
| 11 | No Search Results | Displays when a search returns no matching summaries. |
| 12 | Error & Retry | Displays an error state with an option to retry. |

**Total Screens: 12**

---

## 🛠️ Technologies Used

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform application development |
| Dart | Application programming language |
| Material 3 | Modern user interface design |
| StatefulWidget | Managing interactive UI states |
| Named Routes | Application navigation |
| Bottom Navigation | Navigation between main sections |
| AppColors | Centralized color management |
| AppTheme | Application-wide theme configuration |
| Local Storage | Saving and managing summary data |
| Gemini API | Planned AI summarization backend integration |

---

## 🧠 AI Integration

The project is designed to support Google's Gemini API for AI-powered text summarization.

**Current development status:**
- Frontend screens and UI: Implemented.
- Navigation and UI interactions: Implemented.
- Local summary management: Implemented.
- Gemini API integration: Pending.
- Live AI summarization: Not yet connected.

Until the Gemini backend is integrated, the processing and summarization workflow may use simulated or sample data.

---

## 💾 Sample Data

The application currently supports sample content for demonstrating its interface and functionality, including:

- Sample saved summaries.
- Summary statistics.
- Favorite summaries.
- Library filtering.
- Settings preferences.
- Processing simulation.

---

## 🚀 Getting Started

Follow these steps to run the project on your computer.

### Prerequisites

Make sure you have installed:

- Flutter SDK
- Dart SDK
- Android Studio or Visual Studio Code
- Android SDK
- A physical Android device or emulator

### 1. Clone the Repository

```bash
git clone https://github.com/Muhammad-Sannan12/flutter-ai_summarizer.git
```

### 2. Open the Project Folder

```bash
cd flutter-ai_summarizer
```

### 3. Install Dependencies

```bash
flutter pub get
```

### 4. Check Flutter Setup

```bash
flutter doctor
```

### 5. Run the Application

```bash
flutter run
```

---

## 📂 Project Structure

```text
flutter-ai_summarizer/
│
├── android/
├── ios/
├── linux/
├── macos/
├── web/
├── windows/
│
├── lib/
│   ├── core/
│   ├── models/
│   ├── screens/
│   ├── services/
│   ├── widgets/
│   └── main.dart
│
├── test/
│
├── assets/
│
├── pubspec.yaml
├── pubspec.lock
└── README.md
```

*Note: The folder structure above provides a general overview. Actual folders may vary according to the current project implementation.*

---

## 🧪 Testing

The following Flutter commands can be used to check the project:

```bash
flutter analyze
```

```bash
flutter test
```

```bash
flutter devices
```

```bash
flutter run
```

---

## 👥 Project Team

This project is developed collaboratively by the following four team members:

| # | Team Member |
|---|---|
| 1 | Sannan Sherzada |
| 2 | Syed Mehran Ahmad |
| 3 | M. Zaigham |
| 4 | Marwa Ayaz |

---

## 👨‍💻 Contribution & Development

This is a collaborative university project. All team members contribute to the design, development, implementation, and improvement of the application.

**Modification Attribution:** Modified by **Syed Mehran Ahmad**.

---

## 🔮 Future Improvements

- Integrate Google Gemini API for real AI-powered summarization.
- Improve summary accuracy and response quality.

---

## 📌 Project Status

**Current Status:** Frontend UI and core application flow implemented.

The application contains 12 screens and is prepared for further backend integration and testing.

---

## 📄 License

This project is developed for educational and academic purposes as part of a university group project.