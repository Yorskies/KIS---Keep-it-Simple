# KIS - Keep It Simple (Morning Stretch Tracker)

KIS is a minimalist, beautifully designed Flutter application to help you track and maintain a simple morning stretching routine. Designed with a frictionless MVP approach, it focuses on gamifying a small set of highly effective stretches with a premium dark mode aesthetic.

## Features

- **Dark Mode Aesthetic**: A sleek, dark-themed UI with vibrant blue-purple gradients, designed to be easy on the eyes first thing in the morning.
- **Active Guided Sessions**: Instead of just checking off a list, tapping an exercise brings up a guided timer session for the specific stretch duration.
  - Plank: 60 seconds
  - Cobra Stretch: 45 seconds
  - Child's Pose: 60 seconds
- **Streak Counter & Gamification**: A circular progress indicator tracks your daily completions, and a streak counter motivates you to keep going day after day.
- **Auto-Reset**: Powered by local Hive storage, the app automatically resets your daily tasks at midnight while preserving your hard-earned streak.
- **Premium Animations**: From the splash screen to the custom curved bottom navigation bar and the staggered list entrances, every interaction feels smooth and polished.

## Tech Stack

- **Framework**: [Flutter](https://flutter.dev/)
- **Local Storage**: [Hive](https://docs.hivedb.dev/) (No internet connection required)
- **Architecture**: Modular widget-based layout

## Getting Started

### Prerequisites
- Flutter SDK (^3.12.1 or newer)
- Android Studio / Xcode for emulators

### Installation

1. Clone the repository:
   ```bash
   git clone git@github.com:Yorskies/KIS---Keep-it-Simple.git
   ```
2. Navigate to the project directory:
   ```bash
   cd KIS---Keep-it-Simple/kis_app
   ```
3. Install dependencies:
   ```bash
   flutter pub get
   ```
4. Run the app:
   ```bash
   flutter run
   ```

## Project Structure

```
kis_app/
├── lib/
│   ├── main.dart                          # Entry point
│   ├── app_theme.dart                     # Color palette and text styles
│   ├── models/                            # Data models (StretchTask)
│   ├── services/                          # Hive local storage & auto-reset logic
│   ├── screens/                           # Base layout & Splash screen
│   ├── pages/                             # Tracker page, Active session page
│   └── widgets/                           # Reusable UI components (Bottom bar, Cards, Dialogs)
```

## Inspiration
The UI/UX design is heavily inspired by premium fitness application templates, customized to provide a hyper-focused, single-screen MVP experience.
