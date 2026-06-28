import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart'; // Import ini sekarang akan normal (tidak merah)

class DetailOrderScreen extends StatelessWidget {
  final Map<String, dynamic> order;
  final bool isDeliveryStarted;
  final Function(String?) onComplete;

  const DetailOrderScreen({
    Key? key,
    required this.order,
    required this.isDeliveryStarted,
    required this.onComplete,
  }) : super(key: key);

  void _hubungiWhatsAppPelangan(BuildContext context) async {
    // Mengambil nomor telepon dari map order secara dinamis.
    String nomorPelanggan = order['telepon'] ?? "6281234567890";

    // Bersihkan karakter selain angka
    nomorPelanggan = nomorPelanggan.replaceAll(RegExp(r'[^0-9]'), '');

    // Normalisasi jika nomor diawali angka 0 menjadi 62
    if (nomorPelanggan.startsWith('0')) {
      nomorPelanggan = '62' + nomorPelanggan.substring(1);
    }

    final String pesan =
        "Halo, saya kurir Food-Delivery yang mengantar pesanan Anda (${order['id']}). Saat ini saya sedang menuju ke lokasi Anda.";
    final Uri whatsappUrl = Uri.parse(
      "https://wa.me/$nomorPelanggan?text=${Uri.encodeComponent(pesan)}",
    );

    if (await canLaunchUrl(whatsappUrl)) {
      await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Tidak dapat membuka WhatsApp. Pastikan aplikasi terinstal.',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Detail ${order['id']}',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.orange,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              color: Colors.orange.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    const Icon(Icons.info, color: Colors.orange),
                    const SizedBox(width: 10),
                    Text(
                      'Status Pengiriman : ${order['status']}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 15),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Alamat Pengiriman:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${order['alamat']}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 30),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.orange,
                      side: const BorderSide(color: Colors.orange, width: 1.5),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () => _hubungiWhatsAppPelangan(
                      context,
                    ), // Memanggil fungsi WA Pelanggan dengan benar
                    icon: const Icon(Icons.chat),
                    label: const Text(
                      'HUBUNGI',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed:
                        isDeliveryStarted && (order['status'] == 'Pending')
                        ? () async {
                            final ImagePicker picker = ImagePicker();
                            final XFile? photo = await picker.pickImage(
                              source: ImageSource.camera,
                            );
                            if (photo != null) {
                              order['fotoBukti'] = photo.path;
                              onComplete(photo.path);
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Foto bukti wajib diambil!'),
                                ),
                              );
                            }
                          }
                        : null,
                    child: const Text(
                      'Selesaikan Tugas',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
