package com.studycompanion.study_companion.blocker

import android.os.Handler
import android.os.Looper

/**
 * One-way event bridge from the service (or plugin) to Dart.
 *
 * The listener is installed by [BlockerPlugin] while a Flutter engine is
 * attached and cleared in `dispose()`. If the activity is gone the event is
 * simply dropped; the persistent notification still tells the user what
 * happened. Delivery is posted to the main looper because MethodChannel calls
 * must run on the platform thread.
 */
internal object BlockerEvents {
    private val mainHandler = Handler(Looper.getMainLooper())

    @Volatile
    private var listener: ((Map<String, Any?>) -> Unit)? = null

    fun setListener(value: ((Map<String, Any?>) -> Unit)?) {
        listener = value
    }

    fun emit(type: String, message: String) {
        val target = listener ?: return
        mainHandler.post { target(mapOf("type" to type, "message" to message)) }
    }
}
