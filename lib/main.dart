import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fl_chart/fl_chart.dart';

import 'threshold_settings_page.dart';
import 'emergency_contacts_page.dart';
import 'bluetooth_scan_page.dart';

void main() {
  runApp(const VitalTouchApp());
}

class VitalTouchApp extends StatelessWidget {
  const VitalTouchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VitalTouch',
      theme: ThemeData(primarySwatch: Colors.red),
      home: const DashboardPage(),
    );
  }
}

class HeartRateData {
  final DateTime time;
  final int bpm;

  HeartRateData(this.time, this.bpm);
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  List<HeartRateData> heartRateData = [];
  int currentBPM = 78;
  int minBPM = 60;
  int maxBPM = 120;

  bool isConnected = false;
  Timer? _bpmTimer;
  bool _alertShown = false;

  @override
  void initState() {
    super.initState();
    _loadThresholds();
  }

  Future<void> _loadThresholds() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      minBPM = prefs.getInt('min_bpm') ?? 60;
      maxBPM = prefs.getInt('max_bpm') ?? 120;
    });
  }

  void startMockBPMStream() {
    _bpmTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      setState(() {
        currentBPM = 70 + Random().nextInt(20);
        heartRateData.add(HeartRateData(DateTime.now(), currentBPM));
        if (heartRateData.length > 20) {
          heartRateData.removeAt(0);
        }

        if ((currentBPM < minBPM || currentBPM > maxBPM) && !_alertShown) {
          _alertShown = true;
          showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('⚠️ Warning'),
              content: Text('Heart rate $currentBPM bpm is outside the threshold!'),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _alertShown = false;
                  },
                  child: const Text('OK'),
                ),
              ],
            ),
          );
        }
      });
    });
  }

  @override
  void dispose() {
    _bpmTimer?.cancel();
    super.dispose();
  }

  Widget _buildHeartRateChart() {
    return SizedBox(
      height: 200,
      child: LineChart(
        LineChartData(
          titlesData: const FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: true, reservedSize: 30),
            ),
            bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: true),
          lineBarsData: [
            LineChartBarData(
              spots: heartRateData
                  .asMap()
                  .entries
                  .map(
                    (entry) => FlSpot(
                      entry.key.toDouble(),
                      entry.value.bpm.toDouble(),
                    ),
                  )
                  .toList(),
              isCurved: true,
              color: Colors.red,
              belowBarData: BarAreaData(show: false),
              dotData: const FlDotData(show: false),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('VitalTouch Dashboard'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ElevatedButton.icon(
              onPressed: () {
                if (!isConnected) {
                  setState(() {
                    isConnected = true;
                  });
                  startMockBPMStream();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Connected to VitalTouch-Mock")),
                  );
                }
              },
              icon: const Icon(Icons.bluetooth_searching),
              label: Text(isConnected ? "Connected" : "Scan / Connect"),
              style: ElevatedButton.styleFrom(
                backgroundColor: isConnected ? Colors.green : Colors.blueGrey,
                foregroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            const Text('Heart Rate:', style: TextStyle(fontSize: 24)),
            const SizedBox(height: 16),
            _buildHeartRateChart(),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () async {
                SharedPreferences prefs = await SharedPreferences.getInstance();
                List<String> contacts = prefs.getStringList('emergency_contacts') ?? [];

                if (!mounted) return;
                if (contacts.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("No emergency contacts found!")),
                  );
                } else {
                  for (var number in contacts) {
                    debugPrint("Sending SOS to $number...");
                  }
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("SOS sent to emergency contacts!")),
                  );
                }
              },
              icon: const Icon(Icons.warning),
              label: const Text("Send Emergency Alert"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const EmergencyContactsPage()),
                );
              },
              icon: const Icon(Icons.contacts),
              label: const Text("Manage Emergency Contacts"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ThresholdSettingsPage()),
                );
                await _loadThresholds(); // Reload after saving
              },
              icon: const Icon(Icons.settings),
              label: const Text("Set Heart Rate Thresholds"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const BluetoothScanPage()),
                );
              },
              icon: const Icon(Icons.bluetooth),
              label: const Text("Scan Bluetooth Devices"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
