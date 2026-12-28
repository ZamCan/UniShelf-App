# UniShelf Engineering Instructions

Before modifying this repository, read [Unified Academic Engineering Master Prompt](docs/ACADEMIC_CONNECT_MASTER_PROMPT.md), [ResearchSpace engineering specification](researchspace/docs/ENGINEERING_SPEC.md), [implementation handoff](researchspace/docs/IMPLEMENTATION_HANDOFF.md), and [cross-device Office strategy](docs/CROSS_DEVICE_OFFICE_STRATEGY.md).

- Keep app and Academic Connect MCP/plugin development together on `feature/chatgpt-plugin`. `main` is stable production. Do not create an additional permanent branch. The legacy ResearchSpace branch is transitional; retire it only after its work and active task references are safely preserved and the owner confirms removal.
- Preserve original source, assets, engine implementations, signed package identity, student data and offline operation. Confirm the actual shipping source; do not mistake reusable modules for a completed native app.
- Implement and test real end-to-end functionality and code-enforced authorization, consent, academic integrity and provenance guards. Never claim a feature, model, build, release or service has been verified if it has not.
- Innovate proactively within the owner's requirements, accessibility, student autonomy and low-cost constraints. Do not add paid AI API calls, secret values, unauthorized uploads or publication. Show reproducible evidence and obtain owner approval before production promotion.
