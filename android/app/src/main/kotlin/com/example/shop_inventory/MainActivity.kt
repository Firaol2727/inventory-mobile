package com.stockroom.inventory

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
  private val channelName = "shop_inventory/secure_storage"
  private val prefsName = "shop_inventory_secure"
  private val tokenKey = "access_token"
  private val keyAlias = "shop_inventory_token_key"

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
          else -> result.notImplemented()
        }
      } catch (error: Exception) {
        result.error("secure_storage", "Could not access secure token storage", error.message)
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

  private fun writeToken(value: String) {
    val cipher = Cipher.getInstance("AES/GCM/NoPadding")
    cipher.init(Cipher.ENCRYPT_MODE, encryptionKey())
    val encrypted = cipher.doFinal(value.toByteArray(Charsets.UTF_8))
    val bytes = cipher.iv + encrypted
    getSharedPreferences(prefsName, MODE_PRIVATE).edit().putString(tokenKey, Base64.encodeToString(bytes, Base64.NO_WRAP)).apply()
  }

  private fun readToken(): String? {
    val stored = getSharedPreferences(prefsName, MODE_PRIVATE).getString(tokenKey, null) ?: return null
    val bytes = Base64.decode(stored, Base64.NO_WRAP)
    if (bytes.size < 13) return null
    val iv = bytes.copyOfRange(0, 12)
    val encrypted = bytes.copyOfRange(12, bytes.size)
    val cipher = Cipher.getInstance("AES/GCM/NoPadding")
    cipher.init(Cipher.DECRYPT_MODE, encryptionKey(), GCMParameterSpec(128, iv))
    return String(cipher.doFinal(encrypted), Charsets.UTF_8)
  }
}
