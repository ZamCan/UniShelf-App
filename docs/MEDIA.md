# UniShelf media handling

Common images, audio, and video files use a native media activity. Images use an aspect-fit viewer, video uses Android VideoView controls, and audio uses MediaPlayer play/pause controls. Content URIs receive temporary read permission. Codec support depends on the Android device; DRM, unsupported codecs, and malformed files are reported as unsupported. Office documents remain routed to LibreOfficeKit.
