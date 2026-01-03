# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Development Commands

### Core Commands
```bash
# Run the app
flutter run

# Install dependencies
flutter pub get

# Add new dependency
flutter pub add <package>

# Build for production
flutter build apk              # Android APK
flutter build appbundle        # Android App Bundle
flutter build ipa              # iOS IPA

# Run tests (when tests are added)
flutter test

# Code analysis
flutter analyze

# Format code
dart format .
```

### Code Generation Commands
This project includes a custom generator tool at `tools/generator.dart` for scaffolding features:

```bash
# Create a new feature with complete boilerplate
dart tools/generator.dart feature <feature_name>

# Create a Cubit (simple state management)
dart tools/generator.dart cubit <feature> <cubit_name>

# Create a BLoC (complex state management with events)
dart tools/generator.dart bloc <feature> <bloc_name>

# Create a page in a feature
dart tools/generator.dart page <feature> <page_name>

# Create a shared widget
dart tools/generator.dart widget <widget_name>

# Create a domain service
dart tools/generator.dart service <feature> <service_name>
```

**Important**: After generating features with pages, routes are automatically injected into:
- `lib/routes/route_names.dart` (route constants)
- `lib/routes/app_router.dart` (route definitions)

## Architecture Overview

This Flutter password manager follows **Clean Architecture** with **BLoC pattern** for state management.

### Layer Structure

```
┌─────────────────────────────────────────┐
│         Presentation Layer              │
│  (UI Pages, Widgets, BLoC/Cubit)        │
└─────────────────────────────────────────┘
                  ↓
┌─────────────────────────────────────────┐
│            Domain Layer                 │
│  (Entities, Repository Interfaces)      │
└─────────────────────────────────────────┘
                  ↓
┌─────────────────────────────────────────┐
│             Data Layer                  │
│  (Models, Data Sources, Repositories)   │
└─────────────────────────────────────────┘
```

### Data Flow
```
UI → Cubit/BLoC → Repository Interface → Repository Implementation → Data Source → Local Database (Hive)
                              ↓
                        Encryption Service
```

## Key Technologies

- **State Management**: flutter_bloc (Cubit for simple state, BLoC for complex flows)
- **Navigation**: go_router (type-safe, declarative routing)
- **Local Storage**: Hive (encrypted key-value database)
- **Dependency Injection**: GetIt (service locator pattern)
- **Networking**: Dio (HTTP client with interceptors)
- **Encryption**: encrypt package (AES-128 CBC for demonstration)
- **Functional Error Handling**: fpdart (Either<Failure, T>)

## Feature Structure

Each feature is organized with Clean Architecture layers:

```
lib/features/<feature_name>/
├── cubit/                    # State management
│   ├── <feature>_cubit.dart
│   └── <feature>_state.dart
├── domain/                   # Business logic
│   ├── entities/
│   │   └── <feature>_entity.dart
│   └── repositories/
│       └── <feature>_repository.dart
├── data/                     # Data access
│   ├── datasources/
│   │   └── <feature>_local_datasource.dart
│   ├── models/
│   │   └── <feature>_model.dart
│   └── repositories/
│       └── <feature>_repository_impl.dart
└── ui/                       # Presentation
    ├── pages/
    │   └── <feature>_page.dart
    └── widgets/
        └── <feature>_widget.dart
```

## State Management Patterns

### When to Use Cubit vs BLoC
- **Cubit**: Simple state (toggles, filters, counters)
- **BLoC**: Complex flows (authentication, multi-step forms, need event history)

### State Pattern
All states must extend `Equatable` and implement `props`:

```dart
abstract class FeatureState extends Equatable {
  const FeatureState();
  @override
  List<Object> get props => [];
}

class FeatureLoading extends FeatureState {}
class FeatureLoaded extends FeatureState {
  final DataItem data;
  const FeatureLoaded(this.data);
  @override
  List<Object> get props => [data];
}
class FeatureError extends FeatureState {
  final String message;
  const FeatureError(this.message);
  @override
  List<Object> get props => [message];
}
```

## Dependency Injection

Service locator is configured in `lib/core/di/service_locator.dart`:

```dart
// Core services (lazy singletons)
sl.registerLazySingleton(() => EncryptionService());
sl.registerLazySingleton(() => LocalDatabaseService());

// Repositories (lazy singletons)
sl.registerLazySingleton<PasswordsRepository>(
  () => PasswordsRepositoryImpl(sl()),
);

// Cubits/BLoCs (factory - new instance each time)
sl.registerFactory(() => PasswordsListCubit(
  repository: sl(),
  encryptionService: sl(),
));
```

