package com.solely.remotify_ir

import android.content.Context
import android.provider.Settings
import com.google.android.gms.tasks.Task
import com.google.android.gms.tasks.Tasks
import com.google.android.play.core.integrity.IntegrityManagerFactory
import com.google.android.play.core.integrity.StandardIntegrityException
import com.google.android.play.core.integrity.StandardIntegrityManager.PrepareIntegrityTokenRequest
import com.google.android.play.core.integrity.StandardIntegrityManager.StandardIntegrityTokenProvider
import com.google.android.play.core.integrity.StandardIntegrityManager.StandardIntegrityTokenRequest
import com.google.android.play.core.integrity.model.StandardIntegrityErrorCode
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMethodCodec
import java.security.MessageDigest
import java.util.concurrent.ExecutionException
import java.util.concurrent.TimeUnit
import java.util.concurrent.TimeoutException

/**
 * The device id and Play Integrity token the Gateway requires. Runs on a serial
 * background queue, so the cached providers need no locking.
 */
class IntegrityChannel(private val context: Context, messenger: BinaryMessenger) :
    MethodChannel.MethodCallHandler {

    private val manager by lazy { IntegrityManagerFactory.createStandard(context) }

    private val providers = mutableMapOf<Long, StandardIntegrityTokenProvider>()

    init {
        MethodChannel(
            messenger,
            CHANNEL,
            StandardMethodCodec.INSTANCE,
            messenger.makeBackgroundTaskQueue()
        ).setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "deviceId" -> deviceId(result)
            "prepare" -> prepare(call, result)
            "token" -> token(call, result)
            else -> result.notImplemented()
        }
    }

    private fun deviceId(result: MethodChannel.Result) {
        val androidId =
            Settings.Secure.getString(context.contentResolver, Settings.Secure.ANDROID_ID)
        if (androidId.isNullOrEmpty()) {
            result.error("INTEGRITY_FAILED", "No Android ID", null)
            return
        }
        val digest = MessageDigest.getInstance("SHA-256")
            .digest("remotify_ir:$androidId".toByteArray(Charsets.UTF_8))
        result.success(digest.joinToString("") { "%02x".format(it) })
    }

    private fun prepare(call: MethodCall, result: MethodChannel.Result) {
        val project = projectNumber(call)
        if (project == null) {
            result.error("INVALID_ARGUMENT", "cloudProjectNumber required", null)
            return
        }
        try {
            provider(project)
            result.success(null)
        } catch (e: Exception) {
            result.error("INTEGRITY_UNAVAILABLE", e.javaClass.simpleName, null)
        }
    }

    private fun token(call: MethodCall, result: MethodChannel.Result) {
        val project = projectNumber(call)
        val requestHash = call.argument<String>("requestHash")
        if (project == null || requestHash.isNullOrEmpty()) {
            result.error("INVALID_ARGUMENT", "cloudProjectNumber and requestHash required", null)
            return
        }
        try {
            val token = try {
                requestToken(project, requestHash)
            } catch (e: ExecutionException) {
                if (errorCode(e) != StandardIntegrityErrorCode.INTEGRITY_TOKEN_PROVIDER_INVALID) {
                    throw e
                }
                providers.remove(project)
                requestToken(project, requestHash)
            }
            result.success(token)
        } catch (e: ExecutionException) {
            val code = errorCode(e)
            val kind = if (code in TRANSIENT_ERRORS) "INTEGRITY_UNAVAILABLE" else "INTEGRITY_FAILED"
            result.error(kind, "Play Integrity error $code", null)
        } catch (e: TimeoutException) {
            result.error("INTEGRITY_UNAVAILABLE", "Play Integrity timed out", null)
        } catch (e: Exception) {
            result.error("INTEGRITY_FAILED", e.javaClass.simpleName, null)
        }
    }

    // The codec sends small values as Int.
    private fun projectNumber(call: MethodCall): Long? =
        call.argument<Number>("cloudProjectNumber")?.toLong()

    private fun provider(project: Long): StandardIntegrityTokenProvider =
        providers[project] ?: await(
            manager.prepareIntegrityToken(
                PrepareIntegrityTokenRequest.builder().setCloudProjectNumber(project).build()
            )
        ).also { providers[project] = it }

    private fun requestToken(project: Long, requestHash: String): String =
        await(
            provider(project).request(
                StandardIntegrityTokenRequest.builder().setRequestHash(requestHash).build()
            )
        ).token()

    private fun <T> await(task: Task<T>): T = Tasks.await(task, TIMEOUT_SECONDS, TimeUnit.SECONDS)

    private fun errorCode(e: ExecutionException): Int? =
        (e.cause as? StandardIntegrityException)?.errorCode

    companion object {
        const val CHANNEL = "remotify_ir/integrity"
        private const val TIMEOUT_SECONDS = 60L

        private val TRANSIENT_ERRORS = setOf(
            StandardIntegrityErrorCode.NETWORK_ERROR,
            StandardIntegrityErrorCode.TOO_MANY_REQUESTS,
            StandardIntegrityErrorCode.GOOGLE_SERVER_UNAVAILABLE,
            StandardIntegrityErrorCode.CLIENT_TRANSIENT_ERROR,
            StandardIntegrityErrorCode.INTERNAL_ERROR,
        )
    }
}
