# 💰 Personal Finance Companion

A modern, cloud-powered personal finance app built with **Flutter** and **Firebase**. Track your income and expenses, set savings goals, visualise spending trends, and take control of your financial life — all synced in real time across devices.

---

## 📸 Features at a Glance

| Feature | Description |
|---|---|
| 🔐 **Authentication** | Secure email/password sign-up and login via Firebase Auth |
| 📊 **Dashboard** | Real-time balance overview, spending metrics, and weekly trend chart |
| ➕ **Add Transactions** | Log income or expenses by category with date and notes |
| 🗂️ **History** | Searchable, filterable transaction log grouped by date |
| 🎯 **Savings Goals** | Create goals, track progress, and update saved amounts |
| 📈 **Insights** | Category breakdowns and spending pattern visualisations |
| ⚙️ **Settings** | Manage your name, currency, daily spending limit, and theme |
| 🎨 **Dark Mode** | Fully supported light and dark themes |

---

## 🏗️ Architecture Overview

The app follows a **feature-first modular architecture** with strict separation of concerns:

```
lib/
├── core/                        # Shared utilities, theme, and reusable widgets
│   ├── constants/               # App-wide constants (keys, symbols, names)
│   ├── theme/                   # Light/dark theme definitions and provider
│   └── widgets/                 # Reusable UI components (BalanceCard, GoalCard, etc.)
│
├── features/                    # One folder per product feature
│   ├── auth/                    # Login, sign-up, AuthGate, AuthNotifier
│   ├── dashboard/               # Home screen, appbar, metrics, charts
│   ├── transactions/            # Add/edit transactions, history screen, repository
│   ├── goals/                   # Savings goals screen and repository
│   ├── insights/                # Spending insights and category breakdown
│   ├── onboarding/              # First-launch onboarding screen
│   └── settings/                # Profile, currency, theme, logout
│
├── models/                      # Immutable data models with Firestore serialisation
│   ├── user_model.dart
│   ├── transaction_model.dart
│   ├── transaction_enums.dart
│   └── goal_model.dart
│
├── firebase_options.dart        # Auto-generated Firebase configuration
└── main.dart                    # App entry point, Firebase init, ScreenUtil setup
```

### State Management
All state is managed with **Riverpod 2** (`StateNotifierProvider`, `StreamProvider`, `Provider`). Each feature exposes its own providers so screens stay lean and testable.

### Data Layer
Every piece of user data is stored in **Cloud Firestore** under a per-user namespace:

```
users/{uid}/
├── (document)          ← UserProfile (name, currency, daily limit, streak)
├── transactions/{id}   ← Individual income/expense entries
└── goals/{id}          ← Savings goal documents
```

---

## 🚀 Getting Started

### Prerequisites

| Tool | Minimum Version |
|---|---|
| Flutter SDK | 3.24+ |
| Dart SDK | 3.5+ |
| Android SDK | API 23 (minSdk) |
| Firebase project | Any plan |

### 1 — Clone the repo

```bash
git clone https://github.com/your-username/personal_finance.git
cd personal_finance
```

### 2 — Install dependencies

```bash
flutter pub get
```

### 3 — Configure Firebase

> **Important:** The `lib/firebase_options.dart` file is generated per project and is **not committed** to version control. You must connect your own Firebase project.

1. Install the FlutterFire CLI:
   ```bash
   dart pub global activate flutterfire_cli
   ```
2. Log in and configure:
   ```bash
   flutterfire configure
   ```
   Select your Firebase project and choose `android` and `ios` as platforms.  
   This will generate `lib/firebase_options.dart` automatically.

3. In the [Firebase Console](https://console.firebase.google.com/):
   - Enable **Email/Password** under *Authentication → Sign-in methods*
   - Create a **Firestore database** and apply the security rules below

### 4 — Firestore Security Rules

For development (open access — **not for production**):
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if true;
    }
  }
}
```

**Recommended production rules** (restrict to authenticated users only):
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;

      match /transactions/{transactionId} {
        allow read, write: if request.auth != null && request.auth.uid == userId;
      }

      match /goals/{goalId} {
        allow read, write: if request.auth != null && request.auth.uid == userId;
      }
    }
  }
}
```

