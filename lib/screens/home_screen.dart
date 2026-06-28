import 'package:flutter/material.dart';
import 'detail_order_screen.dart';
import 'map_route_screen.dart';
import 'package:url_launcher/url_launcher.dart';

class HomeScreen extends StatelessWidget {
  final List<Map<String, dynamic>> orders;
  final bool isOptimized;
  final bool isDeliveryStarted;
  final int freshnessMinutes;
  final VoidCallback onOptimize;
  final VoidCallback onStartDelivery;
  final Function(int, String, String?) onUpdateStatus;

  const HomeScreen({
    Key? key,
    required this.orders,
    required this.isOptimized,
    required this.isDeliveryStarted,
    required this.freshnessMinutes,
    required this.onOptimize,
    required this.onStartDelivery,
    required this.onUpdateStatus,
  }) : super(key: key);

  void _bukaGoogleMapsPelanggan(double lat, double lng) async {
    // FORMAT RESMI & UNIVERSAL: Dijamin langsung memicu Android membuka aplikasi Google Maps asli
    final Uri googleMapsUrl = Uri.parse(
      "https://www.google.com/maps/search/?api=1&query=$lat,$lng",
    );

    try {
      // Mode externalApplication wajib digunakan agar keluar dari aplikasi kita dan pindah ke Google Maps
      if (await canLaunchUrl(googleMapsUrl)) {
        await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
      } else {
        // Jika canLaunchUrl mengembalikan false (sering terjadi di Android modern), kita abaikan dan paksa tetap buka
        await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      print("Error membuka Google Maps: $e");
    }
  }

  void _showActionDialog(BuildContext context, int index, String? pathFoto) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Aksi Pengantaran ${orders[index]['id']}'),
        content: const Text('Silakan pilih status penyelesaian pengantaran.'),
        actions: [
          TextButton(
            onPressed: () {
              onUpdateStatus(index, 'Gagal', null);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Status diperbarui: Gagal diantar (Dilewati)'),
                ),
              );
            },
            child: const Text(
              'Gagal / Lewati',
              style: TextStyle(color: Colors.red),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            onPressed: () {
              onUpdateStatus(index, 'Selesai', pathFoto);
              Navigator.pop(context);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Status diperbarui: Berhasil dikirim! Keluar komisi ongkir.',
                  ),
                ),
              );
            },
            child: const Text('Selesai', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Manajemen Rute Pengiriman',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Colors.orange,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              color: Colors.orange.shade100,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.shopping_bag, color: Colors.orange),
                    const SizedBox(width: 10),
                    Text(
                      '3 Pesanan Siap Antar',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.orange.shade900,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10), // Spasi antar card

            Card(
              color: isDeliveryStarted
                  ? Colors.red.shade50
                  : Colors.blue.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment
                          .spaceBetween, // PERBAIKAN: Dipastikan tertulis spaceBetween secara lengkap
                      children: [
                        Text(
                          isDeliveryStarted
                              ? '🔥 Batas Waktu Pengiriman :'
                              : 'Status Perjalanan :',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          isDeliveryStarted
                              ? '$freshnessMinutes Menit'
                              : 'Belum Berangkat',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: isDeliveryStarted ? Colors.red : Colors.blue,
                          ),
                        ),
                      ],
                    ),
                    if (isDeliveryStarted) ...[
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: freshnessMinutes / 60,
                        backgroundColor: Colors.grey.shade300,
                        color: freshnessMinutes > 20
                            ? Colors.green
                            : Colors.red,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isOptimized
                          ? Colors.grey
                          : Colors.orange,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: isOptimized ? null : onOptimize,
                    icon: const Icon(Icons.alt_route, color: Colors.white),
                    label: const Text(
                      'OPTIMALKAN RUTE',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: !isOptimized || isDeliveryStarted
                          ? Colors.grey
                          : Colors.green,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: isOptimized && !isDeliveryStarted
                        ? onStartDelivery
                        : null,
                    icon: const Icon(Icons.play_arrow, color: Colors.white),
                    label: const Text(
                      'MULAI PERJALANAN',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            const Text(
              'Tugas Pengiriman',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                itemCount: orders.length,
                itemBuilder: (context, index) {
                  final order = orders[index];
                  bool isSelesai = order['status'] == 'Selesai';
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    elevation: 2,
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: order['status'] == 'Selesai'
                            ? Colors.green
                            : order['status'] == 'Gagal'
                            ? Colors.red
                            : Colors.orange.shade100,
                        child: Text(
                          '${index + 1}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      title: Text(
                        'ID: ${order['id']} (${order['jarak']} Km)',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        order['alamat'],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      // Perbaikan untuk file home_screen.dart
                      trailing:
                          (order['status'] == 'Selesai' ||
                              order['status'] == 'Gagal')
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  order['status'],
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: order['status'] == 'Selesai'
                                        ? Colors.green
                                        : Colors.red,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                const Icon(
                                  Icons.arrow_forward_ios,
                                  size: 14,
                                  color: Colors.grey,
                                ),
                              ],
                            )
                          : IconButton(
                              icon: const Icon(
                                Icons.map_outlined,
                                color: Colors.blue,
                              ),
                              onPressed: isOptimized
                                  ? () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              MapRouteScreen(order: order),
                                        ),
                                      );
                                    }
                                  : null,
                            ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => DetailOrderScreen(
                              order: order,
                              isDeliveryStarted: isDeliveryStarted,
                              // Pastikan parameter di sini menerima pathFoto
                              onComplete: (pathFoto) =>
                                  _showActionDialog(context, index, pathFoto),
                            ),
                          ),
                        );
                      },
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
