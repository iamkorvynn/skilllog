# SkillLog

A local-only Flutter practice tracker for any skill (guitar, design, coding, language, sport, fitness, and custom categories) with live stopwatch timer, daily & weekly targets, streak tracking, analytics, and local reminders.

## Features

- **Skills Management**: Create, edit, search, and delete skills with custom categories, accent colors, icons, daily/weekly minute targets, optional notes, and a single active focus skill.
- **Practice Sessions**: Log sessions manually or via the built-in stopwatch timer, with date/time, duration in minutes, 1–5 self-rating, and notes.
- **Live Stopwatch Timer**: Start, pause, resume, and stop + save with live daily target progress.
- **Streaks & Goals**: Recomputed per-skill current & longest streaks, overall longest streak across skills, and daily/weekly progress rings & bars.
- **Analytics & Search**: Total/average practice metrics, best day, minutes per skill, 8-week rolling totals, monthly totals, and session search/filtering.
- **Local Reminders**: Daily scheduled notifications via `flutter_local_notifications` and `timezone` (global or per-skill) that nudge when no session is logged today.
- **100% Local & Empty Start**: Stored locally in SQLite (`sqflite`) with zero accounts, zero network calls, and no seeded demo data.

## Development

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```
