// lib/main.dart

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'monitoring_page.dart'; // Impor halaman monitoring

Future<void> main() async {
  // Pastikan semua plugin siap sebelum menjalankan aplikasi
  WidgetsFlutterBinding.ensureInitialized();
  // Inisialisasi Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Monitoring Suhu IoT',
      theme: ThemeData.dark(),
      // Halaman pertama yang akan ditampilkan adalah HomePage
      home: const HomePage(),
    );
  }
}

// Halaman utama yang berisi link/tombol ke halaman monitoring
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Aplikasi Monitoring Oven'),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Selamat Datang!',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              icon: const Icon(Icons.monitor_heart_outlined),
              label: const Text('Buka Halaman Monitoring'),
              style: ElevatedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                textStyle: const TextStyle(fontSize: 16),
              ),
              onPressed: () {
                // Aksi untuk pindah ke halaman monitoring
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const MonitoringPage()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}