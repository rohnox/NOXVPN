package app.vpnclient.core

import android.content.Context
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import org.json.JSONObject
import java.io.File
import java.security.KeyStore
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

/**
 * The last connection (sing-box config, Xray config, name), kept so Android's Always-on VPN
 * can start it after a reboot. Encrypted with an AES key that lives in the Android Keystore
 * and never leaves it; stored in no-backup storage (not copied by cloud backups).
 */
object SavedProfile {
    data class Profile(val config: String, val xray: String?, val name: String, val engine: String = "sing-box")

    private const val KEY_ALIAS = "saved-profile"
    private const val FILE = "last-profile.bin"

    private fun key(): SecretKey {
        val ks = KeyStore.getInstance("AndroidKeyStore").apply { load(null) }
        (ks.getKey(KEY_ALIAS, null) as? SecretKey)?.let { return it }
        val gen = KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, "AndroidKeyStore")
        gen.init(
            KeyGenParameterSpec.Builder(KEY_ALIAS, KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT)
                .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
                .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
                .setKeySize(256)
                .build(),
        )
        return gen.generateKey()
    }

    private fun file(context: Context) = File(context.noBackupFilesDir, FILE)

    fun save(context: Context, config: String, xray: String?, name: String, engine: String = "sing-box") {
        val json = JSONObject().put("config", config).put("name", name).apply {
            if (xray != null) put("xray", xray)
            if (engine != "sing-box") put("engine", engine)
        }
        val cipher = Cipher.getInstance("AES/GCM/NoPadding").apply { init(Cipher.ENCRYPT_MODE, key()) }
        val data = cipher.doFinal(json.toString().toByteArray(Charsets.UTF_8))
        val iv = cipher.iv
        val tmp = File(context.noBackupFilesDir, "$FILE.tmp")
        tmp.outputStream().use {
            it.write(iv.size)
            it.write(iv)
            it.write(data)
        }
        tmp.renameTo(file(context))
    }

    fun load(context: Context): Profile? {
        val f = file(context)
        if (!f.isFile) return null
        val bytes = f.readBytes()
        val ivLen = bytes[0].toInt()
        val iv = bytes.copyOfRange(1, 1 + ivLen)
        val cipher = Cipher.getInstance("AES/GCM/NoPadding").apply { init(Cipher.DECRYPT_MODE, key(), GCMParameterSpec(128, iv)) }
        val json = JSONObject(String(cipher.doFinal(bytes.copyOfRange(1 + ivLen, bytes.size)), Charsets.UTF_8))
        return Profile(
            json.getString("config"),
            json.optString("xray").takeIf { it.isNotBlank() },
            json.optString("name"),
            json.optString("engine").ifBlank { "sing-box" },
        )
    }

    fun clear(context: Context) {
        file(context).delete()
    }
}
