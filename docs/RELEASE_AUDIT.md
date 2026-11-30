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

- The original editable Flutter project is absent. The existing home/navigation UX cannot be safely redesigned from compiled Dart AOT resources.
- Physical ARM64 and Fire OS execution has not been demonstrated. The emulator uses x86_64 with ARM64 native translation.
- Full Writer, Calc, and Impress acceptance coverage is not present; the automated native test is a Writer smoke test.
- OCR, geometric document-boundary detection, perspective correction, crop handles, and PDF multi-page assembly are not implemented by the current scanner activity.
- Nearby peer-to-peer transfer is not implemented. The tested transport is Android's share/content-URI mechanism.
- Production signing identity, Google OAuth, Drive, Appwrite, and per-user Notion credentials are not configured. Credentials must be supplied through release secrets.
- The latest emulator workflow attempts failed during hosted-runner KVM setup before APK execution; this is infrastructure failure, not application evidence.

## Security observations

- Scanner and share activities must remain explicitly scoped to content URIs; do not add filesystem-path or network-address inputs.
- Production builds must use non-debuggable configuration, release signing, least-privilege permissions, and a privacy disclosure for camera and document data.
- SAF persistable grants should be revoked when a destination is removed. Temporary `.part` files must be cleaned on startup.
- Do not ship a placeholder OAuth client or developer-owned Notion credential.

The app should be called a debug/integration build until the outstanding items above are tested on a real supported Android device and the release credentials are configured.
