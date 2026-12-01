# Academic profile and organizer mode

The profile may optionally describe what the user studies. It is separate from authentication and may be skipped entirely.

## Program fields

- `role`: `student` or `organizer`.
- `programLevel`: `certificate`, `diploma`, `bachelor`, `master`, `doctorate`, `md`, `mbbs`, or `custom`.
- `programName`: user-entered title, institution, department, and country are optional.
- `startDate`, `expectedEndDate`, `currentYear`, `currentSemester`.
- `courses`: user-owned course records with code, title, credits, year, semester, color, and optional notes.
- `gradingScaleId`: selected grading scale; never assume one country's scale.

The app may ship a compact seed taxonomy for commonly recognized areas such as medicine, engineering, computing, business, education, law, sciences, arts, and social sciences. It must present this as a starting catalogue, allow search, and always allow custom programs and courses because names, codes, curricula, and credit systems vary globally. MD and MBBS are separate selectable program levels.

## Progression

The user can advance or edit year and semester boundaries. The app celebrates a new semester, new academic year, and completed year locally. A completed program does not silently delete courses or documents. After the configured end date or explicit completion action, the app offers `Switch to organizer mode`; it never changes role without a confirmation and an undo path.

Organizer mode keeps documents, folders, notes, library, media, and search available while hiding student-only prompts. The user can return to student mode and choose a new program at any time. Existing files remain owned by the same local profile.

## Privacy

Academic program, course, institution, progress, and preference metadata are optional personal data. Store only what the user elects to sync. Do not infer a medical or academic identity from document contents. If synced to Appwrite, profile rows remain owner-scoped and course records are separate rows or a bounded private payload with explicit permissions.
