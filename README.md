# FocusFlow

FocusFlow is a premium Pomodoro Timer application built with Flutter, focusing on clean architecture, smooth animations, and productivity tracking.

## Architecture

This project uses **Clean Architecture** combined with **BLoC** (Business Logic Component) for state management.

- **Presentation Layer**: Widgets, BLoCs, Pages.
- **Domain Layer**: Entities, UseCases (optional for simplicity here), Repository Interfaces.
- **Data Layer**: Repository Implementations, Data Sources (Hive, IAP).

## Features

- **Standard Timer**: 25/5 intervals.
- **Premium Features**:
    - Advanced Statistics (Charts).
    - Custom Durations.
    - Ambient Sounds.
    - AMOLED Dark Mode.

## Getting Started

1.  `flutter pub get`
2.  `flutter run`
