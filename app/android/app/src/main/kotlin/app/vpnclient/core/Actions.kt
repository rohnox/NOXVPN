package app.vpnclient.core

import android.content.Context

/**
 * Intent action names. They start with the application id (the package name at run time), so the
 * id from brand/brand.yaml is the only place that decides it. Nothing else is spelled out in code.
 */
object Actions {
    fun of(context: Context, name: String): String = "${context.packageName}.$name"
}
