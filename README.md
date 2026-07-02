# 💰 Expense Tracker App

A professional Flutter expense tracker application built for the **Hexovate Solutions** technical assessment.

---

## 📱 Features

| Feature | Description |
|---------|-------------|
| 🔐 Authentication | Register & Login with email/password (persisted via SharedPreferences) |
| ➕ Add Transactions | Add income or expense with amount, category, date, and notes |
| ✏️ Edit Transactions | Modify any existing transaction |
| 🗑️ Delete Transactions | Swipe-to-delete or delete from edit screen |
| 🏷️ Categories | 13 predefined categories with color-coded icons |
| 📊 Monthly Summary | Balance overview, 6-month bar chart, and category breakdown |
| 🔍 Search & Filter | Real-time search + filter by type (Income/Expense) and category |
| 👤 Profile | User info, financial stats, and logout |

---

## 🏗️ Architecture

```
lib/
├── main.dart                    # Entry point
├── app/
│   ├── app.dart                 # Root widget with MultiProvider
│   ├── routes.dart              # GoRouter navigation
│   └── theme.dart               # Material 3 light theme
├── core/
│   ├── constants/               # Colors, strings, sizes
│   ├── database/                # SQLite helper
│   └── utils/                   # Formatters, validators
├── models/                      # Data models (User, Transaction, Category)
├── providers/                   # Auth & Transaction state (Provider)
├── services/                    # DB operations (AuthService, TransactionService)
├── screens/                     # All app screens
└── widgets/                     # Reusable UI components
```

---

## 🛠️ Tech Stack

| Layer | Technology |
|-------|-----------|
| Framework | Flutter 3.x |
| Language | Dart |
| State Management | **Provider** `^6.1.2` |
| Database | **SQLite** via `sqflite` `^2.3.3` |
| Auth Session | **SharedPreferences** `^2.3.2` |
| Navigation | **GoRouter** `^14.2.0` |
| Charts | **fl_chart** `^0.69.0` |
| Date/Number Formatting | **intl** `^0.19.0` |
| ID Generation | **uuid** `^4.4.2` |

---

## 🚀 Setup Instructions

### Prerequisites
- Flutter SDK `^3.9.0`
- Dart SDK `^3.9.0`
- Android Studio / VS Code with Flutter extension
- Android emulator or physical device

### Steps

1. **Clone the repository**
   ```bash
   git clone <your-repo-url>
   cd expense_tracker
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

4. **Build APK**
   ```bash
   flutter build apk --release
   ```
   APK will be at: `build/app/outputs/flutter-apk/app-release.apk`

5. **Build App Bundle (Play Store)**
   ```bash
   flutter build appbundle --release
   ```

---

## 🎨 Design Theme

The app uses a **light, professional blue-white theme**:

| Element | Color |
|---------|-------|
| Background | `#F0F7FF` (soft sky blue) |
| Primary | `#5DB8FF` (sky blue) |
| Cards | `#FFFFFF` with soft borders |
| Income | `#4CAF50` (green) |
| Expense | `#EF5350` (coral red) |
| Text | `#1A2340` (deep navy) |

---

## 📂 Database Schema

**SQLite — `expense_tracker.db`**

```sql
-- Users Table
CREATE TABLE users (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  email TEXT NOT NULL UNIQUE,
  password TEXT NOT NULL,
  created_at TEXT NOT NULL
);

-- Transactions Table
CREATE TABLE transactions (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL,
  amount REAL NOT NULL,
  type TEXT NOT NULL,         -- 'income' | 'expense'
  category TEXT NOT NULL,
  description TEXT NOT NULL,
  note TEXT,
  date TEXT NOT NULL,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  FOREIGN KEY (user_id) REFERENCES users(id)
);
```

---

## 🧠 Architecture Decisions

- **Provider** chosen over BLoC/Riverpod for simplicity and clarity
- **SQLite** for fully offline-first, no backend required
- **Clean Architecture** with separation: `models → services → providers → screens`
- All constants (colors, strings, sizes) centralized for easy maintenance
- Reusable widgets to avoid code duplication

---

## 📸 App Screens

1. **Login / Register** — Email + password auth
2. **Home** — Greeting, balance card, quick actions, recent transactions
3. **Add / Edit Transaction** — Tab-based income/expense, category grid
4. **Summary** — Net balance, 6-month bar chart, category breakdown
5. **Search** — Real-time search + filter chips
6. **Profile** — Stats, settings, logout

