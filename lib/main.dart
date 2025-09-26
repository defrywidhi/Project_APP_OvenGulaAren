import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'monitoring_page.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const OvenAppMain());
}

class OvenAppMain extends StatelessWidget {
  const OvenAppMain({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Semut Dry Tech',
      theme: AppTheme.light,
      home: const HomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.background,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0), // Padding sedikit dilebarkan
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // LOGO
                SizedBox(
                  height: 160, // Sedikit dikecilkan agar lebih seimbang
                  child: Image.asset(
                    'assets/logo-apps-oven.png',
                    fit: BoxFit.contain,
                  ),
                ),
                // Spasi lebih besar untuk "bernapas"
                const SizedBox(height: 48),

                // --- IMPROVEMENT TIPOGRAFI ---
                // Judul utama yang lebih tegas
                Text(
                  'Selamat Datang!',
                  style: textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onBackground,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),

                // Subjudul yang lebih informatif dan ringan
                Text(
                  'Sistem monitoring suhu dan kelembapan berbasis IoT dari Semut Dry Tech.',
                  style: textTheme.bodyLarge?.copyWith(
                    color: colorScheme.onSurface.withOpacity(0.7),
                  ),
                  textAlign: TextAlign.center,
                ),
                // Spasi lebih besar sebelum tombol (call-to-action)
                const SizedBox(height: 50),

                // --- IMPROVEMENT TOMBOL ---
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const MonitoringPage(),
                      ),
                    ),
                    icon: const Icon(Icons.thermostat, size: 20),
                    label: const Text('Mulai Monitoring'),
                    style: ElevatedButton.styleFrom(
                      // Menggunakan warna aksen (tertiary) untuk call-to-action
                      backgroundColor: colorScheme.tertiary,
                      // Warna teks yang kontras dengan background tombol
                      foregroundColor: colorScheme.onTertiary,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16), // Sudut sedikit lebih tegas
                      ),
                      textStyle: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      elevation: 4, // Menambahkan bayangan halus
                      shadowColor: colorScheme.tertiary.withOpacity(0.4),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

