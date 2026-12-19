package com.solely.remotify_ir

import android.content.Context
import android.hardware.ConsumerIrManager
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMethodCodec

/**
 * Bridges Dart to the device's [ConsumerIrManager].
 *
 * Runs on a background task queue because [ConsumerIrManager.transmit] blocks
 * until the pattern has been emitted.
 */
class IrBlasterChannel(context: Context, messenger: BinaryMessenger) :
    MethodChannel.MethodCallHandler {

    private val irManager =
        context.getSystemService(Context.CONSUMER_IR_SERVICE) as? ConsumerIrManager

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
            "hasIrEmitter" -> result.success(irManager?.hasIrEmitter() == true)
            "transmit" -> transmit(call, result)
            "getCarrierFrequencies" -> getCarrierFrequencies(result)
            else -> result.notImplemented()
        }
    }

    /**
     * Expects `carrierHz` (Int) and `pattern` (IntArray): alternating mark/space
     * durations in microseconds, starting with a mark. Even length is not enforced.
     */
    private fun transmit(call: MethodCall, result: MethodChannel.Result) {
        val carrierHz = call.argument<Int>("carrierHz")
        val pattern = call.argument<IntArray>("pattern")

        if (carrierHz == null || carrierHz <= 0) {
            result.error("INVALID_ARGUMENT", "carrierHz must be a positive integer", null)
            return
        }
        if (pattern == null || pattern.isEmpty() || pattern.any { it <= 0 }) {
            result.error(
                "INVALID_ARGUMENT",
                "pattern must be a non-empty list of positive durations",
                null
            )
            return
        }
        val manager = irManager
        if (manager == null || !manager.hasIrEmitter()) {
            result.error("NO_IR_EMITTER", "This device has no IR emitter", null)
            return
        }
        try {
            manager.transmit(carrierHz, pattern)
            result.success(null)
        } catch (e: IllegalArgumentException) {
            result.error("INVALID_ARGUMENT", e.message, null)
        } catch (e: SecurityException) {
            result.error("PERMISSION_DENIED", e.message, null)
        } catch (e: Exception) {
            result.error("TRANSMIT_FAILED", e.message, null)
        }
    }

    private fun getCarrierFrequencies(result: MethodChannel.Result) {
        val manager = irManager
        if (manager == null || !manager.hasIrEmitter()) {
            result.success(null)
            return
        }
        try {
            result.success(
                manager.carrierFrequencies?.map { listOf(it.minFrequency, it.maxFrequency) }
            )
        } catch (e: IllegalArgumentException) {
            result.error("INVALID_ARGUMENT", e.message, null)
        } catch (e: SecurityException) {
            result.error("PERMISSION_DENIED", e.message, null)
        } catch (e: Exception) {
            result.error("TRANSMIT_FAILED", e.message, null)
        }
    }

    companion object {
        const val CHANNEL = "remotify_ir/ir_blaster"
    }
}
