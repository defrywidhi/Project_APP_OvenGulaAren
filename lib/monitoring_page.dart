import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'dart:async';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

class MonitoringPage extends StatefulWidget {
  const MonitoringPage({super.key});

  @override
  State<MonitoringPage> createState() => _MonitoringPageState();
}

class _MonitoringPageState extends State<MonitoringPage> {
  final DatabaseReference _sensorRef = FirebaseDatabase.instance.ref(
    'Sensor-Data',
  );

  Timer? _countdownTimer;
  bool _isRunning = false;
  int _remainingSeconds = 0;
  int _totalSeconds = 0;

  double _suhu = 0.0;
  double _kelembapan = 0.0;

  final TextEditingController _minuteController = TextEditingController(
    text: "1",
  );

  final List<FlSpot> _suhuHistory = [];
  final List<FlSpot> _kelembapanHistory = [];
  double _timeX = 0;

  final List<String> _logs = [];
  String _dateTimeNow = "";

  @override
  void initState() {
    super.initState();
    Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _dateTimeNow = DateFormat(
          "dd MMM yyyy • HH:mm:ss",
        ).format(DateTime.now());
      });
    });
  }

  void _addLog(String message) {
    setState(() {
      final now = TimeOfDay.now();
      _logs.insert(
        0,
        "[${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}] $message",
      );
    });
  }

  void _clearLogs() => setState(() => _logs.clear());

  void _startTimer() {
    if (_isRunning) return;
    int minutes = int.tryParse(_minuteController.text) ?? 1;
    _remainingSeconds = minutes * 60;
    _totalSeconds = _remainingSeconds;

    setState(() => _isRunning = true);
    _addLog("Oven started ($minutes menit)");

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds <= 0) {
        _stopTimer();
        _addLog("Oven stopped (timer habis)");
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Timer selesai! Oven otomatis berhenti."),
            backgroundColor: Colors.deepOrange,
          ),
        );
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  void _stopTimer() {
    _countdownTimer?.cancel();
    setState(() => _isRunning = false);
    _addLog("Oven dihentikan manual");
  }

  void _resetTimer() {
    _countdownTimer?.cancel();
    setState(() {
      _isRunning = false;
      _remainingSeconds = 0;
      _totalSeconds = 0;
    });
    _addLog("Timer direset");
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _minuteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    int minutes = _remainingSeconds ~/ 60;
    int seconds = _remainingSeconds % 60;
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    double progress = _totalSeconds > 0 ? _remainingSeconds / _totalSeconds : 0;

    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        title: const Text("Monitoring Suhu & Kelembapan Oven Gula Semut"),
        backgroundColor: const Color.fromARGB(250, 253, 101, 35),
      ),
      body: StreamBuilder(
        stream: _sensorRef.onValue,
        builder: (context, snapshot) {
          if (snapshot.hasData && snapshot.data?.snapshot.value != null) {
            final data = snapshot.data!.snapshot.value as Map<dynamic, dynamic>;
            _suhu = double.tryParse(data['Suhu'].toString()) ?? 0.0;
            _kelembapan = double.tryParse(data['Kelembapan'].toString()) ?? 0.0;

            _timeX += 1;
            if (_suhuHistory.length > 20) _suhuHistory.removeAt(0);
            if (_kelembapanHistory.length > 20) _kelembapanHistory.removeAt(0);
            _suhuHistory.add(FlSpot(_timeX, _suhu));
            _kelembapanHistory.add(FlSpot(_timeX, _kelembapan));
          }

          return Padding(
            padding: EdgeInsets.all(screenWidth * 0.04),
            child: ListView(
              children: [
                // 🔹 Tanggal & Waktu
                Center(
                  child: Text(
                    _dateTimeNow,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.white70,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                SizedBox(height: screenHeight * 0.02),

                // 🔹 Sensor Gauge
                Row(
                  children: [
                    Expanded(
                      child: SensorGauge(
                        value: _suhu,
                        title: 'Suhu',
                        unit: '°C',
                        icon: Icons.thermostat,
                        primaryColor: _suhu > 70
                            ? Colors.redAccent
                            : Colors.orangeAccent,
                        maxValue: 100,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SensorGauge(
                        value: _kelembapan,
                        title: 'Kelembapan',
                        unit: '%',
                        icon: Icons.water_drop_outlined,
                        primaryColor: _kelembapan > 80
                            ? Colors.redAccent
                            : Colors.lightBlueAccent,
                        maxValue: 100,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: screenHeight * 0.025),

                // 🔹 Countdown Timer (tengah)
                Center(
                  child: SizedBox(
                    width: screenWidth * 0.30,
                    height: screenWidth * 0.30,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CircularProgressIndicator(
                          value: progress,
                          strokeWidth: 8,
                          backgroundColor: Colors.white24,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            _isRunning ? Colors.deepOrange : Colors.grey,
                          ),
                        ),
                        Center(
                          child: Text(
                            _isRunning
                                ? "${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}"
                                : "00:00",
                            style: const TextStyle(
                              fontSize: 20,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: screenHeight * 0.02),

                // 🔹 Input menit + Start/Stop/Reset
                Card(
                  color: const Color(0xFF2A2A2A),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.timer, color: Colors.deepOrange),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _minuteController,
                            keyboardType: TextInputType.number,
                            enabled: !_isRunning,
                            decoration: const InputDecoration(
                              hintText: "Masukkan menit",
                              border: InputBorder.none,
                              hintStyle: TextStyle(
                                color: Color.fromARGB(212, 255, 255, 255),
                              ),
                            ),
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                        ElevatedButton(
                          onPressed: _isRunning ? _stopTimer : _startTimer,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color.fromARGB(
                              179,
                              63,
                              244,
                              63,
                            ),
                            foregroundColor: const Color.fromARGB(
                              255,
                              238,
                              234,
                              234,
                            ),
                          ),
                          child: Text(_isRunning ? "Stop" : "Start"),
                        ),
                        const SizedBox(width: 6),
                        ElevatedButton(
                          onPressed: _resetTimer,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color.fromARGB(
                              255,
                              105,
                              158,
                              250,
                            ),
                            foregroundColor: const Color.fromARGB(
                              255,
                              238,
                              234,
                              234,
                            ),
                          ),
                          child: const Text("Reset"),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: screenHeight * 0.025),

                // 🔹 Grafik realtime
                Card(
                  color: const Color(0xFF2A2A2A),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                    ), // samakan padding dengan card lain
                    child: SizedBox(
                      height: screenHeight * 0.25,
                      child: LineChart(
                        LineChartData(
                          backgroundColor: const Color(0xFF2A2A2A),
                          gridData: FlGridData(
                            show: true,
                            drawVerticalLine: false,
                          ),
                          titlesData: FlTitlesData(
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(showTitles: true),
                            ),
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(showTitles: true),
                            ),
                            rightTitles: AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            topTitles: AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                          ),
                          borderData: FlBorderData(
                            show: true,
                            border: Border.all(color: Colors.white24),
                          ),
                          lineBarsData: [
                            LineChartBarData(
                              spots: List.of(_suhuHistory),
                              isCurved: true,
                              color: Colors.orangeAccent,
                              barWidth: 3,
                              dotData: FlDotData(show: false),
                            ),
                            LineChartBarData(
                              spots: List.of(_kelembapanHistory),
                              isCurved: true,
                              color: Colors.lightBlueAccent,
                              barWidth: 3,
                              dotData: FlDotData(show: false),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: screenHeight * 0.025),

                // 🔹 Log Aktivitas
                Card(
                  color: const Color(0xFF2A2A2A),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "Log Aktivitas",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.deepOrange,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete,
                                color: Colors.redAccent,
                              ),
                              onPressed: _clearLogs,
                              tooltip: "Hapus Log",
                            ),
                          ],
                        ),
                        SizedBox(height: screenHeight * 0.01),
                        SizedBox(
                          height: screenHeight * 0.2,
                          child: _logs.isEmpty
                              ? const Center(
                                  child: Text(
                                    "Belum ada log...",
                                    style: TextStyle(color: Colors.white54),
                                  ),
                                )
                              : ListView.builder(
                                  itemCount: _logs.length,
                                  itemBuilder: (context, index) => Text(
                                    _logs[index],
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ✅ Gauge Sensor
class SensorGauge extends StatelessWidget {
  final double value;
  final String title;
  final String unit;
  final IconData icon;
  final Color primaryColor;
  final double maxValue;

  const SensorGauge({
    super.key,
    required this.value,
    required this.title,
    required this.unit,
    required this.icon,
    required this.primaryColor,
    required this.maxValue,
  });

  @override
  Widget build(BuildContext context) {
    double percent = (value / maxValue).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF333333),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 70,
            height: 70,
            child: Stack(
              fit: StackFit.expand,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: percent),
                  duration: const Duration(milliseconds: 800),
                  builder: (context, animatedValue, child) =>
                      CircularProgressIndicator(
                        value: animatedValue,
                        strokeWidth: 6,
                        backgroundColor: Colors.white.withOpacity(0.1),
                        valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                      ),
                ),
                Center(child: Icon(icon, color: primaryColor, size: 32)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 14, color: Colors.white70),
                ),
                Text(
                  '${value.toStringAsFixed(1)} $unit',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