**Usage in UI**:
```dart
BlocProvider(
  create: (context) => sl<PasswordsListCubit>()..loadData(),
  child: /* child widget */,
)
```

## Navigation

Routes are defined in `lib/routes/app_router.dart` using go_router:

```dart
// Navigate to a route
context.go(RouteNames.passwords);

// Navigate with parameters
context.go('/passwords/:id', extra: passwordEntity);

// Go back
context.pop();
```

Route constants are defined in `lib/routes/route_names.dart` and auto-generated when using the generator tool.

## Error Handling

Use the **Either<Failure, T>** pattern from fpdart for functional error handling:

```dart
// In repository
@override
Future<Either<Failure, List<PasswordEntity>>> getPasswords() async {
  try {
    final models = await localDataSource.getPasswords();
    return Right(models.map((m) => m.toEntity()).toList());
  } on ServerException catch (e) {
    return Left(ServerFailure(e.message));
  }
}

// In Cubit
Future<void> loadPasswords() async {
  emit(PasswordsListLoading());
  final result = await repository.getPasswords();
  result.fold(
    (failure) => emit(PasswordsListError(failure.message)),
    (passwords) => emit(PasswordsListLoaded(passwords)),
  );
}
```

## Shared Components

### Widgets
- `AppButton` - Button with loading state
- `AppTextField` - Text field with validation
- `LoadingIndicator` - Loading state indicator
- `ErrorView` - Error display with retry

### Utilities
- `Validators` - Common form validators (email, password, phone)
- Context extensions in `lib/core/extensions/context_extension.dart`:
  - `context.pop()` - Navigation
  - `context.showSnackBar()` - Show snackbar
  - `context.isMobile` / `context.isTablet` - Screen size detection

## Security Architecture

**Current Implementation** (for demonstration):
- Local-only storage with Hive
- AES-128 CBC encryption with static key
- Base64 encoding for storage

**Production Considerations**:
- Implement master password derivation (PBKDF2, scrypt, or Argon2)
- Use platform Keychain (iOS) or Keystore (Android) for encryption keys
- Add biometric authentication
- Implement secure backup/sync with end-to-end encryption

## Code Quality Standards

### Linting
- Uses `very_good_analysis` package
- Configuration in `analysis_options.yaml`
- Run `flutter analyze` before committing

### Formatting
- Run `dart format .` to format code
- Follow Dart style guide

### Import Organization
```dart
// 1. Flutter SDK
import 'package:flutter/material.dart';

// 2. Third-party packages
import 'package:flutter_bloc/flutter_bloc.dart';

// 3. Core
import '../../../core/theme/app_colors.dart';

// 4. Domain
import '../../domain/entities/password_entity.dart';

// 5. Data
import '../data/models/password_model.dart';
```

## Testing

Currently, no tests exist in the codebase. When adding tests:

```bash
# Run all tests
flutter test

# Run specific test file
flutter test test/features/passwords_test.dart

# Run with coverage
flutter test --coverage
```

Test structure should mirror the feature structure:
- Unit tests for Cubits/BLoCs
- Widget tests for pages and widgets
- Integration tests for complete flows

## Current Features

1. **Passwords** - Core password management with encryption
2. **Generator** - Password generation tool
3. **Audit** - Password security analysis (weak, reused, old)
4. **Onboarding** - First-time user setup
5. **Home** - Dashboard with bottom navigation

## Important Patterns

### Repository Pattern
Always depend on repository interfaces (domain layer), not implementations:

```dart
// In Cubit/BLoC
class PasswordsListCubit {
  final PasswordsRepository repository;  // Interface, not implementation
  // ...
}
```

### Feature Independence
Features should not import from other features' data layers. Use repository interfaces for cross-feature communication.

### Naming Conventions
- Entities: `XxxEntity` (e.g., `PasswordEntity`)
- Repositories: `XxxRepository` (interface), `XxxRepositoryImpl` (implementation)
- Data Sources: `XxxLocalDataSource`, `XxxRemoteDataSource`
- Cubits: `XxxCubit`, `XxxState`
- BLoCs: `XxxBloc`, `XxxEvent`, `XxxState`
- Pages: `XxxPage`
- Widgets: `XxxWidget` or `XxxCard`

## Generator Tool Notes

The generator tool (`tools/generator.dart`) automatically:
- Creates complete feature folder structure
- Adds route constants to `lib/routes/route_names.dart`
- Injects routes into `lib/routes/app_router.dart` (for pages)
- Generates sample implementations as reference

**After generating a feature**:
1. Implement repository methods in data layer
2. Add the repository to `service_locator.dart`
3. Update UI pages with your specific design
4. Add encryption/decryption logic if handling sensitive data
