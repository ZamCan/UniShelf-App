# Notes and Notion boundaries

UniShelf Notes is an offline native workspace. Notes are stored under the application private files directory using atomic replacement. Each note has a title, folder, body, update timestamp, checklist insertion, search, delayed autosave, and a user-selected document attachment URI. No account or network is needed.

Notion is a separate optional connector. The APK contains no Notion client secret and never uses a developer account. A production connector needs an HTTPS OAuth gateway owned by the app operator: it keeps the Notion client secret server-side, exchanges each user authorization code, stores tokens securely server-side, and exposes only minimum page read/write operations.

Before enabling it, configure a Notion public integration, register the redirect URI with the gateway, restrict scopes, validate state/CSRF and token expiry, isolate accounts, enforce rate limits, and check page permissions. Native notes remain the source of truth and must never be blocked by a Notion outage.

## OpenStax Library

The optional UniShelf Library activity opens the OpenStax subjects catalog inside an Android WebView. When a supported book link is downloaded, Android DownloadManager stores it in UniShelf's app-specific Library directory. The Downloaded books action lists those files for later opening. The catalog requires network access; existing downloaded files remain local.

OpenStax content remains governed by OpenStax licensing and attribution requirements. The app should display the source URL and preserve attribution when distributing downloaded books.
