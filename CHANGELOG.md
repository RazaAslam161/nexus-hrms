# Changelog

All notable changes to this project are documented here. The format is based on
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the project aims to
follow [Semantic Versioning](https://semver.org/).

## [Unreleased]

Production-hardening pass taking the app from "works on my machine" to
release-ready, tested, and safe to open-source.

### Security
- **Firestore rules**: closed a privilege-escalation hole (a new user could
  self-assign `superAdmin` on the `users` create path); scoped `users` and
  `performance` reads to owner/manager+; forced `leaves` create to `pending`;
  restricted project board writes to manager+ with validated progress; added a
  `togglesOwn()` guard so like/read-receipt/applicant arrays can't be
  overwritten; bound pulse/gig creation to the authoring user.
- **Auth**: enforce `isActive` (deactivated accounts can no longer sign in);
  stop silently re-creating deleted user docs; per-route RBAC guard in the
  router; clear error messaging.
- **Config**: Firebase config and signing material are git-ignored with
  committed `.example` templates; release builds use a real keystore.
- **Observability**: global error handling (`runZonedGuarded` + framework/platform
  hooks) funnelling to a logger and Firebase Crashlytics (release only), including
  the Crashlytics Gradle plugin - without it, release builds crashed at startup
  with "Crashlytics build ID is missing". Verified on a physical device.

### Fixed
- Project failed to compile due to a stray token in `app_theme.dart`.
- Payslip PDF crash on short user ids; currency now formatted with separators
  and decimals; salary inputs validated with a confirm step.
- Leave apply rejects overlaps/invalid dates; approve/reject are transactional
  and pending-only; admin approve/reject and applicant moves are awaited with
  error feedback.
- Avatar capture clamped (size + encoded-length guard) to respect Firestore's
  1 MB document limit; `markAllRead` no longer needs an unshipped index.
- `autoSeed` of demo data restricted to debug builds.

### Added
- Test suite (`mocktail`, `fake_cloud_firestore`): ~87% line coverage on the
  tested business-logic files (RBAC, validators, formatters, leave/attendance/
  payroll repositories, user model).
- Firestore offline persistence with a bounded cache.
- Tooling/docs: stricter `analysis_options.yaml`, `ARCHITECTURE.md`, README,
  CONTRIBUTING, SECURITY, CODE_OF_CONDUCT, issue/PR templates, GitHub Actions CI.

### Changed
- Performance reviews and recruitment job-posting ship **read-only** in v1
  (dead write paths removed).

### Known limitations / roadmap
- Firebase **App Check** is documented but not yet wired.
- Deferred: attendance server-side timestamps, department-scoped announcement
  reads, fuller leave-balance accounting, pulse recipient picker, applicant to job
  foreign key, i18n and accessibility passes.
