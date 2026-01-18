import 'package:flutter/material.dart';
import 'package:freedompay/freedompay.dart';
import 'package:freedompay/freedompay_view.dart';

class PayPage extends StatefulWidget {
  const PayPage({
    super.key,
    required this.amount,
    required this.currency,
    required this.orderId,
    this.description,
    this.userId,
  });

  final double amount;
  final String currency;
  final String orderId;
  final String? description;
  final String? userId;

  @override
  State<PayPage> createState() => _PayPageState();
}

class _PayPageState extends State<PayPage> {
  final _freedompayPlugin = Freedompay();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _freedompayPlugin
          .createPayment(
            amount: widget.amount,
            currency: widget.currency,
            orderId: widget.orderId,
            description: widget.description,
            userId: widget.userId,
          )
          .then((result) {
            if (mounted) {
              Navigator.pop(context, result);
            }
          })
          .catchError((error) {
            debugPrint("Payment Error: $error");
            if (mounted) {
              Navigator.pop(context, {
                'status': 'ERROR',
                'message': error.toString(),
              });
            }
          });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payment')),
      body: const FreedomPayView(),
    );
  }
}
