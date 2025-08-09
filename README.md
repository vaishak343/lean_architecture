# Lean Architecture

A streamlined, efficient implementation of clean architecture principles for Flutter applications. This architecture prioritizes simplicity while maintaining separation of concerns and testability.

## 🎯 Overview

Lean Architecture strips away the complexity often found in traditional clean architecture implementations while preserving the core benefits:

- Clear separation of concerns
- Testable business logic
- Flexible data layer supporting multiple sources
- Scalable feature-based organization

## 📁 Project Structure

```
lib/
├── core/                                 # Shared utilities and services
│   ├── di/
│   │   └── locator.dart                  # Dependency injection setup
│   ├── services/
│   │   ├── local_storage_service.dart    # Local data persistence
│   │   ├── rest_client.dart              # REST API client
│   │   └── graphql_client.dart           # GraphQL client
│   └── errors/
│       └── failure.dart                  # Centralized error handling
│
├── features/                             # Feature-based organization
│   └── todo/                            # Example feature
│       ├── data/                        # Data layer
│       │   ├── models/
│       │   │   └── todo_model.dart       # API/Database models (DTOs)
│       │   ├── sources/
│       │   │   ├── todo_local_source.dart    # Local data source
│       │   │   ├── todo_rest_source.dart     # REST API source
│       │   │   └── todo_graphql_source.dart  # GraphQL source
│       │   ├── repositories/
│       │   │   ├── todo_repository.dart      # Repository interface
│       │   │   └── todo_repository_impl.dart # Repository implementation
│       │   └── mappers/
│       │       └── todo_mapper.dart          # Data transformation
│       │
│       ├── logic/                       # Business logic layer
│       │   ├── todo.dart                # Domain entity
│       │   └── todo_controller.dart     # Business logic controller
│       │
│       ├── bloc/                        # State management
│       │   ├── todo_bloc.dart
│       │   ├── todo_event.dart
│       │   └── todo_state.dart
│       │
│       └── ui/                          # Presentation layer
│           └── todo_screen.dart
│
├── main.dart                            # App entry point
└── app.dart                            # App configuration
```

## 🏗️ Architecture Layers

### Core Layer

Contains shared utilities, services, and configurations used across features.

### Data Layer

- **Models**: Data transfer objects for API and database interactions
- **Sources**: Concrete implementations for data retrieval (REST, GraphQL, local storage)
- **Repositories**: Abstraction layer that coordinates between different data sources
- **Mappers**: Transform data between different representations

### Logic Layer

- **Entities**: Pure business objects representing core concepts
- **Controllers**: Encapsulate business logic and use cases

### Presentation Layer

- **BLoC**: State management for reactive UI updates
- **UI**: Flutter widgets and screens

## 🚀 Quick Start

### Creating a New Feature

Use the provided script to scaffold a new feature with all necessary files and folders:

```bash
# Set your feature name
FEATURE=your_feature_name

# Create feature structure
mkdir -p lib/features/$FEATURE/{data/{models,sources,repositories,mappers},logic,bloc,ui} && \
touch \
  lib/features/$FEATURE/data/models/${FEATURE}_model.dart \
  lib/features/$FEATURE/data/sources/${FEATURE}_local_source.dart \
  lib/features/$FEATURE/data/sources/${FEATURE}_rest_source.dart \
  lib/features/$FEATURE/data/sources/${FEATURE}_graphql_source.dart \
  lib/features/$FEATURE/data/repositories/${FEATURE}_repository.dart \
  lib/features/$FEATURE/data/repositories/${FEATURE}_repository_impl.dart \
  lib/features/$FEATURE/data/mappers/${FEATURE}_mapper.dart \
  lib/features/$FEATURE/logic/${FEATURE}.dart \
  lib/features/$FEATURE/logic/${FEATURE}_controller.dart \
  lib/features/$FEATURE/bloc/${FEATURE}_bloc.dart \
  lib/features/$FEATURE/bloc/${FEATURE}_event.dart \
  lib/features/$FEATURE/bloc/${FEATURE}_state.dart \
  lib/features/$FEATURE/ui/${FEATURE}_screen.dart

# Create corresponding test structure
mkdir -p test/features/$FEATURE/{bloc,logic,ui} && \
touch \
  test/features/$FEATURE/bloc/${FEATURE}_bloc_test.dart \
  test/features/$FEATURE/logic/${FEATURE}_controller_test.dart \
  test/features/$FEATURE/ui/${FEATURE}_screen_test.dart
```

### Example Usage

```bash
# Create a user management feature
FEATURE=user

# Run the script above with FEATURE=user
# This will create all necessary files for a user feature
```

## 🧪 Testing Strategy

Each layer has corresponding test files:

- **BLoC tests**: Test state management and user interactions
- **Logic tests**: Test business logic and use cases
- **UI tests**: Test widget behavior and user interface

## 📋 Dependencies

This architecture works well with common Flutter packages:

- `flutter_bloc` - State management
- `get_it` - Dependency injection
- `dio` - HTTP client
- `graphql_flutter` - GraphQL client
- `shared_preferences` / `hive` - Local storage

## 🎯 Benefits

- **Lean**: Minimal boilerplate while maintaining clean architecture principles
- **Scalable**: Easy to add new features using the provided script
- **Testable**: Clear separation enables comprehensive unit testing
- **Flexible**: Supports multiple data sources (REST, GraphQL, local)
- **Maintainable**: Feature-based organization keeps related code together

## 🤝 Contributing

1. Follow the established folder structure
2. Write tests for new features
3. Keep business logic in the logic layer
4. Use the repository pattern for data access
5. Maintain clear separation between layers
