import 'package:flutter/material.dart';

class DetailsPage extends StatelessWidget {
  final String payloadData;
  const DetailsPage({super.key, required this.payloadData});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Details Screen')),
      body: Center(
        child: Text(
          'You tapped a notification!\nData: $payloadData',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}