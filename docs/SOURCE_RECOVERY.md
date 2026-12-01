# Flutter source recovery

The original Flutter project is required to make exact UI changes. A release
APK is useful for preserving identity and behavior, but Flutter release builds
contain an AOT snapshot (`lib/*/libapp.so`) rather than the original Dart
files. Decompilation can recover strings, assets, package metadata, and native
interfaces; it cannot reliably recreate the original widget tree or source.

## Repeatable local collection

Run the evidence collector against the preserved APK:

```bash
python3 tools/recover-flutter-evidence.py \
  /root/unishelf-artifacts/baseline/UniShelf-arm64-v8a.apk \
  /root/unishelf-artifacts/flutter-recovery \
  --search-root /root --search-root /tmp
```

It preserves the APK by SHA-256, extracts Flutter assets and AOT libraries,
records any debug symbols/source maps, inventories local `pubspec.yaml`
projects, and records available `flutter`, `dart`, `jadx`, `apktool`, `aapt2`,
`apksigner`, and `readelf` tools in `recovery-report.json`.

## Recovery sources to check

1. GitHub repositories, private repositories, branches, tags, releases,
   Actions artifacts, caches, and workflow workspaces owned by the developer.
2. Local workspaces and backups, including Termux shared storage and exported
   ZIP/TAR archives. Search for `pubspec.yaml`, `lib/**/*.dart`, `android/`,
   and `.git` history.
3. Flutter build directories containing `app.dill`, `kernel_blob.bin`,
   `snapshot_blob.bin`, `libapp.so`, or symbol files. These are useful for
   evidence and limited diagnostics, but do not replace source control.
4. The original developer machine or backup service. This is the only reliable
   route to exact Dart source if no authorized repository or archive exists.

Do not commit recovered private credentials, signing keys, OAuth secrets,
keystores, user databases, or tokens. Preserve the original APK unchanged and
record checksums before any augmentation.

## Current search result

The authorized GitHub search was performed against both UniShelf repositories:

* `ZamCan/UniShelf-App` contains release APK workflows, native augmentation sources, and recovery tooling. Its branches and release assets contain no `pubspec.yaml`, Dart tree, source archive, or Flutter project.
* `ZamCan/UniShelf` is the website repository. Its tree contains Next.js website files and no Flutter project, Dart files, Android project, or source archive.
* Releases expose only `UniShelf-arm64-v8a.apk`, `UniShelf-armeabi-v7a.apk`, and the separate AI pack ZIP. No editable source artifact is published.
* The shared Android download locations contain the same `UniShelf-arm64-v8a.apk`; its preserved SHA-256 is `f67f918ad2e7f615f8a344dfd84f3aff7e05187ad763963258f3998084613902`.

`DeskSuite` was found locally and has a separate repository, package identity, branding, and application name. It is intentionally excluded from UniShelf source recovery and must not be substituted for the missing UniShelf project.
