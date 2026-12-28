# UniShelf academic workspaces — implementation handoff

Read [Engineering Specification](ENGINEERING_SPEC.md) and the [Dart foundation README](../README.md). These files define two sidebar workspaces and one shared document pipeline.

**Latest 24 Dec 2026 product decision:** read [cross-device Office strategy](../../docs/CROSS_DEVICE_OFFICE_STRATEGY.md) and [open-source engine reconnaissance](../../docs/OFFICE_ENGINE_RECONNAISSANCE.md). Full offline mobile Writer, Sheets and Slides are the intended target; real DOCX/XLSX/PPTX reading, creation, editing, saving and PDF export, not a viewer-only ceiling. Reuse one actual local format engine with shared adapters and preserve academic data. Desktop uses installed Office-compatible editors with safe save-back; computer continuation is optional. Inspect and clone official candidate repositories selectively as specified, pin versions, evaluate licenses and measure runtime before integration. Execute §2A and §2B acceptance gates in stages; no superficial Dart reconstruction, server dependency, fake editing, duplicative file-format engines or removing verified features. Reciprocal install guidance and file handoff must reflect real verified packages and transfers.

## 0. Verify the actual checkout
- Inspect the current Git status, instructions and working branch; preserve changes already present.
- Confirm the shipping Flutter source by locating its root pubspec.yaml, app entry point, real sidebar and Android app identity. The app GitHub repo historically held APK/recovery tooling; do not treat any pubspec in the additive researchspace package as proof the shipping app has been recovered.
- Use `feature/chatgpt-plugin` as the combined engineering branch; it already inherits the original feature/researchspace-foundation package. Read the [Unified Academic Engineering Master Prompt](../../docs/ACADEMIC_CONNECT_MASTER_PROMPT.md) for the coordinated app and plugin development, migration, safety and acceptance rules. Run dart analyze and both verification tools. Bring the package into the correct Flutter checkout. If that checkout is unavailable, keep progressing in the package or an isolated demo and report the exact integration blocker. No APK modification, replacement of DeskSuite, or unrelated rewrite.
- Keep main and published builds untouched. Show proposed changes and verification before merge/release.

## 1. First two real vertical slices
A. ResearchSpace: open from sidebar; write Methodology before Summary in a Computing proposal; prefill course profile and override one field; import/edit one synthetic paragraph with a date and measurement; exclude a private marker; persist offline and restart; preview; export and reopen DOCX and PDF.

B. Field Reports: open its own sidebar entry; create three fictional placement days offline; attach and exclude a dummy image; distinguish a personally performed task from an observation and an externally reported claim; group selected entries by skill; preview and export. Check exact dates/captions and no invented supervisor approval.

Implement stable models, storage migration tests, and an immutable snapshot. Add keyboard/mobile and install/launch checks before layout polish. Source adapters return provenance and understandable errors, not fabricated text. Use fake data only for tests.

## 2. Shared design and research quality
- Implement all named style descriptors with eligible-document rules; render and verify genuine typography, layout, figure and tonal differences in batches before exposing them. Start with one formal, one visual and one handwritten-note style. Always maintain a known-safe style.
- Simulate 10 distinct profiles and 10 new documents per profile, then the local week rollover. Verify per-profile variation, deduplication, project reopening, re-export, rubric-constrained eligibility and pinned versions. Test manual override and a missing style pack.
- Test one useful chart, one confirmed flow and one prose case. Reject mixed-unit charts, unsupported causal arrows and invented figures. Test empty content, missing sources, interrupted export, duplicated file names, OCR corruption, denied permissions, discarded file selections, oversized files and export in airplane mode.
- Verify the independent PDF viewer and Word reader see the same section order, anchors, citations, numbering, and excluded-content boundaries. Use readable screens, grayscale and RTL checks. Record the exact build and which paths passed on emulator versus real device.

## 3. Optional language model pack
Build and measure the rules baseline first. Starter pack milestone: English, Kiswahili and Arabic on independently reviewed examples, a rights register, non-overlapping author/source splits, and measured size/latency/memory. Test that deleting the pack does not break writing or export. Validate French and Chinese separately later. Put heavy AI review behind the student’s explicit sharing choice. Report whether training actually happened.

## Definition of done
Deliver source, local test results, small fictional exports, evidence for the two sidebar flows, and a release checklist marking each criterion Implemented, Verified, or Blocked. No production claim without the device/export checks, no trained-model claim from heuristic or synthetic output, and no silent update of an installed package.
