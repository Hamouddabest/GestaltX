# GestaltX

GestaltX is an iOS device-information and property-list utility.

## Current features
- Device model, system name, and iOS version display.
- Import, edit, validate, and export property-list files selected by the user.
- In-app activity console.
- GitHub Actions workflow that builds and packages an **unsigned** iOS IPA.

## Build on GitHub
1. Open the **Actions** tab.
2. Select **Build GestaltX (unsigned IPA)**.
3. Choose **Run workflow**.
4. When the run finishes, open its summary and download the `GestaltX-unsigned-IPA` artifact.

The IPA is unsigned. It must be signed with a valid signing method before iOS can install it.

## Security and iOS limitations
GestaltX uses documented app-level APIs and user-selected files. It does not escape the iOS app sandbox, access private system files, or modify protected MobileGestalt values. The property-list editor only edits files the user explicitly imports.