### 5 — Run the app

```bash
flutter run
```

---

## 📦 Tech Stack

| Package | Purpose |
|---|---|
| `flutter_riverpod` | State management |
| `firebase_core` | Firebase SDK initialisation |
| `firebase_auth` | Email/password authentication |
| `cloud_firestore` | Real-time cloud database |
| `flutter_screenutil` | Responsive UI scaling across devices |
| `fl_chart` | Interactive charts (weekly trend, category pie) |
| `flutter_animate` | Micro-animations and transitions |
| `google_fonts` | Typography |
| `shared_preferences` | Local onboarding flag storage |
| `intl` | Date and number formatting |

---

## ✨ Feature Details

### Authentication
- Email and password sign-up with full name capture
- Friendly, human-readable error messages for common failures (wrong password, email taken, etc.)
- Password visibility toggle on login/sign-up
- **Self-healing orphaned accounts**: if a user completed Firebase Auth but the Firestore profile was never saved, the app automatically creates a repair profile on next launch

### Dashboard
- Time-aware greeting (*Good Morning / Afternoon / Evening, Name*)
- Real-time total balance, income, and expense metrics via Firestore streams
- Weekly trend bar chart (7-day rolling view)
- Category spending breakdown
- Savings goal progress preview
- Recent transactions list
- Dynamic AppBar height that adapts to device status bar size

### Transaction Management
- Support for both **Income** and **Expense** entries
- 13 built-in categories (Food, Transport, Salary, Freelance, etc.)
- Optional note/description field
- Date picker for past-dating entries
- Swipe-to-delete from the history view
- Tap any entry to edit it in-place

### Savings Goals
- Create goals with a title and target amount
- Tap a goal to log additional savings progress
- Swipe-to-delete
- Summary card showing total saved vs. total target across all goals

### Settings
- Edit your display name (reflected immediately on the Dashboard greeting)
- Switch between 5 preset currencies: USD, EUR, GBP, NGN, INR
- Set a daily spending limit (triggers a challenge card on the Dashboard)
- Toggle light/dark mode
- Logout (clears session and returns to the login screen)

---

## 📐 Assumptions

1. **Single-user per device session** — the app assumes one authenticated user at a time. No multi-account switching is implemented.
2. **Currency is display-only** — changing currency changes the symbol shown throughout the app but does not perform any exchange rate conversion.
3. **Balance = all income − all expenses** — there is no manual starting balance entry; the total balance is derived purely from logged transactions. (*The `startingBalance` field exists in the user model for future use.*)
4. **Onboarding shown once** — the intro onboarding screen is displayed only on fresh installs, tracked via `SharedPreferences`. It does not re-appear after sign-up.
5. **Offline support** — Firestore's built-in offline persistence caches data locally. However, new transactions written offline will sync when the device reconnects.
6. **Android minimum SDK 23** — required by the Firebase Auth SDK.

---

## 🛡️ Security Notes

- Firebase Auth credentials are never stored in plain text.
- All user data in Firestore is namespaced under `users/{uid}/` — users cannot access each other's data when production security rules are in place.
- The `firebase_options.dart` file contains **non-secret** Firebase project identifiers (API keys for Firebase are safe to include in client apps as per [Firebase documentation](https://firebase.google.com/docs/projects/api-keys)).

---

## 🗺️ Roadmap (Future Work)

- [ ] Push notifications for daily spending reminders
- [ ] Export transactions to CSV
- [ ] Budget categories with monthly limits
- [ ] Google / Apple Sign-In
- [ ] Biometric app lock
- [ ] Multi-currency with live exchange rates

---

## 📄 License

This project is for personal and educational use. See `LICENSE` for details.
