// lib/main.dart

import 'package:flutter/material.dart';
import 'Dashboard/utama.dart'; // pastikan path sesuai
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'monitoring_page.dart';

Future<void> main() async {
  // Pastikan semua plugin siap sebelum menjalankan aplikasi
  WidgetsFlutterBinding.ensureInitialized();
  // Inisialisasi Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const OvenAppMain());
}

class OvenAppMain extends StatelessWidget {
  const OvenAppMain({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Oven Gula Aren',
      theme: ThemeData(
        primarySwatch: Colors.deepOrange,
      ),
      home: const HomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Oven Gula Aren Home'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Selamat datang di Oven Gula Aren!',
              style: TextStyle(fontSize: 20),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                // Navigasi ke dashboard Oven Gula Aren
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const OvenDashboard()),
                );
              },
              child: const Text('Buka Dashboard Oven'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                // Navigasi ke halaman Monitoring
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const MonitoringPage()),
                );
              },
              child: const Text('Buka Monitoring'),
            ),
          ],
        ),
      ),
    );
  }
}