import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'freedompay_platform_interface.dart';

/// An implementation of [FreedompayPlatform] that uses method channels.
class MethodChannelFreedompay extends FreedompayPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('freedompay');

  @override
  Future<String?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<String>(
      'getPlatformVersion',
    );
    return version;
  }

  @override
  Future<void> initialize({
    required String merchantId,
    required String secretKey,
    required String region,
  }) async {
    await methodChannel.invokeMethod('initialize', {
      'merchantId': merchantId,
      'secretKey': secretKey,
      'region': region,
    });
  }

  @override
  Future<Map<String, dynamic>?> createPayment({
    required double amount,
    required String currency,
    required String orderId,
    String? description,
    String? userId,
    Map<String, dynamic>? options,
  }) async {
    final resultString = await methodChannel
        .invokeMethod<String>('createPayment', {
          'amount': amount,
          'currency': currency,
          'orderId': orderId,
          'description': description,
          'userId': userId,
          'options': options,
        });

    if (resultString != null) {
      try {
        return Map<String, dynamic>.from(jsonDecode(resultString));
      } catch (e) {
        return {
          'status': 'ERROR',
          'error': 'JSON Parse Error: $e',
          'raw': resultString,
        };
      }
    }
    return null;
  }

  @override
  Future<String?> getPaymentStatus(String paymentId) async {
    final status = await methodChannel.invokeMethod<String>(
      'getPaymentStatus',
      {'paymentId': paymentId},
    );
    return status;
  }
}
