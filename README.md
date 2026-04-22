<h1 align="center">
  <br>
  <img src="android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png" alt="Dopamine Reset" width="120">
  <br>
  Dopamine Reset
  <br>
</h1>

<h4 align="center">A premium habit & digital detox system for the modern mind.</h4>

<p align="center">
  <a href="#-features">Features</a> •
  <a href="#-how-it-works">How It Works</a> •
  <a href="#-tech-stack">Tech Stack</a> •
  <a href="#-setup-instructions">Setup</a> •
  <a href="#-monetization">Monetization</a>
</p>

---

## 📸 Screenshots

| Dashboard & Score | Focus Timer | App Blocking Overlay | Analytics & Streaks |
| :---: | :---: | :---: | :---: |
| <img src="https://via.placeholder.com/250x500.png?text=Dashboard" alt="Dashboard" width="250"> | <img src="https://via.placeholder.com/250x500.png?text=Focus+Timer" alt="Focus Timer" width="250"> | <img src="https://via.placeholder.com/250x500.png?text=Blocking+Overlay" alt="App Blocking" width="250"> | <img src="https://via.placeholder.com/250x500.png?text=Analytics" alt="Analytics" width="250"> |

---

## ✨ Features

### Core Features (Free)
* **Dopamine Score Engine:** Real-time scoring system out of 100 based on daily habits, screen time reduction, and focus sessions.
* **Habit Tracking & Streaks:** Build and maintain powerful routines. Visual streak counters keep momentum high.
* **Focus Mode (Deep Work):** Distraction-free timer that actively discourages leaving the app. 
* **App Blocking (Strict Mode):** Native Android overlay system that physically blocks access to doom-scrolling applications.
* **Share Progress:** Viral sharing mechanisms to post your Dopamine Score and current streak directly to social media.

### Premium Features (Go Pro)
* **Unlimited App Blocking:** Block an infinite number of distracting apps.
* **Advanced Analytics:** Granular insights, 7-day fl_chart visual graphs, and historical trends.
* **Custom Habit Libraries:** Create infinite bespoke habits outside of the starter sets.

---

## 🧠 How It Works

1. **The Dopamine Score Logic:** 
   The app computes a dynamic, daily "Dopamine Score." Points are added for logging positive habits and completing uninterrupted Focus Sessions. Points are penalized when the user attempts to open blocked apps.
   
2. **App Blocking Mechanism:**
   Leveraging a custom Kotlin-based Android `AccessibilityService`, the app monitors window state changes. When a target distracting app (e.g., TikTok, Instagram) comes to the foreground, a non-bypassable system-level overlay (`BlockingOverlayView`) is instantly drawn, forcing the user to return to their productive state.

3. **Focus System:**
   Users set timed deep-work sessions. Using native flutter isolates and background services, leaving the app during a Focus Session will trigger local notifications warning the user to return, ultimately deducting from their Dopamine Score if they fail.

---

## 🏗️ Tech Stack

* **Frontend:** Flutter & Dart
* **Native Android:** Kotlin (Platform Channels, AccessibilityService)
* **Backend:** Firebase Auth, Cloud Firestore 
* **State Management:** Riverpod 2.0 (Code Generation)
* **Local Storage:** Shared Preferences
* **UI/UX:** Flutter Animate, Glassmorphism, Custom Theme System

---

## 📂 Project Structure

```text
lib/
├── core/
│   ├── constants/       # App-wide string and style constants
│   ├── models/          # Data models (Habit, User, Session)
│   ├── services/        # Firebase, Native Bridge, Notifications
│   └── theme/           # Glassmorphic UI design tokens
├── features/
│   ├── analytics/       # Charts and historical data
│   ├── auth/            # Firebase auth & Onboarding
│   ├── blocking/        # App selection and block lists
│   ├── dashboard/       # Main scoring UI and shell
│   ├── focus/           # Pomodoro and deep work timers
│   ├── habits/          # Habit tracking logic
│   └── premium/         # Paywall and IAP logic
└── shared/
    └── widgets/         # Reusable buttons, cards, inputs
```

---

## ⚙️ Setup Instructions

### 1. Clone the Repository
```bash
git clone https://github.com/Aryan789raj/ZenDetox.git
cd ZenDetox
```

### 2. Install Dependencies
Ensure you have the Flutter SDK (v3.24+) installed.
```bash
flutter pub get
```

### 3. Generate Riverpod Code
```bash
dart run build_runner build --delete-conflicting-outputs
```

### 4. Firebase Configuration
* Create a project in the [Firebase Console](https://console.firebase.google.com/).
* Run `flutterfire configure` at the project root to map your `google-services.json`.
* Enable **Email/Password** and **Google Sign-In** in the Authentication tab.
* Initialize a **Cloud Firestore** database.

### 5. Run the Project
```bash
flutter run
```

---

## 🔒 Permissions Required (Android)

To function correctly as a digital detox tool, this app requests elevated system permissions via Platform Channels:

* **Accessibility Service:** Used strictly to detect when the user launches a "distracting" application and to draw the blocking overlay over the screen.
* **Usage Access / App Usage:** Used to calculate screen time penalties and populate the list of installed applications to block.
* **System Alert Window (Draw Over Other Apps):** Required to render the full-screen block interceptor.
* **Post Notifications:** For local streak reminders and habit nudges.

---

## 💰 Monetization

Dopamine Reset uses a freemium model implemented via the `in_app_purchase` package.
* **Free Tier:** Limited to blocking 3 apps, basic 24-hour analytics, standard focus timer.
* **Pro Subscription (Monthly/Yearly):** Unlimited app blocking, full historical data charts, priority support, and advanced focus settings.

---

## 🧪 Testing

* **Unit & Widget Tests:** Run via `flutter test`.
* **Platform Testing:** Due to the reliance on Android's `AccessibilityService` and system-level overlays, core blocking features **must be tested on a physical Android device** (Android 8.0+ / API 26+). Emulator testing is not fully reliable for window-state intercepting.

---

## 🚀 Roadmap

- [ ] **AI Insights:** Weekly summaries detailing productivity trends powered by generative AI.
- [ ] **Social Challenges:** Add friends and compete on weekly Dopamine Score leaderboards.
- [ ] **Cross-Platform Sync:** iOS support leveraging Screen Time API (FamilyControls) equivalents.
- [ ] **Wearable Integration:** Quick-launch focus sessions from WearOS.

---

## 🤝 Contributing

Contributions, issues, and feature requests are welcome! 

1. Fork the project.
2. Create your feature branch (`git checkout -b feature/AmazingFeature`).
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`).
4. Push to the branch (`git push origin feature/AmazingFeature`).
5. Open a Pull Request.

---

## 📄 License

Distributed under the MIT License. See `LICENSE` for more information.

---

<p align="center">
  Built with ❤️ to protect your attention span.
</p>
