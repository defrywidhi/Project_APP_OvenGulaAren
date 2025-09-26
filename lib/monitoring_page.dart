import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'dart:async';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'theme/app_colors.dart';

class MonitoringPage extends StatefulWidget {
  const MonitoringPage({super.key});

  @override
  State<MonitoringPage> createState() => _MonitoringPageState();
}

class _MonitoringPageState extends State<MonitoringPage> {
  final DatabaseReference _sensorRef = FirebaseDatabase.instance.ref(
    "Sensor-Data",
  );

  Timer? _countdownTimer;
  bool _isRunning = false;
  int _remainingSeconds = 0;
  int _totalSeconds = 0;

  double _suhu = 0.0;
  double _kelembapan = 0.0;

  final TextEditingController _hourController = TextEditingController(
    text: "0",
  );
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
          "dd MMM yyyy | HH:mm:ss",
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
    int hours = int.tryParse(_hourController.text) ?? 0;
    int minutes = int.tryParse(_minuteController.text) ?? 0;
    _remainingSeconds = (hours * 3600) + (minutes * 60);
    _totalSeconds = _remainingSeconds;

    setState(() => _isRunning = true);
    _addLog("Oven dimulai ($hours jam $minutes menit)");

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds <= 0) {
        _stopTimer(showLog: false);
        _addLog("Oven berhenti (timer habis)");
        final colorScheme = Theme.of(context).colorScheme;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Timer selesai! Oven otomatis berhenti.'),
            backgroundColor: colorScheme.primary,
          ),
        );
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  void _stopTimer({bool showLog = true}) {
    _countdownTimer?.cancel();
    setState(() => _isRunning = false);
    if (showLog) _addLog("Oven dihentikan manual");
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
    _hourController.dispose();
    _minuteController.dispose();
    super.dispose();
  }

  // icon widget
  @override
  Widget build(BuildContext context) {
    int hours = _remainingSeconds ~/ 3600;
    int minutes = (_remainingSeconds % 3600) ~/ 60;
    int seconds = _remainingSeconds % 60;
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    double progress = _totalSeconds > 0 ? _remainingSeconds / _totalSeconds : 0;

    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: colorScheme.background,
      appBar: AppBar(
        title: const Text("Monitoring Suhu & Kelembapan Semut Dry Tech"),
      ),
      body: StreamBuilder(
        stream: _sensorRef.onValue,
        builder: (context, snapshot) {
          if (snapshot.hasData &&
              snapshot.data?.snapshot.value != null &&
              snapshot.data!.snapshot.value is Map) {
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
                    style:
                        textTheme.titleMedium?.copyWith(
                          color: AppColors.textPrimary.withOpacity(0.75),
                          fontWeight: FontWeight.w600,
                        ) ??
                        TextStyle(
                          fontSize: 18,
                          color: AppColors.textPrimary.withOpacity(0.75),
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
                SizedBox(height: screenHeight * 0.02),

                // 🔹 Sensor Gauge (2 row)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Card Suhu (baris 1)
                    SizedBox(
                      width: double.infinity,
                      child: SensorGauge(
                        value: _suhu,
                        title: 'Suhu',
                        unit: '°C',
                        icon: Icons.thermostat,
                        primaryColor: _suhu > 70
                            ? AppColors.error
                            : AppColors.success,
                        maxValue: 100,
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.015),

                    // Card Kelembapan (baris 2)
                    SizedBox(
                      width: double.infinity,
                      child: SensorGauge(
                        value: _kelembapan,
                        title: 'Kelembapan',
                        unit: '%',
                        icon: Icons.water_drop_outlined,
                        primaryColor: _kelembapan > 80
                            ? AppColors.error
                            : AppColors.secondary,
                        maxValue: 100,
                      ),
                    ),
                  ],
                ),

                SizedBox(height: screenHeight * 0.025),

                // 🔹 Countdown Timer
                Center(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      double size = constraints.biggest.shortestSide * 0.35;
                      size = size.clamp(120.0, 250.0);

                      return SizedBox(
                        width: size,
                        height: size,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            CircularProgressIndicator(
                              value: progress.clamp(0.0, 1.0),
                              strokeWidth: 6,
                              backgroundColor: AppColors.outline.withOpacity(
                                0.35,
                              ),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                _isRunning
                                    ? AppColors.primary
                                    : AppColors.outline,
                              ),
                            ),
                            Center(
                              child: FittedBox(
                                child: Text(
                                  _isRunning
                                      ? "${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}"
                                      : "00:00:00",
                                  style: const TextStyle(
                                    fontSize: 18,
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(height: screenHeight * 0.02),

                // 🔹 Input jam, menit + Start/Stop/Reset
                Card(
                  color: AppColors.surface,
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
                        const Icon(Icons.timer, color: AppColors.secondaryDark),
                        const SizedBox(width: 6),
                        SizedBox(
                          width: 38,
                          child: TextField(
                            controller: _hourController,
                            keyboardType: TextInputType.number,
                            enabled: !_isRunning,
                            decoration: InputDecoration(
                              hintText: 'Jam',
                              border: InputBorder.none,
                              hintStyle:
                                  textTheme.bodySmall?.copyWith(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                  ) ??
                                  TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                  ),
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 8,
                              ),
                            ),
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        Text(
                          ' : ',
                          style:
                              textTheme.titleMedium?.copyWith(
                                color: AppColors.textPrimary,
                                fontSize: 16,
                              ) ??
                              const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 16,
                              ),
                        ),
                        SizedBox(
                          width: 38,
                          child: TextField(
                            controller: _minuteController,
                            keyboardType: TextInputType.number,
                            enabled: !_isRunning,
                            decoration: InputDecoration(
                              hintText: 'Menit',
                              border: InputBorder.none,
                              hintStyle:
                                  textTheme.bodySmall?.copyWith(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                  ) ??
                                  TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                  ),
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 8,
                              ),
                            ),
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _isRunning ? _stopTimer : _startTimer,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _isRunning
                                  ? AppColors.primary
                                  : AppColors.success.withOpacity(0.75),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                vertical: 8,
                                horizontal: 4,
                              ),
                            ),
                            icon: Icon(
                              _isRunning ? Icons.stop : Icons.play_arrow,
                              size: 18,
                            ),
                            label: Text(
                              _isRunning ? "Stop" : "Start",
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _resetTimer,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color.fromARGB(255, 134, 135, 137),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                vertical: 8,
                                horizontal: 4,
                              ),
                            ),
                            icon: const Icon(Icons.refresh, size: 18),
                            label: const Text(
                              "Reset",
                              style: TextStyle(fontSize: 13),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: screenHeight * 0.025),

                // 🔹 Grafik realtime
                Card(
                  color: AppColors.surfaceElevated,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: SizedBox(
                      height: screenHeight * 0.25,
                      child: LineChart(
                        LineChartData(
                          backgroundColor: AppColors.surface,
                          gridData: FlGridData(
                            show: true,
                            drawVerticalLine: true,
                            getDrawingHorizontalLine: (value) => FlLine(
                              color: AppColors.textPrimary.withOpacity(0.08),
                              strokeWidth: 1,
                            ),
                            getDrawingVerticalLine: (value) => FlLine(
                              color: AppColors.textPrimary.withOpacity(0.08),
                              strokeWidth: 1,
                            ),
                          ),
                          titlesData: FlTitlesData(
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 40,
                                interval: 10,
                                getTitlesWidget: (value, meta) {
                                  return Text(
                                    value.toInt().toString(),
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12,
                                    ),
                                  );
                                },
                              ),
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
                            border: Border.all(
                              color: AppColors.outline.withOpacity(0.35),
                              width: 1,
                            ),
                          ),
                          lineBarsData: [
                            LineChartBarData(
                              spots: _suhuHistory
                                  .map((e) => FlSpot(e.x, e.y))
                                  .toList(),
                              isCurved: true,
                              color: AppColors.success,
                              barWidth: 3,
                              dotData: FlDotData(show: false),
                              belowBarData: BarAreaData(
                                show: true,
                                color: AppColors.success.withOpacity(0.12),
                              ),
                            ),
                            LineChartBarData(
                              spots: _kelembapanHistory
                                  .map((e) => FlSpot(e.x, e.y))
                                  .toList(),
                              isCurved: true,
                              color: AppColors.secondary,
                              barWidth: 3,
                              dotData: FlDotData(show: false),
                              belowBarData: BarAreaData(
                                show: true,
                                color: AppColors.secondary.withOpacity(0.1),
                              ),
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
                  color: AppColors.surface,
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
                                color: AppColors.textPrimary,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete,
                                color: AppColors.error,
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
                                    style: TextStyle(
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                )
                              : ListView.builder(
                                  itemCount: _logs.length,
                                  itemBuilder: (context, index) => Text(
                                    _logs[index],
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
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

// 🔹 SensorGauge responsive angka + panah
class SensorGauge extends StatefulWidget {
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
  State<SensorGauge> createState() => _SensorGaugeState();
}

class _SensorGaugeState extends State<SensorGauge> {
  double oldValue = 0;

  @override
  void didUpdateWidget(covariant SensorGauge oldWidget) {
    super.didUpdateWidget(oldWidget);
    oldValue = oldWidget.value;
  }

  @override
  Widget build(BuildContext context) {
    double percent = (widget.value / widget.maxValue).clamp(0.0, 1.0);
    bool isUp = widget.value >= oldValue;

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.outline.withOpacity(0.15),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // 🔹 Gauge bulat
          SizedBox(
            width: 75,
            height: 75,
            child: Stack(
              fit: StackFit.expand,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: percent),
                  duration: const Duration(milliseconds: 800),
                  curve: Curves.easeOutCubic,
                  builder: (context, animatedValue, child) =>
                      CircularProgressIndicator(
                        value: animatedValue,
                        strokeWidth: 7,
                        backgroundColor: AppColors.textPrimary.withOpacity(0.1),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          widget.primaryColor,
                        ),
                      ),
                ),
                Icon(
                  widget.icon,
                  color: widget.primaryColor.withOpacity(0.9),
                  size: 28,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),

          // 🔹 Responsive layout judul + angka
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                bool isWide = constraints.maxWidth > 180;

                Widget angka = Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 500),
                      transitionBuilder: (child, animation) {
                        final offsetAnimation = Tween<Offset>(
                          begin: isUp
                              ? const Offset(0, 1)
                              : const Offset(0, -1),
                          end: Offset.zero,
                        ).animate(animation);

                        return SlideTransition(
                          position: offsetAnimation,
                          child: FadeTransition(
                            opacity: animation,
                            child: child,
                          ),
                        );
                      },
                      child: Text(
                        '${widget.value.toStringAsFixed(1)} ${widget.unit}',
                        key: ValueKey(widget.value.toStringAsFixed(1)),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: widget.primaryColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      isUp ? Icons.trending_up : Icons.trending_down,
                      color: isUp ? AppColors.success : AppColors.error,
                      size: 18,
                    ),
                  ],
                );

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    isWide
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                widget.title,
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              angka,
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.title,
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 4),
                              angka,
                            ],
                          ),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(
                      value: percent,
                      backgroundColor: AppColors.outline.withOpacity(0.35),
                      color: widget.primaryColor,
                      minHeight: 4,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
