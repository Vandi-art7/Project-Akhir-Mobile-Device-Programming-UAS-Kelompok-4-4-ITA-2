import 'package:flutter/material.dart';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'history_detail_screen.dart';

class HistoryScreen extends StatelessWidget {
  final List<Map<String, dynamic>> orders;

  const HistoryScreen({Key? key, required this.orders}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    int totalPendapatan = 0;
    for (var order in orders) {
      if (order['status'] == 'Selesai') {
        totalPendapatan += (order['ongkir'] ?? 0) as int;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Riwayat Hari Ini',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Colors.orange,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Card(
              color: Colors.green.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Pendapatan Berhasil Terkumpul:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Rp $totalPendapatan',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 15),
            Expanded(
              child: ListView.builder(
                itemCount: orders.where((o) => o['status'] == 'Selesai').length,
                itemBuilder: (context, index) {
                  final order = orders[index];
                  if (order['status'] != 'Selesai')
                    return const SizedBox.shrink();

                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                HistoryDetailScreen(order: order),
                          ),
                        );
                      },
                      child: Column(
                        children: [
                          ListTile(
                            leading: Icon(
                              order['status'] == 'Selesai'
                                  ? Icons.check_circle
                                  : Icons.cancel,
                              color: order['status'] == 'Selesai'
                                  ? Colors.green
                                  : Colors.red,
                            ),
                            title: Text('ID: ${order['id']}'),
                            subtitle: Text(
                              order['status'] == 'Selesai'
                                  ? 'Berhasil Diantar'
                                  : 'Gagal',
                            ),
                            trailing: const Icon(
                              Icons.arrow_forward_ios,
                              size: 16,
                            ),
                          ),
                          if (order['fotoBukti'] != null &&
                              order['fotoBukti'].toString().isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: kIsWeb
                                    ? Image.network(
                                        order['fotoBukti'],
                                        height: 100,
                                        width: 100,
                                        fit: BoxFit.cover,
                                      )
                                    : Image.file(
                                        File(order['fotoBukti']),
                                        height: 100,
                                        width: 100,
                                        fit: BoxFit.cover,
                                      ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
