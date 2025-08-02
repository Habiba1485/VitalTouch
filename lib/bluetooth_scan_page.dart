import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class BluetoothScanPage extends StatefulWidget {
  const BluetoothScanPage({super.key});

  @override
  State<BluetoothScanPage> createState() => _BluetoothScanPageState();
}

class _BluetoothScanPageState extends State<BluetoothScanPage> {
  List<ScanResult> devices = [];
  StreamSubscription<List<ScanResult>>? _scanSubscription;

  @override
  void initState() {
    super.initState();
    startScan();
  }






  Future<void> startScan() async {
    try {
      await FlutterBluePlus.startScan(timeout: const Duration(seconds: 5));
      _scanSubscription = FlutterBluePlus.scanResults.listen((results) {
        if (!mounted) return;
        setState(() {
          devices = results;
        });
      });
    } catch (e) {
      debugPrint("Scan failed: $e");
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Bluetooth scan failed")));
    }
  }

  @override
  void dispose() {
    _scanSubscription?.cancel();
    FlutterBluePlus.stopScan();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Scan Bluetooth Devices")),
      body: devices.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: devices.length,
              itemBuilder: (context, index) {
                final device = devices[index].device;

                return ListTile(
                  title: Text(
                    device.platformName.isEmpty
                        ? 'Unknown Device'
                        : device.platformName,
                  ),
                  subtitle: Text(device.remoteId.str),
                  trailing: ElevatedButton(
                    child: const Text("Connect"),
                    onPressed: () async {
                      try {
                        await device.connect();
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              "Connected to ${device.platformName}",
                            ),
                          ),
                        );
                      } catch (e) {
                        debugPrint("Connection failed: $e");
                      }
                    },
                  ),
                );
              },
            ),
    );
  }
}
