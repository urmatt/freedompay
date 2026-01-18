package com.example.freedompay

import android.content.Context
import android.graphics.Color
import android.view.View
import android.widget.TextView
import io.flutter.plugin.platform.PlatformView
import kz.freedompay.paymentsdk.api.view.PaymentView

class FreedomPayNativeView(
    context: Context,
    id: Int,
    creationParams: Map<String?, Any?>?,
    private val plugin: FreedompayPlugin
) : PlatformView {
    private val paymentView: PaymentView

    override fun getView(): View {
        return paymentView
    }

    override fun dispose() {}

    init {
        paymentView = PaymentView(context)
        // Register this view with the main API via the plugin helper
        plugin.registerPaymentView(paymentView)
    }
}
