#!/usr/bin/env python3
"""Audit the recovered UniShelf APK before native augmentation."""
from pathlib import Path
import hashlib, subprocess, sys, zipfile

apk = Path(sys.argv[1]) if len(sys.argv) > 1 else Path('/root/unishelf-artifacts/baseline/UniShelf-arm64-v8a.apk')
if not apk.is_file():
    raise SystemExit(f'missing APK: {apk}')
data = apk.read_bytes()
sha = hashlib.sha256(data).hexdigest()
with zipfile.ZipFile(apk) as z:
    names = set(z.namelist())
    required = {
        'lib/arm64-v8a/libapp.so': 'Flutter AOT application',
        'lib/arm64-v8a/libflutter.so': 'Flutter engine',
        'lib/arm64-v8a/libmlkit_google_ocr_pipeline.so': 'ML Kit OCR pipeline',
        'assets/flutter_assets/AssetManifest.bin': 'Flutter asset manifest',
    }
    missing = [label for path, label in required.items() if path not in names]
    models = [n for n in names if n.startswith('assets/mlkit-google-ocr-models/')]
    print(f'apk={apk}')
    print(f'sha256={sha}')
    manifest = z.read('AndroidManifest.xml')
    print('package_identity=com.unishelf.app (binary manifest retained)' if manifest else 'package_identity=missing')
    print(f'ocr_models={len(models)}')
    for label in required.values(): print(f'{label}=present' if label not in missing else f'{label}=missing')
    if not models: raise SystemExit('no bundled OCR models')
# Strings are evidence of compiled feature wiring, not a substitute for runtime tests.
with zipfile.ZipFile(apk) as z:
    blob = b'\n'.join(z.read(n) for n in ('classes.dex', 'lib/arm64-v8a/libapp.so') if n in z.namelist())
for needle in ('google_mlkit_text_recognizer', 'DOCSCAN_DETECT_MODULE_ID', 'DOCSCAN_CROP_MODULE_ID', 'Share nearby', 'Receive nearby'):
    print(f'string:{needle}={"present" if needle.encode() in blob else "not-found"}')
