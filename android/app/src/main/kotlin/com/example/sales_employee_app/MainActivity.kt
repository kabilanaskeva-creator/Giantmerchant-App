package com.example.sales_employee_app

import android.Manifest
import android.app.Activity
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.OpenableColumns
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val CHANNEL = "giant_merchants/media_permission"
        private const val REQ_MEDIA_PERMISSION = 1001
        private const val REQ_PICK_IMAGE = 1002
        private const val PERM_READ_MEDIA_IMAGES = "android.permission.READ_MEDIA_IMAGES"
        private const val PERM_READ_MEDIA_VISUAL_USER_SELECTED =
            "android.permission.READ_MEDIA_VISUAL_USER_SELECTED"
    }

    private var pendingResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "pickPaymentProofImage") {
                    if (pendingResult != null) {
                        result.error("BUSY", "Another image picker request is active.", null)
                        return@setMethodCallHandler
                    }
                    pendingResult = result
                    ensurePermissionAndPickImage()
                } else {
                    result.notImplemented()
                }
            }
    }

    private fun hasImagePermission(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) return true
        if (Build.VERSION.SDK_INT >= 34) {
            return checkSelfPermission(PERM_READ_MEDIA_IMAGES) == PackageManager.PERMISSION_GRANTED ||
                checkSelfPermission(PERM_READ_MEDIA_VISUAL_USER_SELECTED) == PackageManager.PERMISSION_GRANTED
        }
        if (Build.VERSION.SDK_INT == Build.VERSION_CODES.TIRAMISU) {
            return checkSelfPermission(PERM_READ_MEDIA_IMAGES) == PackageManager.PERMISSION_GRANTED
        }
        return checkSelfPermission(Manifest.permission.READ_EXTERNAL_STORAGE) ==
            PackageManager.PERMISSION_GRANTED
    }

    private fun ensurePermissionAndPickImage() {
        if (hasImagePermission()) {
            launchImagePicker()
            return
        }
        val permission = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            PERM_READ_MEDIA_IMAGES
        } else {
            Manifest.permission.READ_EXTERNAL_STORAGE
        }
        requestPermissions(arrayOf(permission), REQ_MEDIA_PERMISSION)
    }

    private fun launchImagePicker() {
        val intent = Intent(Intent.ACTION_GET_CONTENT).apply {
            type = "image/*"
            addCategory(Intent.CATEGORY_OPENABLE)
        }
        startActivityForResult(
            Intent.createChooser(intent, "Select Payment Proof"),
            REQ_PICK_IMAGE,
        )
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != REQ_MEDIA_PERMISSION) return

        val granted = grantResults.any { it == PackageManager.PERMISSION_GRANTED } || hasImagePermission()
        if (granted) {
            launchImagePicker()
        } else {
            val callback = pendingResult
            pendingResult = null
            callback?.error(
                "PERMISSION_DENIED",
                "Storage/media permission is required to upload payment proof.",
                null,
            )
        }
    }

    @Suppress("DEPRECATION")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != REQ_PICK_IMAGE) return

        val callback = pendingResult
        pendingResult = null
        if (callback == null) return

        if (resultCode == Activity.RESULT_OK && data?.data != null) {
            callback.success(resolveDisplayName(data.data!!))
        } else {
            callback.success("")
        }
    }

    private fun resolveDisplayName(uri: Uri): String {
        contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)
            ?.use { cursor ->
                if (cursor.moveToFirst()) {
                    val idx = cursor.getColumnIndex(OpenableColumns.DISPLAY_NAME)
                    if (idx >= 0) {
                        val name = cursor.getString(idx)
                        if (!name.isNullOrBlank()) return name
                    }
                }
            }
        return uri.lastPathSegment?.substringAfterLast('/')?.takeIf { it.isNotBlank() }
            ?: "payment_proof.jpg"
    }
}
