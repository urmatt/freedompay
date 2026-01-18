import 'package:flutter_test/flutter_test.dart';
import 'package:freedompay/freedompay.dart';
import 'package:freedompay/freedompay_platform_interface.dart';
import 'package:freedompay/freedompay_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockFreedompayPlatform
    with MockPlatformInterfaceMixin
    implements FreedompayPlatform {
  @override
  Future<String?> getPlatformVersion() => Future.value('42');

  @override
  Future<void> initialize({
    required String merchantId,
    required String secretKey,
    required String region,
  }) {
    return Future.value();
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
    return {"status": "SUCCESS", "paymentId": "mock_id"};
  }

  @override
  Future<String?> getPaymentStatus(String paymentId) {
    return Future.value('SUCCESS');
  }
}

void main() {
  final FreedompayPlatform initialPlatform = FreedompayPlatform.instance;

  test('$MethodChannelFreedompay is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelFreedompay>());
  });

  test('getPlatformVersion', () async {
    Freedompay freedompayPlugin = Freedompay();
    MockFreedompayPlatform fakePlatform = MockFreedompayPlatform();
    FreedompayPlatform.instance = fakePlatform;

    expect(await freedompayPlugin.getPlatformVersion(), '42');
  });
}
