# Dopamine Reset

A premium habit & digital detox system designed for the modern mind.

## ✨ Features

* **Dopamine Score Engine:** Real-time scoring system based on daily habits, screen time reduction, and focus sessions.
* **Habit Tracking:** Build and maintain routines with visual streak counters.
* **Focus Mode:** Distraction-free timer designed for deep work.
* **App Blocking:** Native Android accessibility overlay to strictly block distracting applications.
* **Analytics:** Visual tracking of historical trends and productivity.
* **Share Progress:** Easily share current streaks and Dopamine Score with others.

## 🏗️ Tech Stack

* **Frontend:** Flutter & Dart
* **Native Integration:** Kotlin (Android Platform Channels, AccessibilityService)
* **Backend:** Firebase (Auth, Cloud Firestore)
* **State Management:** Riverpod 2.0
* **Local Storage:** Shared Preferences

## 📂 Project Structure

```text
lib/
├── core/
│   ├── constants/       # App-wide configurations
│   ├── models/          # Firestore data models
│   ├── services/        # Firebase, Native Bridge, Notifications
│   └── theme/           # UI styling and color tokens
├── features/
│   ├── analytics/       # Historical charts and stats
│   ├── auth/            # Login, registration, and splash
│   ├── blocking/        # Blocklist management & UI
│   ├── dashboard/       # Main screen and core navigation
│   ├── focus/           # Pomodoro timers
│   ├── habits/          # Habit tracking and creation
│   ├── onboarding/      # First-time user setup
│   ├── premium/         # In-App Purchase paywall
│   └── settings/        # App configuration
├── shared/
│   └── widgets/         # Reusable UI components
└── main.dart            # Application entry point
```

## ⚙️ Setup Instructions

1. **Clone the Repository**
   ```bash
   git clone https://github.com/Aryan789raj/ZenDetox.git
   cd ZenDetox
   ```

2. **Install Dependencies**
   ```bash
   flutter pub get
   ```

3. **Firebase Configuration**
   * Run `flutterfire configure` to generate `firebase_options.dart` and map your `google-services.json`.
   * Enable Authentication (Email/Password & Google) and Cloud Firestore in the Firebase Console.

4. **Run the Project**
   ```bash
   flutter run
   ```

## 🔒 Permissions Required (Android)

* **Accessibility Service:** Used to detect when a distracting application is launched.
* **Usage Access:** Calculates screen time metrics.
* **System Alert Window:** Renders the blocking overlay.
* **Notifications:** Sends habit and streak reminders.

## 🤝 Contributing

Contributions are welcome! Please open an issue or submit a pull request for any bugs or feature enhancements.

## 📄 License

Distributed under the MIT License.
