# 🎓 Scholar Path

A Flutter-based learning management application developed as a university final-year project. Scholar Path brings student, teacher and administrator workflows into one platform, using Firebase for authentication and cloud data.

![Flutter](https://img.shields.io/badge/Flutter-Dart-02569B?logo=flutter)
![Firebase](https://img.shields.io/badge/Backend-Firebase-FFCA28?logo=firebase)
![Platform](https://img.shields.io/badge/Platform-Mobile%20App-2E7D32)

## Overview

The application is organized around three user roles:

- **Students** — access learning content, assignments and learning activities.
- **Teachers** — manage class materials and learning activities.
- **Administrators** — manage academic structure and user access.

The current implementation is primarily an LMS foundation. Personalization and AI-assisted learning are areas of the project, but should not be considered complete production capabilities.

## Main areas

- Role-based application flows for students, teachers and administrators.
- Firebase Authentication and Cloud Firestore integration.
- Material and assignment workflows.
- Flutter UI with reusable widgets and shared application services.
- Local data support using Hive where implemented.

## Technology

| Area | Technology |
|---|---|
| App | Flutter, Dart |
| State management | Provider |
| Navigation | AutoRoute |
| Authentication and database | Firebase Authentication, Cloud Firestore |
| Local persistence | Hive |
| Charts | FL Chart |

## Project structure

```text
lib/
├── core/          # Shared configuration, themes and routing
├── flows/         # Role-based application features
├── models/        # Data models and local adapters
├── repositories/  # Data access abstractions
├── services/      # Application services
└── widgets/       # Reusable UI components
```

## Run locally

### Prerequisites

- Flutter SDK compatible with the project
- A configured Firebase project
- Android Studio or another supported Flutter development environment

### Setup

```bash
git clone https://github.com/naumansaeed0/scholar_path.git
cd scholar_path
flutter pub get
```

Configure the Firebase application for your own project before running. Do not commit private credentials or API keys.

```bash
flutter run
```

## Project context

Scholar Path was developed as a university project. The repository represents the application work and its current implementation; integrations and planned intelligent-learning features may evolve as development continues.

---

Built with Flutter by Nauman Saeed.
