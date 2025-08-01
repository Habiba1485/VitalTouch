import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThresholdSettingsPage extends StatefulWidget {
  const ThresholdSettingsPage({Key? key}) : super(key: key);

  @override
  State<ThresholdSettingsPage> createState() => _ThresholdSettingsPageState();
}

class _ThresholdSettingsPageState extends State<ThresholdSettingsPage> {
  double minThreshold = 60;
  double maxThreshold = 120;

  @override
  void initState() {
    super.initState();
    loadThresholds();
  }

  // تحميل القيم المحفوظة إن وجدت
  void loadThresholds() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      minThreshold = (prefs.getInt('min_bpm') ?? 60).toDouble();
      maxThreshold = (prefs.getInt('max_bpm') ?? 120).toDouble();
    });
  }

  // حفظ القيم عند الضغط على الزر
  Future<void> saveThresholds() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt('min_bpm', minThreshold.toInt());
    await prefs.setInt('max_bpm', maxThreshold.toInt());
    debugPrint("Saved thresholds: $minThreshold - $maxThreshold");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Heart Rate Thresholds")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text("Minimum Heart Rate: ${minThreshold.toInt()} bpm"),
            Slider(
              value: minThreshold,
              min: 40,
              max: 100,
              divisions: 12,
              label: minThreshold.toInt().toString(),
              onChanged: (value) {
                setState(() {
                  minThreshold = value;
                });
              },
            ),
            const SizedBox(height: 20),
            Text("Maximum Heart Rate: ${maxThreshold.toInt()} bpm"),
            Slider(
              value: maxThreshold,
              min: 100,
              max: 200,
              divisions: 20,
              label: maxThreshold.toInt().toString(),
              onChanged: (value) {
                setState(() {
                  maxThreshold = value;
                });
              },
            ),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: () async {
                await saveThresholds();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Thresholds saved!")),
                );
                Navigator.pop(context);
              },
              icon: const Icon(Icons.save),
              label: const Text("Save Thresholds"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
