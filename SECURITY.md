# Security Policy

## Reporting a vulnerability

Please report security issues **privately** - do not open a public issue.

Email **razaaslam5096@gmail.com** with:

- a description of the issue and its impact,
- steps to reproduce (or a proof of concept),
- the affected version/commit.

You'll get an acknowledgement within a few business days. Please give us a
reasonable window to fix the issue before any public disclosure.

## Security model

This app talks to Firebase directly and has no server tier, so
**`firestore.rules` is the authoritative access-control boundary.** Client-side
role/permission checks (navigation, route guards) are for UX only and must not be
relied on for security.

When changing data access:

- Never relax a Firestore rule to make a feature work - fix the data model or the
  client query instead.
- Keep role as the source of truth; do not trust client-supplied role/permission
  fields beyond what the rules enforce.
- Firebase API keys are client identifiers, not secrets, but should still be
  restricted in the Google Cloud console and protected with App Check in
  production.

## Supported versions

This project is pre-1.0; security fixes are applied to `main`.
