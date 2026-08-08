# Live Score App — Football (Flutter, Mock Data)

A fully offline football live-score app. No API key, no internet
connection, and no backend needed — a built-in mock data engine
simulates live match updates (minute ticking, goals, cards) entirely
in memory, so the app behaves exactly like a real live-score app.

---

## Quick Start

**Windows — double-click:**
`fix_and_run.bat`

**Manual:**
```bash
flutter clean
flutter pub get
flutter run
```

No Firebase, no API keys, no configuration needed — it just runs.

---

## How the "live" simulation works

`services/mock_score_service.dart` is a singleton that:
- Holds an in-memory list of matches (2 live, 3 upcoming, 2 finished)
- Runs a `Timer.periodic` every 4 seconds that:
  - Increments the minute of any live match
  - Has a random chance of adding a goal (~12%) or yellow card (~8%)
  - Automatically moves a match to Half-Time at minute 45
  - Automatically moves a match to Full-Time at minute 90
- Broadcasts the updated match list through a `Stream`

Every screen (`HomeScreen`, `MatchDetailsScreen`) subscribes to this
stream with a `StreamBuilder`, so the UI updates automatically —
no manual refresh needed, no polling code in the UI layer.

This mirrors exactly how a real API-based live-score app would be
structured: swap `MockScoreService` for a real HTTP polling / WebSocket
service later, and the UI code doesn't need to change at all.

---

## Features

### Home Screen — 3 tabs
- **Live** — matches currently in progress, minute ticking automatically
- **Upcoming** — scheduled fixtures with kickoff time
- **Finished** — completed matches with final score

### Search
- Search bar filters matches by team name or competition, live as you type

### Match Details
- Large scoreboard with team badges, live score, and LIVE/HT/FT badge
- Full match timeline: kickoff, goals, cards, half-time, full-time
- Events align left (home team) / right (away team) like a real
  match centre

### OOP Design
- `MatchModel`, `TeamModel`, `MatchEventModel` — encapsulated model classes
- Named constructors (`MatchModel.upcomingFixture`)
- `copyWith()` used to simulate live score/minute updates immutably
- Computed getters (`isLive`, `scoreDisplay`, `statusLabel`)
- Reusable widgets: `MatchCard`, `TeamBadge`, `LiveBadge`, `EventTile`, `EmptyState`

---

## Project Structure

```
lib/
├── main.dart
├── models/
│   ├── match_model.dart         (OOP model: encapsulation, named ctor, copyWith)
│   ├── team_model.dart
│   └── match_event_model.dart
├── services/
│   └── mock_score_service.dart  (singleton, Timer-based live simulation)
├── utils/
│   ├── app_colors.dart
│   └── app_theme.dart
├── widgets/
│   ├── match_card.dart
│   ├── team_badge.dart
│   ├── live_badge.dart
│   ├── event_tile.dart
│   └── empty_state.dart
└── screens/
    ├── home_screen.dart          (tabs + search)
    └── match_details_screen.dart (scoreboard + timeline)
```

---

## Push to GitHub

```bash
git init
git add .
git commit -m "feat: Football Live Score App with mock live simulation"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/live-score-app.git
git push -u origin main
```
