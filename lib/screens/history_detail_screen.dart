import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'dart:io';

class HistoryDetailScreen extends StatelessWidget {
  final Map<String, dynamic> order;

  const HistoryDetailScreen({Key? key, required this.order}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Detail ${order['id']}'),
        backgroundColor: Colors.orange,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.check_circle, size: 100, color: Colors.green),
            const SizedBox(height: 10),
            Center(
              child: Text(
                'Pesanan Selesai',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 20),

            if (order['fotoBukti'] != null &&
                order['fotoBukti'].toString().isNotEmpty)
              Column(
                children: [
                  const Text(
                    'Bukti Foto:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  kIsWeb
                      ? Image.network(order['fotoBukti'])
                      : Image.file(File(order['fotoBukti'])),
                ],
              )
            else
              const Center(child: Text('Tidak ada bukti foto.')),
          ],
        ),
      ),
    );
  }
}
