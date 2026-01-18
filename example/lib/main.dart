import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';

import 'package:freedompay/freedompay.dart';
import 'package:freedompay_example/pay_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: HomePage());
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _freedompayPlugin = Freedompay();
  final List<String> _logs = [];

  // Init Controllers
  final _merchantIdController = TextEditingController(text: '');
  final _secretKeyController = TextEditingController(text: '');
  final _regionController = TextEditingController(text: 'KZ');

  // Payment Controllers
  final _amountController = TextEditingController(text: '100.0');
  final _orderIdController = TextEditingController(
    text: 'ORDER-${Random().nextInt(100000)}',
  );
  final _currencyController = TextEditingController(text: 'KZT');

  void _log(String message) {
    setState(() {
      _logs.insert(
        0,
        '${DateTime.now().toIso8601String().substring(11, 19)}: $message',
      );
    });
  }

  Future<void> _initialize() async {
    try {
      await _freedompayPlugin.initialize(
        merchantId: '123123',
        secretKey: 'abcdefghijk',
        region: 'KG',
      );
      _log('Initialized successfully');
    } catch (e) {
      _log('Initialization error: $e');
    }
  }

  Future<void> _createPayment() async {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PayPage(
          amount: double.tryParse(_amountController.text) ?? 0.0,
          currency: _currencyController.text,
          orderId: _orderIdController.text,
          description: 'Test payment',
          userId: 'user_123',
        ),
      ),
    ).then((value) {
      if (value != null) {
        _log('Payment Result: $value');
      } else {
        _log('Payment page closed without result');
      }
    });
  }

  // Adding a specific field for checking status by ID for completeness
  final _checkStatusIdController = TextEditingController();

  Future<void> _checkStatusById() async {
    if (_checkStatusIdController.text.isEmpty) {
      _log('Please enter a Payment ID to check status');
      return;
    }
    try {
      final status = await _freedompayPlugin.getPaymentStatus(
        _checkStatusIdController.text,
      );
      _log('Status for ${_checkStatusIdController.text}: $status');
    } catch (e) {
      _log('Check Status error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('FreedomPay Plugin Example')),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Configuration',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  TextField(
                    controller: _merchantIdController,
                    decoration: const InputDecoration(labelText: 'Merchant ID'),
                  ),
                  TextField(
                    controller: _secretKeyController,
                    decoration: const InputDecoration(labelText: 'Secret Key'),
                  ),
                  TextField(
                    controller: _regionController,
                    decoration: const InputDecoration(
                      labelText: 'Region (e.g. KZ)',
                    ),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: _initialize,
                    child: const Text('Initialize SDK'),
                  ),

                  const Divider(height: 30),
                  const Text(
                    'Create Payment',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  TextField(
                    controller: _amountController,
                    decoration: const InputDecoration(labelText: 'Amount'),
                    keyboardType: TextInputType.number,
                  ),
                  TextField(
                    controller: _currencyController,
                    decoration: const InputDecoration(labelText: 'Currency'),
                  ),
                  TextField(
                    controller: _orderIdController,
                    decoration: const InputDecoration(labelText: 'Order ID'),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: _createPayment,
                    child: const Text('Create Payment Page'),
                  ),

                  const Divider(height: 30),
                  const Text(
                    'Check Status',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  TextField(
                    controller: _checkStatusIdController,
                    decoration: const InputDecoration(
                      labelText: 'Payment ID created by SDK (if applicable)',
                    ),
                  ),
                  ElevatedButton(
                    onPressed: _checkStatusById,
                    child: const Text('Get Payment Status'),
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1),
          Container(
            height: 200,
            color: Colors.grey[200],
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(8.0),
                  color: Colors.grey[300],
                  child: const Text(
                    'Logs',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(8.0),
                    itemCount: _logs.length,
                    itemBuilder: (context, index) {
                      return Text(
                        _logs[index],
                        style: const TextStyle(fontSize: 12),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
