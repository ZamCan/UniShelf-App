# UniShelf-App
UniShelf Android app releases (APKs) — offline-first university study workspace

## Current product direction (24 Dec 2026)

Read [Cross-device Office strategy](docs/CROSS_DEVICE_OFFICE_STRATEGY.md) and [Open-source engine reconnaissance](docs/OFFICE_ENGINE_RECONNAISSANCE.md) before engineering. Latest direction: Android targets native-capability offline Writer, Sheets and Slides, genuine DOCX/XLSX/PPTX creation and editing, PDF export and premium format-aware readers. Desktop handoff is optional, not a mobile limitation. Windows/Linux use installed compatible editors and managed save-back, with optional native engine evaluation later. Both devices guide users to verified installers. Preserve BookSpace, ResearchSpace, Field Reports and offline academic authoring.

The historical APK augmentation below is feasibility evidence, not the recovered Flutter app or a production build. Implement the expanded target in the original actual Flutter source and verify per format on real devices.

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
