# UniShelf-App
UniShelf Android app releases (APKs) — offline-first university study workspace

## Current product direction (24 Dec 2026)

Read [Cross-device Office strategy](docs/CROSS_DEVICE_OFFICE_STRATEGY.md) before further engineering. Android requires an integrated Writer for real DOCX editing and PDF export, plus premium offline native format-aware readers for spreadsheets, presentations, PDFs and other verified formats. Desktop handoff is for advanced editing, never required just to read a supported document. Desktop uses installed compatible Office editors and verified save-back. Both devices guide users to the appropriate verified installers. Existing academic workspaces remain native.

This supersedes the three-editor product direction below for future production development; the APK augmentation is historical experimental evidence, not the recovered Flutter app or a release.

## Historical UniShelf V2 Office augmentation

This branch adds a genuine, fully offline LibreOfficeKit editor to the
published UniShelf 1.0.0 arm64-v8a APK without changing the original Flutter
home screen, resources, `classes.dex`, branding or data.

The editor is exposed as **UniShelf Office** through Android's Open/Share
targets and through `unishelf://office?type=writer|calc|impress`. It supports
real DOCX/XLSX/PPTX, ODF, legacy Office formats, text/CSV/RTF and PDF import,
plus editing, Save/Save As, PDF export and printing.

Read `docs/OFFICE.md` for the exact engine version/checksums, supported
formats, privacy model, build instructions and limitations. `docs/VERIFICATION.md`
records the native engine evidence and the on-device verification workflow.

The included build is debug-signed because the original release signing key is
not available. It cannot update the existing release-signed app in place; no
production release is published from this work.
