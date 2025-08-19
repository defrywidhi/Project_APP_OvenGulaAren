import 'package:flutter/material.dart';
import 'Dashboard/utama.dart'; // pastikan path sesuai

void main() {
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
          ],
        ),
      ),
    );
  }
}
