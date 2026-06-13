import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

import '../../providers/system_provider.dart';
import '../../providers/notification_provider.dart';
import '../../providers/savings_provider.dart';
import '../../models/energy_reading.dart';

class ManualReadingSheet {
  static void show(BuildContext context) {
    final solarCtrl = TextEditingController();
    final loadCtrl = TextEditingController();
    double batteryLevel = 50.0;
    bool gridUp = true;
    final now = DateTime.now();
    final format = DateFormat('MMM d, yyyy - h:mm a');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
                left: 24,
                right: 24,
                top: 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Log Manual Reading',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Timestamp
                  Row(
                    children: [
                      Icon(
                        Icons.access_time,
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54),
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        format.format(now),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Solar Watts
                  TextField(
                    controller: solarCtrl,
                    keyboardType: TextInputType.number,
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                    decoration: InputDecoration(
                      labelText: 'Solar generating now (W)',
                      labelStyle: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                      ),
                      filled: true,
                      fillColor: Theme.of(context).scaffoldBackgroundColor,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      prefixIcon: Icon(
                        Icons.wb_sunny,
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Load Watts
                  TextField(
                    controller: loadCtrl,
                    keyboardType: TextInputType.number,
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                    decoration: InputDecoration(
                      labelText: 'Current load (estimated W)',
                      labelStyle: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                      ),
                      filled: true,
                      fillColor: Theme.of(context).scaffoldBackgroundColor,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      prefixIcon: Icon(
                        Icons.electrical_services,
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Battery Slider
                  Text(
                    'Current battery level',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54),
                      fontSize: 14,
                    ),
                  ),
                  Row(
                    children: [
                      Icon(
                        Icons.battery_charging_full,
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54),
                      ),
                      Expanded(
                        child: Slider(
                          value: batteryLevel,
                          min: 0,
                          max: 100,
                          divisions: 100,
                          activeColor: Theme.of(context).colorScheme.primary,
                          label: '${batteryLevel.toInt()}%',
                          onChanged: (val) {
                            setModalState(() => batteryLevel = val);
                          },
                        ),
                      ),
                      Text(
                        '${batteryLevel.toInt()}%',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Grid Status
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              gridUp ? Icons.power : Icons.power_off,
                              color: gridUp
                                  ? Colors.blueAccent
                                  : Theme.of(context).colorScheme.onSurface.withOpacity(0.54),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              gridUp ? 'Grid Up' : 'Grid Down',
                              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                            ),
                          ],
                        ),
                        Switch(
                          value: gridUp,
                          activeColor: Theme.of(context).colorScheme.primary,
                          onChanged: (val) {
                            setModalState(() => gridUp = val);
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Save Button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: () async {
                        final solarW = double.tryParse(solarCtrl.text) ?? 0.0;
                        final loadW = double.tryParse(loadCtrl.text) ?? 0.0;

                        String source = 'battery';
                        if (solarW > loadW && !gridUp) source = 'solar';
                        if (gridUp) source = 'grid';

                        final reading = EnergyReading(
                          timestamp: now,
                          solarWatts: solarW,
                          loadWatts: loadW,
                          batteryPercent: batteryLevel,
                          gridStatus: gridUp,
                          source: source,
                        );

                        // Save to system provider
                        ctx.read<SystemProvider>().addReading(
                          reading,
                          ctx.read<NotificationProvider>(),
                          ctx.read<SavingsProvider>().lifetimeSavings,
                        );

                        // Persist to SharedPreferences list
                        final prefs = await SharedPreferences.getInstance();
                        final existingJson = prefs.getStringList('manual_readings') ?? [];
                        existingJson.add(jsonEncode(reading.toJson()));
                        await prefs.setStringList('manual_readings', existingJson);

                        if (ctx.mounted) {
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Reading saved — dashboard updated ✓',
                                style: TextStyle(
                                  color: Theme.of(ctx).colorScheme.onSurface,
                                ),
                              ),
                              backgroundColor: Colors.green,
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        }
                      },
                      child: const Text(
                        'Save Reading',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
