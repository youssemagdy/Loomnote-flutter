# 📝 LoomNote – A Notebook-Inspired Flutter Notes App

**LoomNote** is a customizable, notebook-inspired note-taking application built with Flutter and Dart. It provides a clean writing experience with rich text formatting, color customization, Arabic and English text direction support, and local data persistence.

The application combines a simple card-based notes interface with a personalized notebook editor, allowing users to organize and style their notes while keeping their data stored locally.

## ✨ Key Features

### 📝 Notes Management
- Create new notes and edit existing ones.
- Delete notes with an Undo option.
- Search notes by title or content.
- Pin important notes for quick access.
- Automatically organize pinned and recently updated notes.
- Display notes using customizable colored cards.

### 🎨 Rich Text Formatting
LoomNote provides a built-in formatting toolbar that allows users to customize their writing:

- **Bold** text.
- *Italic* text.
- Underline and Strikethrough.
- Highlight selected text with different colors.
- Create bulleted lists.
- Create numbered lists.
- Add checklist items.
- Clear text formatting.

### 🌍 Arabic & English Support
- Automatic text direction detection.
- Right-to-Left (RTL) support for Arabic.
- Left-to-Right (LTR) support for English.
- Center alignment mode.
- Dedicated text direction handling for a better bilingual writing experience.

### 📖 Custom Notebook Editor
- Custom ruled notebook canvas.
- Toggle notebook lines on or off.
- Notebook-style writing experience.
- Customize title and body font sizes independently.
- WhatsApp-inspired color palette for note customization.
- Adaptive text colors to maintain readability.

### 🌓 Theme Customization
Choose your preferred appearance:
- Light Mode.
- Dark Mode.
- System Mode.

The selected theme preference is stored locally and restored when the application is reopened.

### 💾 Local Data Persistence
- Hive database for local note storage.
- Local persistence for application settings.
- Custom Hive TypeAdapter for the note model.
- Notes remain available without requiring an internet connection or remote backend.

### 🔎 Additional Details
- Dedicated splash screen.
- Word counter inside the note editor.
- Modular and feature-based project structure.
- Reusable UI components and shared utilities.

---

## 🛠️ Tech Stack

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform UI development |
| Dart | Application programming language |
| Provider | State management using ChangeNotifier |
| Hive | Local NoSQL database |
| Hive Flutter | Hive integration with Flutter |
| Material Design | UI components and interface foundation |
| Flutter Launcher Icons | Application launcher icon configuration |

---

## 🏗️ Project Architecture

The project follows a modular, feature-based structure with separation between data, state management, and presentation layers.

```text
lib/
├── main.dart
│
├── core/
│   ├── constants/
│   │   └── hive_boxes.dart
│   ├── theme/
│   │   ├── app_colors.dart
│   │   └── app_themes.dart
│   └── utils/
│       ├── formatted_text_controller.dart
│       └── text_direction_helper.dart
│
└── features/
    ├── splash/
    │   └── presentation/
    │       └── splash_screen.dart
    │
    └── notes/
        ├── data/
        │   ├── models/
        │   │   └── note_model.dart
        │   └── repositories/
        │       └── notes_repository.dart
        │
        ├── state/
        │   └── notes_controller.dart
        │
        └── presentation/
            ├── screens/
            │   ├── notes_home_screen.dart
            │   └── note_editor_screen.dart
            │
            └── widgets/
                ├── formatting_toolbar.dart
                ├── note_card.dart
                ├── ruled_notebook_canvas.dart
                └── whatsapp_color_picker.dart
```

### Architecture Highlights

- **Core:** Shared application constants, themes, and text utilities.
- **Data Layer:** Note model, Hive adapter, and repository responsible for local data operations.
- **State Layer:** Provider and ChangeNotifier for managing application state.
- **Presentation Layer:** Screens and reusable widgets responsible for the user interface.
- **Utilities:** Custom text formatting and direction handling logic.

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK.
- Dart SDK (3.13.4 or higher).
- Android Studio or VS Code.
- Android emulator or a physical device.

### Installation

1. Clone the repository:

```bash
git clone https://github.com/youssemagdy/Loomnote-flutter.git
```

2. Navigate to the project directory:

```bash
cd Loomnote-flutter
```

3. Install dependencies:

```bash
flutter pub get
```

4. Run the application:

```bash
flutter run
```

---

## 💡 Project Goals

LoomNote was developed to explore and implement practical Flutter development concepts, including:

- Modular application architecture.
- Local database integration using Hive.
- Reactive state management with Provider.
- Custom text editing and formatting.
- Arabic and English text direction handling.
- Custom UI components and notebook-style rendering.
- Persistent application preferences.

## 👨‍💻 Developer

**Youssef Magdy**

Flutter Developer | Mobile Application Developer

[GitHub Profile](https://github.com/youssemagdy)

---

⭐ If you find this project useful, feel free to explore the source code and leave a star!
