package com.doodhhisaab.milkledger

import android.content.ActivityNotFoundException
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.util.Log
import androidx.activity.result.contract.ActivityResultContracts
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

private const val TAG = "DoodhHisaabUpi"

class MainActivity : FlutterFragmentActivity() {
    /** The Flutter call waiting for the UPI app to return. */
    private var pendingUpiResult: MethodChannel.Result? = null

    private val upiLauncher =
        registerForActivityResult(ActivityResultContracts.StartActivityForResult()) { result ->
            val reply = pendingUpiResult ?: return@registerForActivityResult
            pendingUpiResult = null
            reply.success(
                mapOf(
                    "resultCode" to result.resultCode,
                    "response" to readUpiResponse(result.data),
                ),
            )
        }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "doodh_hisaab/upi")
            .setMethodCallHandler { call, result ->
                if (call.method != "pay") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val uri = call.argument<String>("uri")
                if (uri == null || !uri.startsWith("upi://")) {
                    result.error("bad_uri", "A upi:// link is required.", null)
                    return@setMethodCallHandler
                }
                if (pendingUpiResult != null) {
                    result.error("busy", "A UPI payment is already open.", null)
                    return@setMethodCallHandler
                }
                val intent = Intent(Intent.ACTION_VIEW, Uri.parse(uri))
                // resolveActivity() only sees apps whose UPI filter is marked
                // "default", and several UPI apps' filters are not, so list
                // every handler instead.
                val handlers = upiHandlerCount(intent)
                Log.i(TAG, "UPI apps that can take the payment: $handlers")
                // With one app or none, open the link directly: Android then
                // reports for itself whether anything can open it. A chooser
                // would open even when nothing can, and hide that.
                val launch = if (handlers > 1) {
                    Intent.createChooser(intent, call.argument<String>("title"))
                } else {
                    intent
                }
                pendingUpiResult = result
                try {
                    upiLauncher.launch(launch)
                } catch (error: ActivityNotFoundException) {
                    Log.w(TAG, "No app could open the UPI link", error)
                    pendingUpiResult = null
                    result.success(mapOf("noApp" to true))
                }
            }
    }

    private fun upiHandlerCount(intent: Intent): Int =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            packageManager.queryIntentActivities(
                intent,
                PackageManager.ResolveInfoFlags.of(0),
            ).size
        } else {
            @Suppress("DEPRECATION")
            packageManager.queryIntentActivities(intent, 0).size
        }

    /**
     * UPI apps usually put their reply in a "response" extra, like
     * "txnId=...&Status=SUCCESS". Some send the fields as separate extras
     * instead, so those are joined into the same form.
     */
    private fun readUpiResponse(data: Intent?): String? {
        if (data == null) return null
        data.getStringExtra("response")?.let { return it }
        val extras = data.extras ?: return null
        val parts = extras.keySet().mapNotNull { key ->
            @Suppress("DEPRECATION")
            val value = extras.get(key)
            if (value is String) "$key=${Uri.encode(value)}" else null
        }
        return if (parts.isEmpty()) null else parts.joinToString("&")
    }
}
