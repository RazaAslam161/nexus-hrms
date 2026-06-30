# NEXUS HRMS (Mobile)

A role-based **Human Resource Management System** for mobile, built with Flutter
and Firebase. Employees and HR/management get a single app with five role
portals - Super Admin, HR Admin, Manager, Employee and Recruiter - each seeing
only the modules their role and permissions allow.

> Package: `advanced_hrms_mobile` - Targets: Android & iOS

## Features

- **Auth & RBAC** - email/password auth with five roles and a permission catalog;
  navigation and routes are gated per role, enforced again by Firestore rules.
- **Attendance** - daily check-in/check-out with duplicate protection.
- **Leave** - apply (with overlap/date validation) and admin approve/reject.
- **Payroll** - admins generate payslips (validated, with a confirm step);
  employees view and export their payslips as PDF.
- **Org** - employee and department management.
- **Engagement** - announcements, notices, holidays, pulse/recognition, internal
  gigs, projects (Kanban), notifications (FCM).
- **Performance & Recruitment** - read-only/preview in v1 (see [Roadmap](#roadmap)).

## Screenshots

| Dashboard | Employees | Attendance |
| --- | --- | --- |
| ![Dashboard](docs/screenshots/dashboard.png) | ![Employee directory](docs/screenshots/employees.png) | ![Attendance monitor](docs/screenshots/attendance.png) |

## Tech stack

| Area | Choice |
| --- | --- |
| UI | Flutter (Material, dark theme) |
| State | Riverpod (`flutter_riverpod` 3.x) |
| Routing | `go_router` |
| Backend | Firebase Auth, Cloud Firestore, Cloud Messaging |
| Crash reporting | Firebase Crashlytics |
| PDF | `pdf` + `printing` |
| Tests | `flutter_test`, `mocktail`, `fake_cloud_firestore` |

See [ARCHITECTURE.md](ARCHITECTURE.md) for the layering and data-flow overview.

## Getting started

### Prerequisites

- Flutter SDK (Dart `^3.12.2`) - run `flutter doctor` and resolve any issues.
- A Firebase project (Auth + Firestore enabled).
- The FlutterFire CLI: `dart pub global activate flutterfire_cli`.

### 1. Install dependencies

```bash
flutter pub get
```

### 2. Configure Firebase (not committed)

Firebase config is environment-specific and **git-ignored**. Generate your own:

```bash
flutterfire configure
```

This creates `lib/firebase_options.dart`, `android/app/google-services.json` and
`ios/Runner/GoogleService-Info.plist` for your project. Templates of what these
look like are committed as `*.example`. Firebase API keys are client identifiers
(not secrets), but keep them out of source and lock them down in the Google Cloud
console + enable App Check for production.

### 3. Deploy Firestore security rules

The app has no server tier - `firestore.rules` is the security boundary. Deploy
it to your project:

```bash
firebase deploy --only firestore:rules,firestore:indexes
```

### 4. Run

```bash
flutter run
```

## Testing

```bash
flutter test            # run all unit/repository tests
flutter test --coverage # writes coverage/lcov.info
```

Business logic (RBAC, validators, repositories, mappers) is covered ~87%.
See the **Manual QA checklist** in [CONTRIBUTING.md](CONTRIBUTING.md).

## Building for release

**Android** - configure signing first (see `android/key.properties.example`),
then:

```bash
flutter build appbundle --release
```

**iOS** - open `ios/Runner.xcworkspace` in Xcode, set the team/signing, then:

```bash
flutter build ipa --release
```

## Roadmap

Shipped read-only / deferred for a future release:

- Performance reviews and job-posting authoring UIs (read-only/preview today).
- Firebase **App Check** (attestation).
- Attendance server-side timestamps, department-scoped announcement reads,
  richer leave-balance accounting, pulse recipient picker, i18n & a11y passes.

See [CHANGELOG.md](CHANGELOG.md) for details.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). Security issues: see [SECURITY.md](SECURITY.md).

## License

[MIT](LICENSE) © 2026 Raza Aslam
