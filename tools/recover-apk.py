#!/usr/bin/env python3
"""Preserve and inspect an owner-supplied APK without modifying it."""
import argparse
import hashlib
import json
from pathlib import Path, PurePosixPath
import shutil
import stat
import struct
import subprocess
import zipfile


def sha256(path):
    with Path(path).open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def elf_info(data):
    if data[:6] != b"\x7fELF\x02\x01":
        raise ValueError("Expected a little-endian ELF64 shared library")
    machine = struct.unpack_from("<H", data, 18)[0]
    phoff = struct.unpack_from("<Q", data, 32)[0]
    entsize, count = struct.unpack_from("<HH", data, 54)
    if entsize < 56 or phoff + count * entsize > len(data):
        raise ValueError("Invalid ELF program header table")
    loads = []
    for i in range(count):
        kind, flags, offset, vaddr, _, filesz, memsz, align = struct.unpack_from(
            "<IIQQQQQQ", data, phoff + i * entsize)
        if offset + filesz > len(data):
            raise ValueError("ELF segment extends beyond the file")
        if kind == 1:
            loads.append({"offset": offset, "vaddr": vaddr, "align": align})
    if not loads:
        raise ValueError("ELF has no load segments")
    return {"machine": machine, "load_segments": loads,
            "elf_16k_compatible": all(s["align"] >= 16384 and
                                     s["offset"] % 16384 == s["vaddr"] % 16384 for s in loads)}


def recover(apk, output, aapt2, apksigner):
    output.mkdir(parents=True, exist_ok=True)
    digest = sha256(apk)
    preserved = output / apk.name
    if preserved.exists():
        if sha256(preserved) != digest:
            raise ValueError("Existing preserved APK differs; use a new output directory")
    else:
        shutil.copyfile(apk, preserved)
    report = {"apk": apk.name, "sha256": digest, "bytes": apk.stat().st_size,
              "zip_integrity": False, "signature_verified": False, "files": [],
              "scope": "Static APK inspection, not Android functional testing"}
    with zipfile.ZipFile(preserved) as z:
        if len(z.namelist()) != len(set(z.namelist())):
            raise ValueError("Duplicate APK paths")
        if sum(i.file_size for i in z.infolist()) > 2 * 1024**3:
            raise ValueError("APK expansion exceeds 2 GiB inspection limit")
        for info in z.infolist():
            name = PurePosixPath(info.filename)
            if name.is_absolute() or ".." in name.parts or "\\" in info.filename:
                raise ValueError("Unsafe APK path")
            if stat.S_ISLNK(info.external_attr >> 16):
                raise ValueError("APK contains a symlink")
        if z.testzip() is not None:
            raise ValueError("Corrupt APK ZIP entry")
        report["zip_integrity"] = True
        for info in z.infolist():
            if info.is_dir():
                continue
            data = z.read(info)
            item = {"path": info.filename, "bytes": len(data),
                    "sha256": hashlib.sha256(data).hexdigest()}
            if info.filename.startswith("lib/") and info.filename.endswith(".so"):
                item["elf"] = elf_info(data)
            report["files"].append(item)
            if info.filename.startswith(("assets/", "lib/", "res/")) or info.filename in (
                    "AndroidManifest.xml", "resources.arsc", "classes.dex"):
                target = output / "extracted" / info.filename
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_bytes(data)
    for name, command in {
        "badging.txt": [aapt2, "dump", "badging", str(preserved)],
        "manifest.txt": [aapt2, "dump", "xmltree", "--file", "AndroidManifest.xml", str(preserved)],
        "signature.txt": [apksigner, "verify", "--verbose", "--print-certs", str(preserved)],
    }.items():
        result = subprocess.run(command, capture_output=True, text=True, check=True)
        (output / name).write_text(result.stdout + result.stderr)
    report["signature_verified"] = True
    (output / "inventory.json").write_text(json.dumps(report, indent=2) + "\n")
    (output / "SHA256SUMS").write_text(digest + "  " + preserved.name + "\n")
    print(json.dumps({key: value for key, value in report.items() if key != "files"}, indent=2))
    print("Native libraries:", [x["path"] for x in report["files"] if "elf" in x])
    return report


if __name__ == "__main__":
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("apk", type=Path)
    p.add_argument("output", type=Path)
    p.add_argument("--aapt2", required=True)
    p.add_argument("--apksigner", required=True)
    args = p.parse_args()
    recover(args.apk, args.output, args.aapt2, args.apksigner)
