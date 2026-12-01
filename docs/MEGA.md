# MEGA access

UniShelf exposes an optional MEGA screen that loads MEGA's official HTTPS web client at `https://mega.nz/fm`. Users authenticate directly with MEGA; UniShelf does not receive, log, or store a MEGA password or developer credential. WebView file access and mixed content are disabled.

This is account access through the official web client, not a native SDK sync implementation. Native MEGA file listing, upload/download, offline caching, and background sync require packaging the official MEGA C++ SDK and its JNI bindings, followed by device testing and license/dependency review. The app must not claim those capabilities until that package is integrated.
