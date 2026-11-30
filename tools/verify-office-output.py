#!/usr/bin/env python3
"""Independent checks on files produced by the real Android Office self-test.

A nonempty file is not sufficient: require the inserted text in saved OOXML,
a complete PDF container, and explicit load/render/reopen results.
"""
import argparse
import hashlib
import json
from pathlib import Path
import xml.etree.ElementTree as ET
import zipfile

TOKEN = "UniShelfSelfTestOK"


def verify(directory):
    directory = Path(directory)
    report = {}
    for line in (directory / "selftest-result.txt").read_text().splitlines():
        key, sep, value = line.partition("=")
        if sep:
            if key in report:
                raise ValueError("Duplicate result field: " + key)
            report[key] = value
    for key, expected in {"engine": "LibreOfficeKit", "load": "OK",
                          "documentType": "0", "reopened": "OK", "result": "PASS",
                          "pdfError": ""}.items():
        if report.get(key) != expected:
            raise ValueError(f"{key}: expected {expected!r}, got {report.get(key)!r}")
    if not 0 < int(report["tileNonWhite"]) <= 512 * 512:
        raise ValueError("Engine did not render visible document content")
    docx = directory / "selftest-out.docx"
    with zipfile.ZipFile(docx) as archive:
        if archive.testzip() is not None:
            raise ValueError("Corrupt DOCX ZIP entry")
        info = archive.getinfo("word/document.xml")
        if info.file_size > 4 * 1024 * 1024:
            raise ValueError("Self-test document XML exceeds fixture limit")
        xml = ET.fromstring(archive.read(info))
    text = "".join(xml.itertext())
    if TOKEN not in text:
        raise ValueError("Saved DOCX does not contain the inserted text")
    pdf = directory / "selftest-out.pdf"
    data = pdf.read_bytes()
    if not data.startswith(b"%PDF-") or not data.rstrip().endswith(b"%%EOF"):
        raise ValueError("PDF is missing its header or end marker")
    for key, path in (("docxBytes", docx), ("pdfBytes", pdf)):
        if int(report[key]) != path.stat().st_size:
            raise ValueError("Output byte count does not match " + key)
    if int(report["reopenedBytes"]) != docx.stat().st_size:
        raise ValueError("Reopened document does not match saved DOCX size")
    result = {
        "writer_edit_persisted": True,
        "pdf_container_complete": True,
        "scope": "Writer smoke test only; not full release acceptance",
        "files": {p.name: hashlib.sha256(p.read_bytes()).hexdigest() for p in (docx, pdf)},
    }
    (directory / "verified-output.json").write_text(json.dumps(result, indent=2) + "\n")
    return result


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory", type=Path)
    print(json.dumps(verify(parser.parse_args().directory), indent=2))
