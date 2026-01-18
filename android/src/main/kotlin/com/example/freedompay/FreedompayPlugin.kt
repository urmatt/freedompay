package com.example.freedompay

import androidx.annotation.NonNull
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import kz.freedompay.paymentsdk.api.FreedomAPI
import kz.freedompay.paymentsdk.api.model.StandardPaymentRequest
import kz.freedompay.paymentsdk.api.model.Currency
import kz.freedompay.paymentsdk.api.model.FreedomResult
import kz.freedompay.paymentsdk.api.model.config.Region

import kz.freedompay.paymentsdk.api.view.PaymentView
import org.json.JSONObject

/** FreedompayPlugin */
class FreedompayPlugin: FlutterPlugin, MethodCallHandler {
  private lateinit var channel : MethodChannel
  private var freedomApi: FreedomAPI? = null
  private var paymentView: PaymentView? = null

  override fun onAttachedToEngine(@NonNull flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
    channel = MethodChannel(flutterPluginBinding.binaryMessenger, "freedompay")
    channel.setMethodCallHandler(this)
    
    // Register Platform View
    flutterPluginBinding.platformViewRegistry.registerViewFactory(
        "freedompay_view",
        FreedomPayViewFactory(this)
    )
  }
  
  fun registerPaymentView(view: PaymentView) {
      this.paymentView = view
      freedomApi?.setPaymentView(view)
  }

  override fun onMethodCall(@NonNull call: MethodCall, @NonNull result: Result) {
    if (call.method == "getPlatformVersion") {
        result.success("Android ${android.os.Build.VERSION.RELEASE}")
        return
    }
    
    // ... existing method handling ...
    when (call.method) {
      "initialize" -> {
        val merchantId = call.argument<String>("merchantId")
        val secretKey = call.argument<String>("secretKey")
        val regionStr = call.argument<String>("region")

        if (merchantId != null && secretKey != null && regionStr != null) {
          try {
            val region = Region.valueOf(regionStr.uppercase())
            freedomApi = FreedomAPI.create(merchantId, secretKey, region)
            
            // If payment view was already registered, set it now
            if (paymentView != null) {
                freedomApi?.setPaymentView(paymentView!!)
            }
            
            result.success(null)
          } catch (e: Exception) {
            result.error("INIT_ERROR", "Error initializing FreedomAPI: ${e.message}", null)
          }
        } else {
          result.error("INVALID_ARGUMENTS", "Missing arguments", null)
        }
      }
      "createPayment" -> {
        if (freedomApi == null) {
          result.error("NOT_INITIALIZED", "FreedomAPI not initialized", null)
          return
        }
        val amount = call.argument<Double>("amount")?.toFloat()
        val currencyStr = call.argument<String>("currency")
        val orderId = call.argument<String>("orderId")
        val description = call.argument<String>("description")
        val userId = call.argument<String>("userId")
        
        if (amount != null && currencyStr != null && orderId != null) {
          try {
            val currency = Currency.valueOf(currencyStr.uppercase())
             val paymentRequest = StandardPaymentRequest(
              amount = amount,
              currency = currency,
              orderId = orderId,
              description = description ?: "",
              userId = userId ?: ""
            )
            
            freedomApi?.createPaymentPage(paymentRequest) { freedomResult ->
              // Handle Success/Error properly with exhaustive when or else branch
              // Based on decompiled structure:
              // FreedomResult -> Success, Error
                when (freedomResult) {
                    is FreedomResult.Success -> {
                        val response = freedomResult.value
                        val json = JSONObject()
                        // I'll stick to the property names:
                        json.put("paymentId", response.paymentId)
                        json.put("status", response.status)
                        json.put("orderId", response.orderId) 
                        json.put("merchantId", response.merchantId) 
                        
                        result.success(json.toString())
                    }

                    is FreedomResult.Error -> {
                        result.error("PAYMENT_ERROR", "Payment failed", freedomResult.toString())
                    }

                    else -> {
                        result.error("UNKNOWN_ERROR", "Unknown result type", freedomResult.toString())
                    }
                }
            }
          } catch (e: Exception) {
             result.error("PAYMENT_ERROR", "Error creating payment: ${e.message}", null)
          }
        } else {
           result.error("INVALID_ARGUMENTS", "Missing arguments for payment", null)
        }
      }
      "getPaymentStatus" -> {
          if (freedomApi == null) {
              result.error("NOT_INITIALIZED", "FreedomAPI not initialized", null)
              return
          }
          val paymentId = call.argument<String>("paymentId")?.toLongOrNull()
          if (paymentId != null) {
              freedomApi?.getPaymentStatus(paymentId, true) { freedomResult ->
                  if (freedomResult is FreedomResult.Success) {
                      result.success(freedomResult.toString())
                  } else if (freedomResult is FreedomResult.Error) {
                      result.error("STATUS_ERROR", "Get status failed", freedomResult.toString())
                  } else {
                      result.error("UNKNOWN_ERROR", "Unknown status result", freedomResult.toString())
                  }
              }
          } else {
              result.error("INVALID_ARGUMENTS", "Invalid or missing paymentId", null)
          }
      }
      else -> {
        result.notImplemented()
      }
    }
  }

  override fun onDetachedFromEngine(@NonNull binding: FlutterPlugin.FlutterPluginBinding) {
    channel.setMethodCallHandler(null)
  }
}
