import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/history_screen.dart';
import 'screens/profile_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({Key? key}) : super(key: key);

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  bool isOptimized = false;
  bool isDeliveryStarted = false;
  int freshnessMinutes = 60;
  @override
  void initState() {
    super.initState();
    orders.shuffle();
  }

  List<Map<String, dynamic>> orders = [
    {
      'id': 'ORD-01',
      'alamat': 'Jl. Kyai Ghozali No.98B, RT.05/RW.02, Rogotrunan, Lumajang',
      'telepon': '6283834602585',
      'lat': -8.1288965,
      'lng': 113.2299008,
      'jarak': 1.2,
      'status': 'Pending',
      'ongkir': 4000,
    },
    {
      'id': 'ORD-02',
      'alamat': 'Jl. Kapuas No.7, RW.9, Jogoyudan, Lumajang.',
      'telepon': '6282141671663',
      'lat': -8.133548,
      'lng': 113.230367,
      'jarak': 2.5,
      'status': 'Pending',
      'ongkir': 7000,
    },
    {
      'id': 'ORD-03',
      'alamat': 'Jl. R.A Kartini 21-27, Jogotrunan, Lumajang',
      'telepon': '6281332686175',
      'lat': -8.137485,
      'lng': 113.226684,
      'jarak': 3.8,
      'status': 'Pending',
      'ongkir': 10000,
    },
  ];

  void _optimizeRoute() {
    setState(() {
      orders.sort(
        (a, b) => (a['jarak'] as double).compareTo(b['jarak'] as double),
      );
      isOptimized = true;
    });
  }

  void _startDelivery() {
    setState(() {
      isDeliveryStarted = true;
      _startFreshnessTimer();
    });
  }

  void _startFreshnessTimer() {
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 60));
      if (freshnessMinutes > 0 && isDeliveryStarted) {
        if (mounted) {
          setState(() {
            freshnessMinutes -= 1;
          });
        }
        return true;
      }
      return false;
    });
  }

  void _updateStatus(int index, String newStatus, String? pathFoto) {
    setState(() {
      orders[index]['status'] = newStatus;
      // Penting: pastikan key 'fotoBukti' tersimpan di Map order
      if (pathFoto != null) {
        orders[index]['fotoBukti'] = pathFoto;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      HomeScreen(
        orders: orders,
        isOptimized: isOptimized,
        isDeliveryStarted: isDeliveryStarted,
        freshnessMinutes: freshnessMinutes,
        onOptimize: _optimizeRoute,
        onStartDelivery: _startDelivery,
        onUpdateStatus: _updateStatus,
      ),
      HistoryScreen(orders: orders),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: Colors.orange,
        unselectedItemColor: Colors.grey,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.local_shipping),
            label: 'Tugas',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'Riwayat'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}
