import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/design_system/fusion_ui.dart';
import '../../models/energy_reading.dart';
import '../../providers/notification_provider.dart';
import '../../providers/savings_provider.dart';
import '../../providers/system_provider.dart';

class ManualReadingSheet extends StatefulWidget {
  const ManualReadingSheet({super.key});

  static Future<void> show(BuildContext context) {
    return FusionBottomSheet.show(
      context: context,
      title: 'Log Manual Reading',
      subtitle: 'Saved locally to SQLite as verified customer telemetry',
      builder: (_) => const ManualReadingSheet(),
    );
  }

  @override
  State<ManualReadingSheet> createState() => _ManualReadingSheetState();
}

class _ManualReadingSheetState extends State<ManualReadingSheet> {
  final _formKey = GlobalKey<FormState>();
  final _solarCtrl = TextEditingController(text: '2400');
  final _loadCtrl = TextEditingController(text: '1150');

  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;
  double _batteryPercent = 78;
  bool _gridUp = false;
  String _source = 'solar';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDate = now;
    _selectedTime = TimeOfDay.fromDateTime(now);
  }

  @override
  void dispose() {
    _solarCtrl.dispose();
    _loadCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    try {
      final timestamp = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );

      final reading = EnergyReading(
        timestamp: timestamp,
        solarWatts: double.parse(_solarCtrl.text.trim()),
        loadWatts: double.parse(_loadCtrl.text.trim()),
        batteryPercent: _batteryPercent,
        gridStatus: _gridUp,
        source: _source,
        origin: DataOrigin.manual,
      );

      final sys = context.read<SystemProvider>();
      final notif = context.read<NotificationProvider>();
      final sav = context.read<SavingsProvider>();

      await sys.addReading(reading, notif, sav.lifetimeSavings);

      if (!mounted) return;
      Navigator.pop(context);
      FusionSnackbar.show(
        context,
        'Manual reading saved to local history.',
        isSuccess: true,
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: FusionDatePicker(
                  label: 'Reading Date',
                  selectedDate: _selectedDate,
                  onDateSelected: (d) => setState(() => _selectedDate = d),
                ),
              ),
              const SizedBox(width: FusionSpacing.s12),
              Expanded(
                child: FusionTimePicker(
                  label: 'Reading Time',
                  selectedTime: _selectedTime,
                  onTimeSelected: (t) => setState(() => _selectedTime = t),
                ),
              ),
            ],
          ),
          const SizedBox(height: FusionSpacing.s12),
          Row(
            children: [
              Expanded(
                child: FusionTextField(
                  controller: _solarCtrl,
                  label: 'Solar (W)',
                  keyboardType: TextInputType.number,
                  prefixIcon: Icons.wb_sunny_outlined,
                  validator: (v) {
                    final num = double.tryParse(v ?? '');
                    if (num == null || num < 0 || num > 100000) {
                      return 'Enter 0–100000 W';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: FusionSpacing.s12),
              Expanded(
                child: FusionTextField(
                  controller: _loadCtrl,
                  label: 'Load (W)',
                  keyboardType: TextInputType.number,
                  prefixIcon: Icons.bolt_outlined,
                  validator: (v) {
                    final num = double.tryParse(v ?? '');
                    if (num == null || num < 0 || num > 100000) {
                      return 'Enter 0–100000 W';
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: FusionSpacing.s12),
          FusionSlider(
            label: 'Battery State of Charge',
            valueLabel: '${_batteryPercent.round()}%',
            value: _batteryPercent,
            min: 0,
            max: 100,
            divisions: 100,
            onChanged: (v) => setState(() => _batteryPercent = v),
          ),
          const SizedBox(height: FusionSpacing.s8),
          FusionDropdown<String>(
            label: 'Active Supply Source',
            value: _source,
            items: const ['solar', 'battery', 'grid'],
            itemLabel: (s) => s[0].toUpperCase() + s.substring(1),
            onChanged: (v) {
              if (v != null) setState(() => _source = v);
            },
          ),
          const SizedBox(height: FusionSpacing.s8),
          FusionSwitch(
            title: 'Utility Grid Available',
            subtitle: 'Toggle on when PHCN / DisCo supply is present',
            value: _gridUp,
            onChanged: (v) => setState(() => _gridUp = v),
          ),
          const SizedBox(height: FusionSpacing.s16),
          FusionPrimaryButton(
            label: 'Save Verified Reading',
            icon: Icons.check_rounded,
            isLoading: _saving,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}
