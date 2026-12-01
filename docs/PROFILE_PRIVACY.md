# User profile and Appwrite storage

UniShelf may collect a minimal profile after explicit account consent. The profile is owned by the authenticated Appwrite user and stored in a private Appwrite TablesDB row. Google OAuth is used only to establish the user's Appwrite session; UniShelf stores the provider's verified primary email and provider identifier, not an OAuth access token or password.

Recommended `profiles` table fields:

- `userId` — Appwrite user ID; immutable owner key.
- `email` — verified primary email, encrypted at rest by Appwrite and visible only to the owner and explicitly authorized service administrators.
- `displayName` — optional user-provided name.
- `photoUrl` — optional provider avatar URL; do not copy the image without consent.
- `provider` — `google`, `email`, or another configured provider.
- `createdAt`, `updatedAt`, `lastSeenAt` — server timestamps.
- `consentVersion`, `consentedAt` — privacy-consent record.

Rows must use owner permissions: read/update/delete for `Role.user(userId)` only. Do not use `Role.any()`. Documents, notes, Drive tokens, MEGA sessions, Notion tokens, and OAuth refresh tokens must not be stored in this profile row. Provider tokens belong in platform secure storage or a server-side vault and must be revocable.

The repository has no Appwrite endpoint, project ID, database/table ID, OAuth client ID, or API key. Those values must be supplied as release secrets/environment configuration before enabling network writes. Until then, profile collection remains disabled and core offline features remain independent of Appwrite.
