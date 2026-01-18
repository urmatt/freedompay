import 'freedompay_platform_interface.dart';

class Freedompay {
  Future<String?> getPlatformVersion() {
    return FreedompayPlatform.instance.getPlatformVersion();
  }

  Future<void> initialize({
    required String merchantId,
    required String secretKey,
    required String region,
  }) {
    return FreedompayPlatform.instance.initialize(
      merchantId: merchantId,
      secretKey: secretKey,
      region: region,
    );
  }

  Future<Map<String, dynamic>?> createPayment({
    required double amount,
    required String currency,
    required String orderId,
    String? description,
    String? userId,
    Map<String, dynamic>? options,
  }) {
    return FreedompayPlatform.instance.createPayment(
      amount: amount,
      currency: currency,
      orderId: orderId,
      description: description,
      userId: userId,
      options: options,
    );
  }

  Future<String?> getPaymentStatus(String paymentId) {
    return FreedompayPlatform.instance.getPaymentStatus(paymentId);
  }
}
