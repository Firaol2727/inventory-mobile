package com.koo.app

import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Build
import android.os.Bundle
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.Base64
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.android.FlutterActivity
import io.flutter.plugin.common.MethodChannel
import java.security.KeyStore
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

class MainActivity : FlutterActivity() {
  private val channelName = "koo/secure_storage"
  private val prefsName = "koo_secure"
  private val tokenKey = "access_token"
  private val keyAlias = "koo_token_key"

  override fun onCreate(savedInstanceState: Bundle?) {
    super.onCreate(savedInstanceState)
    createSalesChannel()
  }

  /** Channel for "your staff made a sale" notifications (Android 8+), shown in the phone's settings. */
  private fun createSalesChannel() {
    if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
    val channel = NotificationChannel("sales", getString(R.string.sales_channel_name), NotificationManager.IMPORTANCE_HIGH)
    channel.description = getString(R.string.sales_channel_description)
    getSystemService(NotificationManager::class.java).createNotificationChannel(channel)
  }

  override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine)
    MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName).setMethodCallHandler { call, result ->
      try {
        when (call.method) {
          "readToken" -> result.success(readToken())
          "writeToken" -> {
            val value = call.arguments as? String
            if (value == null) result.error("invalid_token", "Token must be text", null)
            else { writeToken(value); result.success(null) }
          }
          "deleteToken" -> { getSharedPreferences(prefsName, MODE_PRIVATE).edit().remove(tokenKey).apply(); result.success(null) }
          // Generic encrypted key/value storage (used for the optional app-lock PIN).
          "read" -> result.success(readEncrypted(itemKey(call.argument<String>("key"))))
          "write" -> {
            val value = call.argument<String>("value")
            if (value == null) result.error("invalid_value", "Value must be text", null)
            else { writeEncrypted(itemKey(call.argument<String>("key")), value); result.success(null) }
          }
          "delete" -> { getSharedPreferences(prefsName, MODE_PRIVATE).edit().remove(itemKey(call.argument<String>("key"))).apply(); result.success(null) }
          else -> result.notImplemented()
        }
      } catch (error: Exception) {
        result.error("secure_storage", "Could not access secure storage", error.message)
      }
    }
  }

  private fun encryptionKey(): SecretKey {
    val keyStore = KeyStore.getInstance("AndroidKeyStore").apply { load(null) }
    (keyStore.getKey(keyAlias, null) as? SecretKey)?.let { return it }
    val generator = KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, "AndroidKeyStore")
    generator.init(KeyGenParameterSpec.Builder(keyAlias, KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT)
      .setBlockModes(KeyProperties.BLOCK_MODE_GCM).setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE).setRandomizedEncryptionRequired(true).build())
    return generator.generateKey()
  }

  private fun itemKey(key: String?): String {
    require(key != null && Regex("^[a-z_]{1,40}$").matches(key)) { "Invalid storage key" }
    return "item_$key"
  }

  private fun writeToken(value: String) = writeEncrypted(tokenKey, value)

  private fun readToken(): String? = readEncrypted(tokenKey)

  private fun writeEncrypted(prefKey: String, value: String) {
    val cipher = Cipher.getInstance("AES/GCM/NoPadding")
    cipher.init(Cipher.ENCRYPT_MODE, encryptionKey())
    val encrypted = cipher.doFinal(value.toByteArray(Charsets.UTF_8))
    val bytes = cipher.iv + encrypted
    getSharedPreferences(prefsName, MODE_PRIVATE).edit().putString(prefKey, Base64.encodeToString(bytes, Base64.NO_WRAP)).apply()
  }

  private fun readEncrypted(prefKey: String): String? {
    val stored = getSharedPreferences(prefsName, MODE_PRIVATE).getString(prefKey, null) ?: return null
    val bytes = Base64.decode(stored, Base64.NO_WRAP)
    if (bytes.size < 13) return null
    val iv = bytes.copyOfRange(0, 12)
    val encrypted = bytes.copyOfRange(12, bytes.size)
    val cipher = Cipher.getInstance("AES/GCM/NoPadding")
    cipher.init(Cipher.DECRYPT_MODE, encryptionKey(), GCMParameterSpec(128, iv))
    return String(cipher.doFinal(encrypted), Charsets.UTF_8)
  }
}
