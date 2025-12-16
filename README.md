<div align="center">
  <img src="docs/icon.png" width="128" />
</div>

# BookShelf 📚🎬

BookShelf is a modern, native iOS application for tracking your personal media consumption. It allows users to discover, track, and rate Books, Movies, and TV Series in a unified, beautifully designed interface.

## ✨ Features

*   **Multi-Domain Tracking**: Seamlessly manage Books (Google Books API), Movies, and TV Series (TMDB API).
*   **User Metadata**: Track reading/watching status, detailed progress (pages/seasons/episodes), user ratings, and notes.
*   **Cloud Sync**: All user data is securely stored and synced across devices using **Firebase Firestore**.
*   **Offline-First**: Robust caching layer (Custom `URLSession` + `URLCache`) ensures content is available even without an internet connection.
*   **Modern UI**: Built with **SwiftUI**, featuring a distinct "Glassmorphism" aesthetic, liquid backgrounds, and smooth animations.
*   **Localization**: Fully localized for **English** and **Turkish**.

## 📱 Showcase

| Books | Movies | TV Series |
|:---:|:---:|:---:|
| <img src="docs/books.png" width="250"> | <img src="docs/movies.png" width="250"> | <img src="docs/tv_series.png" width="250"> |

| Demo Video |
|:---:|
| <img src="docs/presentation.gif" width="250"> |

## 🛠 Tech Stack

*   **SwiftUI**: UI Framework (MVVM Pattern).
*   **Firebase**: Auth (Anonymous/Email) & Firestore (NoSQL Database).
*   **ConfidentialKit**: Secure API Key management using Swift Macros.
*   **Observation**: Uses the new `@Observable` macro for state management (iOS 17+).
*   **Dependency Injection**: Centralized `Container` for service and repository injection.

## 📋 Prerequisites

*   Xcode 15.0+
*   iOS 17.0+
*   CocoaPods (Optional, if used for Firebase, otherwise SPM is assumed)

## 🚀 Getting Started

### 1. Clone the Repository

```bash
git clone https://github.com/SeniorTurkmen/BookShelf.git
cd BookShelf
```

### 2. Firebase Configuration

1.  Create a project in the [Firebase Console](https://console.firebase.google.com/).
2.  Enable **Authentication** (Email/Password & Anonymous).
3.  Enable **Cloud Firestore** and set up security rules.
4.  Download the `GoogleService-Info.plist` file.
5.  Place `GoogleService-Info.plist` in the root `BookShelf/` directory (ensure it is added to the Xcode target).

### 3. Application Secrets Setup

This project uses a combination of `Config.xcconfig` and `ConfidentialKit` (via `confidential.yaml`) to manage secrets.

#### A. ConfidentialKit (API Keys)
1.  Locate `dummy_confidential.yaml` in the project root.
2.  Copy it to create `confidential.yaml`:
    ```bash
    cp dummy_confidential.yaml confidential.yaml
    ```
3.  Open `confidential.yaml` and fill in your API keys:
    ```yaml
    secrets:
        - name: apiKey
            value: *****
        - name: googleApi
            value: *****
    ```

#### B. Xcode Configuration (Environment Variables)
1.  Create a file named `Config.xcconfig` in the `BookShelf/` directory.
2.  Add the following keys (adjust values if needed):
    ```xcconfig
    TMDB_IMAGE_BASE_URL = https:\/\/image.tmdb.org/t/p/
    TMDB_IMAGE_SIZE_POSTER = w500
    TMDB_IMAGE_SIZE_BACKDROP = w780
    ```
3.  Ensure `Config.xcconfig` is set as the configuration file for both **Debug** and **Release** in the Project Settings > Info tab.

### 4. Build and Run
1.  Open `BookShelf.xcodeproj` in Xcode.
2.  Wait for Swift Package Dependencies to resolve.
3.  Select your target simulator/device.
4.  Press **Run (Cmd+R)**.

## 📂 Project Structure

*   `Models/`: API Data Models (`Book`, `Movie`, `TVSeries`) & User Meta Models (`*UserMeta`).
*   `Views/`: SwiftUI Views organized by domain (`Book/`, `Movie/`, `TV/`).
*   `ViewModels/`: View logic and state management.
*   `Repositories/`: Data access layer handling API calls and Firestore sync.
*   `Utilities/`: Helpers, Extensions, and Managers (`CacheManager`, `LoaderManager`).
*   `DependencyInjection/`: DI Container setup.

## 🤝 Contributing

 Contributions are welcome! Please fork the repository and submit a pull request.
