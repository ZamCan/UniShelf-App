#!/usr/bin/env python3
"""Collect reproducible evidence useful when recovering a missing Flutter tree.

This tool preserves the APK, inventories local source candidates and Git
metadata, extracts Flutter assets/AOT libraries, and records whether debug
symbols or source maps are present. It deliberately does not claim that a
Flutter AOT snapshot can be converted back into the original Dart source.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import zipfile


SOURCE_MARKERS = {
    "pubspec.yaml", "analysis_options.yaml", "lib", "android", "ios",
    "web", "windows", "macos", "linux", "test",
}
APK_MARKERS = ("assets/flutter_assets/", "lib/arm64-v8a/libapp.so",
               "lib/armeabi-v7a/libapp.so", "lib/x86_64/libapp.so")


def digest(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()


def command(*args: str) -> str | None:
    try:
        result = subprocess.run(args, text=True, capture_output=True, check=False)
    except OSError:
        return None
    return (result.stdout + result.stderr).strip() or None


def git_info(path: Path) -> dict[str, object]:
    if not (path / ".git").exists():
        return {}
    return {
        "remote": command("git", "-C", str(path), "remote", "get-url", "origin"),
        "head": command("git", "-C", str(path), "rev-parse", "HEAD"),
        "branches": command("git", "-C", str(path), "branch", "-a"),
        "recent_commits": command("git", "-C", str(path), "log", "-8", "--oneline"),
        "tracked_flutter_markers": command(
            "git", "-C", str(path), "ls-files", "--", "pubspec.yaml", "lib", "android", "ios"
        ),
    }


def source_candidates(roots: list[Path]) -> list[dict[str, object]]:
    found = []
    seen: set[Path] = set()
    for root in roots:
        if not root.exists():
            continue
        for marker in root.rglob("pubspec.yaml"):
            project = marker.parent.resolve()
            if project in seen:
                continue
            seen.add(project)
            found.append({
                "path": str(project),
                "pubspec_sha256": digest(marker),
                "has_dart": any(project.rglob("*.dart")),
                "git": git_info(project),
            })
    return found


def apk_evidence(apk: Path, output: Path) -> dict[str, object]:
    output.mkdir(parents=True, exist_ok=True)
    preserved = output / apk.name
    if preserved.exists() and digest(preserved) != digest(apk):
        raise SystemExit(f"refusing to overwrite different preserved APK: {preserved}")
    if not preserved.exists():
        shutil.copy2(apk, preserved)
    extracted = output / "extracted"
    extracted.mkdir(exist_ok=True)
    evidence: dict[str, object] = {
        "path": str(apk), "bytes": apk.stat().st_size,
        "sha256": digest(apk), "zip_entries": 0, "flutter_assets": [],
        "aot_libraries": [], "source_maps": [], "debug_symbols": [],
        "strings": [],
    }
    with zipfile.ZipFile(preserved) as archive:
        names = archive.namelist()
        evidence["zip_entries"] = len(names)
        for name in names:
            if any(name.startswith(prefix) for prefix in APK_MARKERS):
                target = extracted / name
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_bytes(archive.read(name))
            if name.startswith("assets/flutter_assets/"):
                evidence["flutter_assets"].append(name)
            if name.endswith("libapp.so"):
                evidence["aot_libraries"].append(name)
            if name.endswith((".symbols", ".sym", ".map", ".dill")) or "debug" in name.lower():
                evidence["debug_symbols"].append(name)
            if name.endswith((".map", ".json")) and "source" in name.lower():
                evidence["source_maps"].append(name)
        blob = b""
        for name in names:
            if name in {"classes.dex", "assets/flutter_assets/AssetManifest.bin"} or name.endswith("libapp.so"):
                blob += archive.read(name)
        needles = (b"UniShelf", b"unishelf", b"Home", b"Scanner", b"Google Drive",
                   b"OneDrive", b"Notion", b"course", b"semester")
        evidence["strings"] = [needle.decode() for needle in needles if needle in blob]
    return evidence


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("apk", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--search-root", action="append", type=Path, default=[])
    args = parser.parse_args()
    if not args.apk.is_file():
        raise SystemExit(f"missing APK: {args.apk}")
    roots = args.search_root or [Path("/root"), Path("/tmp")]
    report = {
        "scope": "Static recovery evidence; not original Dart source recovery",
        "source_candidates": source_candidates(roots),
        "apk": apk_evidence(args.apk, args.output),
        "tooling": {name: command(name, "--version") for name in
                    ("flutter", "dart", "jadx", "apktool", "aapt2", "apksigner", "readelf")},
        "limits": [
            "Flutter release AOT contains compiled machine code, not recoverable original Dart files.",
            "Exact source recovery requires an authorized repository, archive, CI workspace, or developer backup.",
            "APK assets, strings, manifest, native libraries, and package identity remain recoverable evidence.",
        ],
    }
    args.output.mkdir(parents=True, exist_ok=True)
    (args.output / "recovery-report.json").write_text(json.dumps(report, indent=2) + "\n")
    print(json.dumps({
        "apk_sha256": report["apk"]["sha256"],
        "source_candidates": len(report["source_candidates"]),
        "aot_libraries": report["apk"]["aot_libraries"],
        "flutter_assets": len(report["apk"]["flutter_assets"]),
        "report": str(args.output / "recovery-report.json"),
    }, indent=2))


if __name__ == "__main__":
    main()
