# UniShelf V2 release audit

Audit basis: repository `main`, commits through `9b6bd93`, original APK augmentation workflow, native Java compilation, and GitHub Actions structural/runtime evidence.

## Verified

- Original package identity `com.unishelf.app` is preserved in the augmentation build.
- LibreOfficeKit runtime loads in the API 35 emulator, renders a Writer document, persists a DOCX edit, reopens it, and exports PDF. The successful runtime evidence is from run `46522172801`.
- Native Java sources compile against Android API 35.
- APK structure checks verify `classes2.dex`, the arm64 LibreOffice native library, Office assets, package identity, and APK signature validity.
- Android share receiver accepts one or multiple content URIs and writes atomically to Received, semester folders, or a user-selected SAF folder.
- Embedded Camera2 activity captures pages without launching an external camera and writes original plus offline grayscale/contrast-enhanced copies.
- No private keys, OAuth client secrets, Appwrite API keys, or Notion tokens are present in the tracked source.

## Not verified / release blockers

- The original editable Flutter project is absent from the repository and local source search. The recovered APK is real and includes Flutter AOT (`libapp.so`), Flutter engine, ML Kit OCR native code, and scanner model assets, but AOT code cannot reliably reconstruct maintainable Dart source. The existing home/navigation UX cannot be safely redesigned from compiled Dart AOT resources.
- Physical ARM64 and Fire OS execution has not been demonstrated. The emulator uses x86_64 with ARM64 native translation.
- Full Writer, Calc, and Impress acceptance coverage is not present; the automated native test is a Writer smoke test.
- The recovered baseline APK does contain bundled ML Kit OCR models (`assets/mlkit-google-ocr-models/**`), `libmlkit_google_ocr_pipeline.so`, and compiled strings for `google_mlkit_text_recognizer`, `DOCSCAN_DETECT_MODULE_ID`, `DOCSCAN_CROP_MODULE_ID`, and `DOCSCAN_ENHANCE_MODULE_ID`. These prove the baseline app packages OCR/document-scan components, but execution and the editable Dart integration cannot be verified from the AOT binary alone. The native augmentation scanner currently does not call that pipeline.
- The recovered baseline APK contains compiled UI strings for `Share nearby`, `Receive nearby`, `pick_nearby`, and `.ushelfpkg` export. This establishes that a nearby-sharing flow exists in the compiled baseline, but its protocol and runtime behavior cannot be audited or modified without the original Flutter source. The newly added native receiver uses Android share/content-URI transport.
- Production signing identity, Google OAuth, Drive, Appwrite, and per-user Notion credentials are not configured. Credentials must be supplied through release secrets.
- The latest emulator workflow attempts failed during hosted-runner KVM setup before APK execution; this is infrastructure failure, not application evidence.

## Security observations

- Scanner and share activities must remain explicitly scoped to content URIs; do not add filesystem-path or network-address inputs.
- Production builds must use non-debuggable configuration, release signing, least-privilege permissions, and a privacy disclosure for camera and document data.
- SAF persistable grants should be revoked when a destination is removed. Temporary `.part` files must be cleaned on startup.
- Do not ship a placeholder OAuth client or developer-owned Notion credential.

The app should be called a debug/integration build until the outstanding items above are tested on a real supported Android device and the release credentials are configured.

## Security audit snapshot (2026-11-30)

- Secret scan of tracked source: no private-key blocks, OAuth tokens, Appwrite keys, Notion tokens, or Google API keys found.
- Baseline APK identity and checksum were verified by `tools/audit-baseline-apk.py`.
- The baseline declares INTERNET, media-read, foreground-service, wake-lock, advertising-ID, and `REQUEST_INSTALL_PACKAGES` permissions. These are inherited from the original APK and require product/privacy review before Amazon submission; they are not proof that every permission is needed by the final build.
- The augmentation manifest now sets `usesCleartextTraffic=false` and makes `ScannerActivity` non-exported. Share receiving remains exported because Android shares require an exported receiver; it accepts content URIs and does not accept filesystem paths or network addresses.
- Emulator runtime evidence is still unavailable for the latest build because the hosted runner failed at KVM setup before APK execution. The build and structural verification job passed.
