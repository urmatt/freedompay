import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'freedompay_method_channel.dart';

abstract class FreedompayPlatform extends PlatformInterface {
  /// Constructs a FreedompayPlatform.
  FreedompayPlatform() : super(token: _token);

  static final Object _token = Object();

  static FreedompayPlatform _instance = MethodChannelFreedompay();

  /// The default instance of [FreedompayPlatform] to use.
  ///
  /// Defaults to [MethodChannelFreedompay].
  static FreedompayPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [FreedompayPlatform] when
  /// they register themselves.
  static set instance(FreedompayPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }

  Future<void> initialize({
    required String merchantId,
    required String secretKey,
    required String region,
  }) {
    throw UnimplementedError('initialize() has not been implemented.');
  }

  Future<Map<String, dynamic>?> createPayment({
    required double amount,
    required String currency,
    required String orderId,
    String? description,
    String? userId,
    Map<String, dynamic>? options,
  }) {
    throw UnimplementedError('createPayment() has not been implemented.');
  }

  Future<String?> getPaymentStatus(String paymentId) {
    throw UnimplementedError('getPaymentStatus() has not been implemented.');
  }
}
