package app.vpnclient.core

import androidx.core.content.FileProvider

/** Dedicated FileProvider for in-app APK updates (avoids manifest-merger conflicts with plugins). */
class UpdateFileProvider : FileProvider()
