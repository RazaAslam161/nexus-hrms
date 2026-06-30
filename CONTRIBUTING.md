# Contributing to NEXUS HRMS

Thanks for contributing! This guide covers local setup, conventions, and the
checks your change must pass.

## Local setup

1. Install the Flutter SDK and run `flutter doctor`.
2. `flutter pub get`
3. Configure Firebase for your own project: `flutterfire configure`
   (generates the git-ignored `lib/firebase_options.dart` and native config).
4. `flutter run`

## Before you open a PR

Run these locally - CI runs the same checks:

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test --coverage
```

- `flutter analyze` must be clean (the project uses a curated strict lint set in
  `analysis_options.yaml`; `avoid_print` is an error).
- Add/adjust tests for any logic you change. Repositories take an injectable
  `FirebaseFirestore`, so test them with `fake_cloud_firestore`.
- If you change `firestore.rules`, describe the access change in the PR and,
  ideally, add rules tests (`@firebase/rules-unit-testing`).

## Commit messages - Conventional Commits

Use [Conventional Commits](https://www.conventionalcommits.org/):

```
<type>(<scope>): <summary>

<body - what & why; note any behavior change>
```

Types: `feat`, `fix`, `refactor`, `test`, `docs`, `chore`, `ci`, `perf`.
Example: `fix(leave): reject overlapping leave requests`.

## Branching & review

- Branch off `main`: `feat/...`, `fix/...`, `chore/...`.
- Open a PR; keep it focused and small where possible.
- **Branch protection (recommended on `main`):** require a PR, at least one
  approving review, and passing CI; disallow force-pushes and direct pushes.

## Security & access model

The app talks to Firebase directly, so **`firestore.rules` is the security
boundary** - client-side role checks are UX only. Never weaken a rule to make a
feature "work"; fix the data model or the client query instead. See
[SECURITY.md](SECURITY.md).

## Manual QA checklist

Until end-to-end coverage grows, sanity-check these before a release:

**RBAC / routing**
- For each role, the bottom nav matches the role's allowed modules.
- As an employee, deep-linking to `/employees`, `/departments`, `/analytics`
  redirects home; `/payroll` shows your payslips (not the admin screen).
- A newly registered account lands as `employee`.

**Auth / session**
- Wrong/unknown/weak/invalid/duplicate email show friendly errors.
- Killing the network mid-login shows a network error, no crash.
- Deactivating a user (`isActive=false`) signs them out on next resume.

**Leave / attendance**
- End-before-start and overlapping leave are rejected; approve-then-approve fails.
- Double check-in and check-out-without-check-in are rejected.

**Payroll**
- Non-numeric/negative salary input is rejected; deductions > base+bonus blocked;
  the confirm dialog shows correct net pay; PDF opens on Android and iOS.

**Platform**
- Android 13+ notification permission prompt; iOS camera/photo permission prompt.
- Offline: list screens show loading/empty/error, not infinite spinners.
