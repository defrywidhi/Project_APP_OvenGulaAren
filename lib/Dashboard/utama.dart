import 'package:flutter/material.dart';

class OvenDashboard extends StatefulWidget {
  const OvenDashboard({super.key});

  @override
  _OvenDashboardState createState() => _OvenDashboardState();
}

class _OvenDashboardState extends State<OvenDashboard> {
  int minutes = 0; // Timer menit
  double temperature = 25; // Suhu awal
  bool isRunning = false;

  void startOven() {
    setState(() {
      isRunning = true;
      // nanti bisa ditambah logic timer atau koneksi ESP32
    });
  }

  void stopOven() {
    setState(() {
      isRunning = false;
    });
  }

  void resetTimer() {
    setState(() {
      minutes = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Oven Gula Aren'),
        backgroundColor: Colors.orange[700],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            // Status Oven
            Card(
              color: Colors.orange[100],
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      'Status Oven: ${isRunning ? "ON" : "OFF"}',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Suhu: ${temperature.toStringAsFixed(1)}°C',
                      style: const TextStyle(fontSize: 18),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Timer
            Card(
              color: Colors.yellow[100],
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Text(
                      'Timer',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '$minutes menit',
                      style: const TextStyle(fontSize: 24),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Kontrol
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: startOven,
                  child: const Text('Start'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                ),
                ElevatedButton(
                  onPressed: stopOven,
                  child: const Text('Stop'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                ),
                ElevatedButton(
                  onPressed: resetTimer,
                  child: const Text('Reset'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.grey),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
