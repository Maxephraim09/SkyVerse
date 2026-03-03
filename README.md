# 🌤 SkyVerse

<p align="center">
  <b>All-in-One Christian Worship & Bible Study App</b><br>
  English Hymns (SS&S) • Hausa Hymns (Litafin Waƙoƙi) • English Bible • Hausa Bible
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.x-blue?logo=flutter" />
  <img src="https://img.shields.io/badge/Platform-Android-green?logo=android" />
  <img src="https://img.shields.io/badge/Platform-iOS-black?logo=apple" />
  <img src="https://img.shields.io/badge/State%20Management-Provider-orange" />
  <img src="https://img.shields.io/badge/License-Proprietary-red" />
</p>

---

## 📖 About SkyVerse

**SkyVerse** is a powerful, all-in-one Christian worship and Bible study application built with Flutter.

It combines:

* 🎵 English Hymns (SS&S)
* 🎵 Hausa Hymns (Litafin Waƙoƙi)
* 📖 English Bible
* 📖 Hausa Bible

SkyVerse is designed for believers, churches, Sunday School teachers, and worship leaders who need a reliable, structured, and beautifully organized spiritual companion.

Built for both **Android and iOS**, the app delivers performance, accessibility, and a clean user experience.

---

## ✨ Core Features

### 🎵 Hymns

* English Hymns (SS&S)
* Hausa Hymns (Litafin Waƙoƙi)
* Organized hymn list
* Detailed hymn view
* Fast search by title or number
* Save hymns to favorites

### 📖 Bible

* English Bible
* Hausa Bible
* Structured Book → Chapter → Verse navigation
* Clean verse display
* Cross-reference support
* Adjustable font size
* Save favorite verses

### ⚙ Personalization & UX

* Adjustable font size controls
* Favorite management system
* Smooth loading shimmer effect
* Clean theming
* Offline-ready architecture (JSON-based content)

---

## 🏗 Project Architecture

```text
skyverse_app/
├── lib/
│   ├── main.dart
│   ├── app.dart
│
│   ├── models/
│   │   ├── hymn_model.dart
│   │   ├── bible_verse_model.dart
│   │   └── favorite_model.dart
│
│   ├── database/
│   │   ├── database_helper.dart
│   │   ├── hymn_dao.dart
│   │   └── bible_dao.dart
│
│   ├── screens/
│   │   ├── home_screen.dart
│   │   ├── hymn_detail_screen.dart
│   │   ├── bible_screen.dart
│   │   ├── search_screen.dart
│   │   ├── favorites_screen.dart
│   │   └── more_screen.dart
│
│   ├── widgets/
│   │   ├── hymn_list_tile.dart
│   │   ├── verse_display.dart
│   │   ├── cross_reference_button.dart
│   │   ├── font_size_controls.dart
│   │   └── loading_shimmer.dart
│
│   ├── providers/
│   │   ├── settings_provider.dart
│   │   ├── favorites_provider.dart
│   │   └── hymn_provider.dart
│
│   └── utils/
│       ├── constants.dart
│       └── theme.dart
│
├── assets/
│   ├── data/
│   │   ├── sss_hymns.json
│   │   ├── lw_hymns.json
│   │   └── bible.json
│   └── fonts/
│
├── pubspec.yaml
└── README.md
```

---

## 🛠 Tech Stack

* Flutter (Dart)
* Provider (State Management)
* DAO Pattern for local database
* JSON-based local content storage
* Material Design UI

---

## 🚀 Getting Started

### 1️⃣ Clone Repository

```bash
git clone https://github.com/Maxephraim09/SkyVerse.git
cd SkyVerse
```

### 2️⃣ Install Dependencies

```bash
flutter pub get
```

### 3️⃣ Run the App

Android:

```bash
flutter run
```

iOS:

```bash
flutter run -d ios
```

---

## 📂 Data Sources

* `sss_hymns.json` → English Hymns
* `lw_hymns.json` → Hausa Hymns
* `bible.json` → English & Hausa Bible data

All content is locally stored for fast, offline performance.

---

## 🔄 Contribution Workflow

1. Create a feature branch:

   ```
   git checkout -b feature/your-feature
   ```

2. Commit changes:

   ```
   git commit -m "Added feature"
   ```

3. Push branch:

   ```
   git push origin feature/your-feature
   ```

4. Open Pull Request to `main`

---

## 📸 Screenshots

*Add screenshots here for:*

* Home Screen
* Hymn Detail Screen
* Bible Screen
* Favorites Screen

(Recommended size: 1080x1920 PNG)

---

## 👨‍💻 Developer

**Maxwell Ephraim Halilu**
MGTechs Smart Innovations

Faith-driven technology solutions with excellence.

---

## 📄 License

This project is proprietary software.
All rights reserved © MGTechs Smart Innovations.

---

## 🌍 Vision

SkyVerse exists to digitally empower worship and scripture engagement across languages, especially serving both English and Hausa-speaking communities.

---
