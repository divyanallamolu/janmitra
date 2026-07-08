# JanMitra AI

Turning Citizen Voices into Actionable Development Plans.

## Overview

JanMitra AI is an AI-powered development decision support platform for MPs.  
This scaffold intentionally sets up architecture and platform foundations first (no feature implementation yet), including routing, localization, theming, Firebase integration points, and reusable UI building blocks.

## Tech Stack

- Flutter (Android-first)
- Material 3 + Material You theme system
- Riverpod state management
- Clean Architecture
- Firebase Authentication, Firestore, Storage, Cloud Functions (integration-ready)
- Gemini / Speech-to-Text / Translation service abstractions
- Google Maps integration dependency

## Project Structure

```text
lib/
  main.dart
  l10n/
  src/
    app.dart
    core/
      config/
      constants/
      errors/
      utilities/
    data/
      datasources/remote/
      models/
      repositories/
    domain/
      entities/
      repositories/
      usecases/
    presentation/
      providers/
      routes/
      screens/
      theme/
      widgets/
    services/
      ai/
      firebase/
assets/
  images/
  icons/
test/
```

## Folder-by-Folder Explanation

- `lib/main.dart`  
  App entrypoint. Initializes `.env`, Firebase, and Riverpod container.

- `lib/l10n/`  
  ARB localization files for all 22 scheduled Indian languages + English.

- `lib/src/app.dart`  
  Root `MaterialApp.router` setup with theme, locale, localization delegates, and routing.

- `lib/src/core/`  
  Cross-cutting concerns used across layers.
  - `config/`: environment configuration readers.
  - `constants/`: static app constants.
  - `errors/`: shared failure abstractions.
  - `utilities/`: logger and helpers.

- `lib/src/domain/`  
  Pure business layer contracts.
  - `entities/`: core business objects (`Issue`, `UserProfile`).
  - `repositories/`: abstract contracts (auth, issue).
  - `usecases/`: business actions that orchestrate domain logic.

- `lib/src/data/`  
  Infrastructure implementations.
  - `datasources/remote/`: Firebase auth/firestore/storage data access.
  - `models/`: DTO/serialization models.
  - `repositories/`: concrete implementations of domain repository interfaces.

- `lib/src/services/`  
  External service integrations.
  - `ai/`: Gemini/Speech/Translation service adapters (stubs for feature phase).
  - `firebase/`: Firebase initialization and options stubs.

- `lib/src/presentation/`  
  UI-only layer.
  - `providers/`: Riverpod providers and dependency injection graph.
  - `routes/`: app route definitions (`GoRouter`).
  - `screens/`: flow screens (splash, language, auth, citizen, AI processing, MP dashboard).
  - `theme/`: Material You + glassmorphism-inspired theme system.
  - `widgets/`: reusable UI building blocks (`GlassCard`, `PrimaryButton`).

- `assets/`  
  Static image/icon assets.

- `test/`  
  Baseline test scaffold.

## Current App Flow

Splash -> Language Selection -> Authentication -> Citizen Dashboard -> Submit Issue -> AI Processing -> MP Dashboard

## Localization

- Configured with Flutter `gen-l10n`
- `l10n.yaml` is included
- Locale switching is wired through Riverpod state (`localeProvider`)
- ARB files include:
  `en, hi, te, ta, kn, ml, mr, gu, pa, bn, or, ur, as, kok, mni, ne, brx, doi, ks, sat, mai, sd`

## Environment Configuration

Use `.env.example` as the template:

```env
GEMINI_API_KEY=
GOOGLE_MAPS_API_KEY=
FIREBASE_PROJECT_ID=
```

## Firebase Setup

1. Create Firebase project and Android app.
2. Install FlutterFire CLI and run:
   - `flutterfire configure`
3. Replace `lib/src/services/firebase/firebase_options_stub.dart` with generated options (or copy values).
4. Enable:
   - Firebase Authentication (Google, Phone, Anonymous)
   - Cloud Firestore
   - Firebase Storage
   - Cloud Functions

## Run Instructions

1. Install Flutter SDK (if not installed yet).
2. From project root:
   - `flutter pub get`
   - `flutter gen-l10n`
   - `flutter run`

## Notes

- This commit is a production-ready foundation setup, not feature-complete implementation.
- Business logic remains out of UI; app is structured for scalable module-by-module development.
