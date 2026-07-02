<div align="center">

# 🔥 HN News — Hacker News Reader

**A fast, beautiful, bilingual Hacker News client built with Flutter.**

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=flat-square&logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?style=flat-square&logo=dart)](https://dart.dev)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg?style=flat-square)](LICENSE)
[![Platform](https://img.shields.io/badge/Platform-Android-brightgreen?style=flat-square&logo=android)](https://github.com/Sera3829/Hacker-News-app/releases)
[![Open Source](https://img.shields.io/badge/Open%20Source-%E2%9D%A4-red?style=flat-square)](https://github.com/Sera3829/Hacker-News-app)

[📲 Download APK](http://bit.ly/3NZkdbr) · [🐛 Report a Bug](https://github.com/Sera3829/Hacker-News-app/issues) · [✨ Request a Feature](https://github.com/Sera3829/Hacker-News-app/issues)

</div>

---

## 📖 About the Project

HN News is an open-source Hacker News reader designed to be **fast**, **readable**, and **accessible** — including in French. Instead of opening a browser tab to browse [news.ycombinator.com](https://news.ycombinator.com), you get a native Android experience with offline caching, dark mode, and automatic translation.

The app was built from scratch by [Séraphin KABORE](https://github.com/Sera3829) as a real-world Flutter project demonstrating clean architecture (BLoC + RxDart), SQLite caching, and a modern Material 3 UI.

---

## ✨ Features

| Feature | Description |
|---|---|
| 📰 **5 feeds** | Top, Newest, Ask HN, Show HN, Jobs |
| 💬 **Threaded comments** | Reddit-like threaded discussion with collapse/expand |
| 🌐 **In-app browser** | Read full articles inside the app (WebView) |
| 🔍 **Search** | Full-text search powered by the Algolia HN API |
| 🔖 **Bookmarks** | Save articles locally and read them later |
| 📤 **Share** | Share any article URL with one tap |
| 🌙 **Dark / Light mode** | Automatic & manual theme toggle |
| 🇫🇷 **FR / EN bilingual** | UI in French or English, article titles auto-translated |
| ⚡ **Offline cache** | Items cached in SQLite — previously loaded content works offline |
| 👤 **User profiles** | View any HN user's profile and karma |

---

## 📱 Screenshots

<p align="center">
  <img src="docs/screenshots/feed.jpg" width="200" alt="Top News feed">
  <img src="docs/screenshots/detail.jpg" width="200" alt="Story detail with comments">
  <img src="docs/screenshots/article.jpg" width="200" alt="In-app article browser">
  <img src="docs/screenshots/search.jpg" width="200" alt="Search screen">
</p>

---

## 🏗 Architecture

The project follows a **Repository + BLoC (RxDart)** pattern with a clear separation of concerns:

```
lib/
├── main.dart
└── src/
    ├── app.dart                   # Root widget, providers wiring
    ├── blocs/
    │   ├── stories_bloc.dart      # Feeds state (top/new/ask/show/jobs)
    │   ├── stories_bloc_provider.dart
    │   ├── comments_bloc.dart     # Comments tree state
    │   ├── comments_provider.dart
    │   └── favorites_provider.dart # Bookmarks (ChangeNotifier)
    ├── models/
    │   ├── item_model.dart        # HN Item (story, comment, job…)
    │   └── user_model.dart        # HN User
    ├── resources/
    │   ├── repository.dart        # Single source of truth (DB → API fallback)
    │   ├── news_api_provider.dart # HN Firebase REST API
    │   ├── news_db_provider.dart  # SQLite cache (items + favorites)
    │   └── search_api_provider.dart # Algolia HN Search API
    ├── screens/
    │   ├── news_list.dart         # Main feed screen
    │   ├── news_detail.dart       # Story + comments
    │   ├── article_web_view.dart  # In-app browser
    │   ├── search_screen.dart     # Full-text search
    │   ├── favorites_screen.dart  # Saved articles
    │   ├── user_profile.dart      # HN user profile
    │   └── about_screen.dart      # Developer info
    ├── widgets/
    │   ├── news_list_tile.dart    # Story card
    │   ├── comment.dart           # Recursive comment widget
    │   ├── loading_container.dart
    │   └── web_loading_container.dart # Article skeleton loader
    ├── theme/
    │   ├── app_theme.dart         # Light + dark ThemeData
    │   └── app_colors.dart        # Centralized color constants
    └── l10n/
        └── app_translations.dart  # FR / EN strings + Google Translate bridge
```

### Data flow

```
UI → BLoC (RxDart streams) → Repository → SQLite (cache hit?) → HN Firebase API
                                                              ↘ Algolia API (search)
```

- **Stories & comments** go through `StoriesBloc` / `CommentsBloc` backed by `Repository`, which checks SQLite first and falls back to the HN API.
- **Search** hits the [Algolia HN Search API](https://hn.algolia.com/api) directly (no cache needed for search results).
- **Favorites** are stored in a dedicated `favorites` SQLite table and exposed via `FavoritesProvider` (ChangeNotifier + Provider).
- **Translations** use the `translator` package (Google Translate) with an in-memory cache to avoid duplicate network calls. The cache is cleared on locale switch.

---

## 🛠 Tech Stack

| Layer | Technology |
|---|---|
| Framework | Flutter 3 / Dart 3 |
| State management | BLoC (RxDart) + Provider |
| Local storage | SQLite via `sqflite` |
| Networking | `http` package |
| In-app browser | `webview_flutter` |
| Search | Algolia HN Search REST API |
| Translation | `translator` (Google Translate) |
| Sharing | `share_plus` |
| External links | `url_launcher` |
| HTML rendering | `flutter_html` |

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK `^3.0.0` ([install guide](https://docs.flutter.dev/get-started/install))
- Android SDK / Android Studio (for Android builds)
- A physical device or emulator running Android 6.0+

### Installation

```bash
# 1. Clone the repository
git clone https://github.com/Sera3829/Hacker-News-app.git
cd Hacker-News-app

# 2. Install dependencies
flutter pub get

# 3. Run on a connected device
flutter run
```

### Build a release APK

```bash
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

---

## 📡 APIs Used

| API | Purpose | Docs |
|---|---|---|
| HN Firebase API | Stories, comments, user profiles | [documentation](https://github.com/HackerNews/API) |
| Algolia HN Search | Full-text article search | [hn.algolia.com/api](https://hn.algolia.com/api) |
| Google Translate | Auto-translate titles to French | via `translator` package |

All APIs are **free** and require **no API key**.

---

## 🤝 Contributing

Contributions are welcome! Here's how to get started:

1. **Fork** the repository
2. Create a feature branch: `git checkout -b feature/your-feature-name`
3. Commit your changes: `git commit -m 'feat: add your feature'`
4. Push to the branch: `git push origin feature/your-feature-name`
5. Open a **Pull Request**

Please keep PRs focused — one feature or fix per PR. Run `flutter analyze` before submitting.

---

## 🐛 Known Limitations

- Translation is done via Google Translate's unofficial API — it may occasionally fail under heavy load or rate limits.
- The HN API does not provide comment scores, so upvote counts are not shown in comments.
- iOS support is not currently maintained (Android only).

---

## 📄 License

This project is licensed under the **MIT License** — see the [LICENSE](LICENSE) file for details.

```
MIT License — Copyright (c) 2024 Séraphin KABORE
```

---

## 👤 Author

**Séraphin KABORE**
Flutter & Full-Stack Developer — Ouagadougou, Burkina Faso

[![GitHub](https://img.shields.io/badge/GitHub-Sera3829-181717?style=flat-square&logo=github)](https://github.com/Sera3829)
[![LinkedIn](https://img.shields.io/badge/LinkedIn-S%C3%A9raphin%20KABORE-0A66C2?style=flat-square&logo=linkedin)](https://www.linkedin.com/in/s%C3%A9raphin-kabore-010b41291/)
[![Email](https://img.shields.io/badge/Email-70382983b%40gmail.com-EA4335?style=flat-square&logo=gmail)](mailto:70382983b@gmail.com)

---

<div align="center">

Made with ❤️ and Flutter · Open Source · MIT License

⭐ If you find this project useful, please consider starring the repository!

</div>
