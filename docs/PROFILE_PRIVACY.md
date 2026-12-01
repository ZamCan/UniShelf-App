# User profile and Appwrite storage

UniShelf may collect a minimal profile after explicit account consent. The profile is owned by the authenticated Appwrite user and stored in a private Appwrite TablesDB row. Google OAuth is used only to establish the user's Appwrite session; UniShelf stores the provider's verified primary email and provider identifier, not an OAuth access token or password.

Recommended `profiles` table fields:

- `userId` — Appwrite user ID; immutable owner key.
- `email` — verified primary OAuth email, encrypted at rest by Appwrite and visible only to the owner and explicitly authorized service administrators.
- `linkedProviders` — up to five provider records containing provider name (`google`, `onedrive`, `mega`, or other configured provider), the provider account email, and connection status. Store no token or secret.
- `providerCount` — count of successfully linked provider accounts, derived from `linkedProviders`.
- `displayName` — optional user-provided name.
- `photoUrl` — optional provider avatar URL; do not copy the image without consent.
- `provider` — `google`, `email`, or another configured provider.
- `createdAt`, `updatedAt`, `lastSeenAt` — server timestamps.
- `consentVersion`, `consentedAt` — privacy-consent record.
- `semesterCount` — user-selected academic semester count.
- `theme` and `setupPreferences` — non-sensitive UI and setup preferences.
- `recentDocuments` — bounded list of document IDs, types, names, and last-opened timestamps only; never document content or access URLs.

Rows must use owner permissions: read/update/delete for `Role.user(userId)` only. Do not use `Role.any()`. Documents, notes, document contents, Drive tokens, MEGA sessions, Notion tokens, OAuth refresh tokens, API keys, and passwords must not be stored in this profile row. Provider email addresses are still personal data and must remain owner-scoped, minimized, and deletable. Provider tokens belong in platform secure storage or a server-side vault and must be revocable.

The repository has no Appwrite endpoint, project ID, database/table ID, OAuth client ID, or API key. Those values must be supplied as release secrets/environment configuration before enabling network writes. Until then, profile collection remains disabled and core offline features remain independent of Appwrite.
