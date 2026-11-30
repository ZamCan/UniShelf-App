#!/usr/bin/env python3
"""Verifier regression tests with synthetic fixtures, not native engine evidence."""
import importlib.util
from pathlib import Path
import tempfile
import unittest
import zipfile

spec = importlib.util.spec_from_file_location(
    "office_output", Path(__file__).with_name("verify-office-output.py"))
checker = importlib.util.module_from_spec(spec)
spec.loader.exec_module(checker)


class OutputValidationTest(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.directory = Path(self.temp.name)
        self.make_document("UniShelfSelfTestOK")
        (self.directory / "selftest-out.pdf").write_bytes(b"%PDF-1.4\nfixture\n%%EOF\n")
        self.report = {"engine": "LibreOfficeKit", "load": "OK", "documentType": "0",
                       "reopened": "OK", "result": "PASS", "pdfError": "",
                       "tileNonWhite": "100"}
        self.write_report()

    def make_document(self, text):
        with zipfile.ZipFile(self.directory / "selftest-out.docx", "w") as archive:
            archive.writestr("word/document.xml", '<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"><w:body><w:p><w:r><w:t>' + text + '</w:t></w:r></w:p></w:body></w:document>')

    def write_report(self):
        for key, name in (("docxBytes", "selftest-out.docx"),
                          ("reopenedBytes", "selftest-out.docx"),
                          ("pdfBytes", "selftest-out.pdf")):
            self.report[key] = str((self.directory / name).stat().st_size)
        (self.directory / "selftest-result.txt").write_text(
            "".join(f"{key}={value}\n" for key, value in self.report.items()))

    def test_validates_container_only_not_pdf_semantics(self):
        result = checker.verify(self.directory)
        self.assertTrue(result["writer_edit_persisted"])
        self.assertIn("Writer smoke test only", result["scope"])

    def test_rejects_export_without_edit(self):
        self.make_document("Original document text")
        self.write_report()
        with self.assertRaisesRegex(ValueError, "inserted text"):
            checker.verify(self.directory)

    def test_rejects_blank_tile(self):
        self.report["tileNonWhite"] = "0"
        self.write_report()
        with self.assertRaisesRegex(ValueError, "visible"):
            checker.verify(self.directory)

    def test_rejects_reported_pdf_error_even_with_output(self):
        self.report["pdfError"] = "filter failed"
        self.write_report()
        with self.assertRaisesRegex(ValueError, "pdfError"):
            checker.verify(self.directory)

    def test_rejects_truncated_pdf(self):
        (self.directory / "selftest-out.pdf").write_bytes(b"%PDF-1.4\n")
        self.write_report()
        with self.assertRaisesRegex(ValueError, "end marker"):
            checker.verify(self.directory)

    def test_rejects_stale_report(self):
        self.make_document("Changed bytes UniShelfSelfTestOK")
        with self.assertRaisesRegex(ValueError, "byte count"):
            checker.verify(self.directory)

    def test_rejects_conflicting_success_fields(self):
        with (self.directory / "selftest-result.txt").open("a") as stream:
            stream.write("result=FAIL\n")
        with self.assertRaisesRegex(ValueError, "Duplicate"):
            checker.verify(self.directory)


if __name__ == "__main__":
    unittest.main()
