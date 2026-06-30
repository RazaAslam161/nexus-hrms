# Architecture

NEXUS HRMS is a Flutter app with a Firebase backend. There is **no server tier** -
the app talks to Firebase (Auth, Cloud Firestore, Cloud Messaging) directly from
the client, so **`firestore.rules` is the entire backend trust boundary** and is
treated as production code (see `firestore.rules`).

## Layers

The code follows a feature-first, clean-architecture layout under `lib/`:

```
lib/
  core/            # cross-cutting: theme, routing, rbac, errors, services, utils, observability
  shared/widgets/  # reusable UI components
  features/<name>/
    domain/        # entities + repository interfaces (pure Dart, no Flutter/Firebase)
    data/          # repository implementations + datasources + models (Firestore <-> entity)
    presentation/  # pages + Riverpod providers/notifiers
```

State management is **Riverpod**; navigation is **go_router**.

## Data flow

```
Widget (ConsumerWidget)
   to  ref.watch(provider)                       # presentation/providers
     to  Repository (domain interface)           # data/repositories
       to  FirebaseFirestore / FirebaseAuth      # injected, so it can be faked in tests
```

Repositories accept an optional `FirebaseFirestore` (and `FirebaseAuth`) in their
constructor; the providers inject `ref.watch(firestoreProvider)`. This is what
makes the data layer unit-testable with `fake_cloud_firestore`.

## Access control (RBAC)

`lib/core/rbac/rbac.dart` is the single source of truth for roles
(`superAdmin/admin/manager/employee/recruiter`), the permission catalog, the
per-role defaults, and the navigation catalog. It is pure Dart and unit-tested.

Two layers enforce access:

1. **Client** - `MainShell` and the `go_router` redirect use
   `navItemsForUser` / `canAccessSlug` so a user only sees and can only navigate
   to what their role+permissions allow.
2. **Server (authoritative)** - `firestore.rules` independently enforces read/write
   access. The client checks are UX; the rules are the security boundary.

## Error handling & observability

All uncaught errors (framework, platform, and zone) funnel through
`AppLogger` (`lib/core/observability/app_logger.dart`), installed in `main()` via
`runZonedGuarded` + `FlutterError.onError` + `PlatformDispatcher.onError`.
`AppLogger.onError` forwards to **Firebase Crashlytics** (release builds only).

## Configuration & secrets

Firebase config (`lib/firebase_options.dart`, `android/app/google-services.json`)
is **git-ignored** and generated per-environment with `flutterfire configure`;
`.example` templates are committed. Android release signing reads from a
git-ignored `android/key.properties` (template: `key.properties.example`).

## Tests

`test/` mirrors `lib/`. Pure logic (RBAC, validators, formatters) is unit-tested
directly; repositories are tested against `fake_cloud_firestore`. Run with
`flutter test --coverage`.
