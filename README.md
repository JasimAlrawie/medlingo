# MedLingo AR (`مسار الطب`)

Bilingual Arabic/English medical terminology learning app for Android built with Flutter, Material 3, Drift (SQLite), SM-2 Spaced Repetition, offline TTS, and **1,000 medical terms** across 10 units × 10 lessons × 10 terms.

## Features Included

- **1,000-Term Validated Dataset** (`assets/data/medical_terms_1000.json`): 10 themed medical units, 100 lessons (including 10 Boss Reviews), morphological root chips, IPA, clinical examples, and confusable IDs.
- **True Bilingual UI (EN/AR)** with strict BiDi LTR safety (`LtrMedicalText`) so hyphenated medical roots (`brady-`, `-itis`) never flip in Arabic RTL mode.
- **Offline-First SQLite Database (Drift)** with indexed queries and idempotent seeding that preserves user progress across updates.
- **Duolingo-Style Lesson Player** with 7 exercise types: MCQ (EN→AR & AR→EN), Listening Drill (normal + slow TTS), Root Builder, Match Pairs, Cloze Context, and Type the Term (fuzzy Levenshtein matching).
- **SM-2 Spaced Repetition** flashcards (`Again`, `Hard`, `Good`, `Easy`), 60s Speed Blitz, Weak Terms Clinic, and Prefix/Suffix Explorer.
- **Study Mode (Unlimited Hearts)** toggle in Profile so students cramming for exams are never locked out.
- **Gamification**: Daily streak calculator with Streak Freezes, Daily Quests, achievement badges, XP bar chart (`fl_chart`), and 42-day activity heatmap.
- **Android Platform Extras**: Daily study & streak-at-risk local notifications, Android Home Screen Streak Widget (`StreakWidgetProvider.kt`), and JSON progress export/import backup.

## Build ARM64 APK via GitHub Actions

This repository includes `.github/workflows/build_apk_arm64.yml`.

1. Create a new GitHub repository and push this entire project to `main`.
2. Open the **Actions** tab on GitHub — the **Build MedLingo AR APK (ARM64)** workflow runs automatically (or click **Run workflow** manually).
3. The workflow installs Flutter stable + Java 17, runs:
   - `flutter pub get`
   - `flutter gen-l10n`
   - `dart run build_runner build --delete-conflicting-outputs`
   - `flutter analyze --no-fatal-infos`
   - `flutter test`
   - `flutter build apk --release --target-platform android-arm64 --split-per-abi`
4. Download the compiled `MedLingoAR-arm64-v8a-release.apk` from the **Artifacts** section at the bottom of the completed workflow run.

## Local Build Commands

```bash
flutter pub get
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs
flutter test
flutter build apk --release --target-platform android-arm64 --split-per-abi
```
