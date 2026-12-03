import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/design_system/fusion_ui.dart';

class MaintenanceTask {
  final String id;
  final String title;
  final String cadence;
  final bool completed;

  const MaintenanceTask({
    required this.id,
    required this.title,
    required this.cadence,
    this.completed = false,
  });

  MaintenanceTask copyWith({bool? completed}) => MaintenanceTask(
        id: id,
        title: title,
        cadence: cadence,
        completed: completed ?? this.completed,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'cadence': cadence,
        'completed': completed,
      };

  factory MaintenanceTask.fromJson(Map<String, dynamic> json) =>
      MaintenanceTask(
        id: json['id']?.toString() ?? '',
        title: json['title']?.toString() ?? 'Task',
        cadence: json['cadence']?.toString() ?? 'Seasonal',
        completed: json['completed'] == true,
      );
}

class MaintenanceScreen extends StatefulWidget {
  const MaintenanceScreen({super.key});

  @override
  State<MaintenanceScreen> createState() => _MaintenanceScreenState();
}

class _MaintenanceScreenState extends State<MaintenanceScreen> {
  static const _storageKey = 'fusion_maintenance_tasks_v1';

  List<MaintenanceTask> _tasks = const [
    MaintenanceTask(
      id: 'clean-panels',
      title: 'Wash rooftop solar panels (Harmattan dust)',
      cadence: 'Every 4 weeks',
    ),
    MaintenanceTask(
      id: 'check-terminals',
      title: 'Inspect battery terminals & DC breaker tightness',
      cadence: 'Every 3 months',
    ),
    MaintenanceTask(
      id: 'inverter-filter',
      title: 'Clear inverter cooling fan intake vents',
      cadence: 'Every 2 months',
    ),
    MaintenanceTask(
      id: 'distilled-water',
      title: 'Top up tubular lead-acid battery electrolyte (if applicable)',
      cadence: 'Monthly check',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        final list = (jsonDecode(raw) as List<dynamic>)
            .whereType<Map<String, dynamic>>()
            .map(MaintenanceTask.fromJson)
            .toList();
        if (mounted && list.isNotEmpty) {
          setState(() => _tasks = list);
        }
      }
    } catch (_) {}
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _storageKey,
        jsonEncode(_tasks.map((t) => t.toJson()).toList()),
      );
    } catch (_) {}
  }

  void _addCustomTask() {
    final titleCtrl = TextEditingController();
    final cadenceCtrl = TextEditingController(text: 'Custom reminder');
    FusionBottomSheet.show(
      context: context,
      title: 'Add Maintenance Reminder',
      builder: (ctx) => Column(
        children: [
          FusionTextField(
            controller: titleCtrl,
            label: 'Task Title',
            hint: 'Inspect earthing rod & surge arrester',
          ),
          const SizedBox(height: FusionSpacing.s12),
          FusionTextField(
            controller: cadenceCtrl,
            label: 'Schedule / Frequency',
          ),
          const SizedBox(height: FusionSpacing.s16),
          FusionPrimaryButton(
            label: 'Add Task',
            onPressed: () {
              if (titleCtrl.text.trim().isEmpty) return;
              setState(() {
                _tasks = [
                  ..._tasks,
                  MaintenanceTask(
                    id: DateTime.now().microsecondsSinceEpoch.toString(),
                    title: titleCtrl.text.trim(),
                    cadence: cadenceCtrl.text.trim(),
                  ),
                ];
              });
              _save();
              Navigator.pop(ctx);
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return Scaffold(
      backgroundColor: colors.background,
      appBar: FusionAppBar(
        title: 'Maintenance & Care',
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: _addCustomTask,
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: FusionSpacing.screenPadding,
          children: [
            FusionCard(
              child: Text(
                'Preventive care keeps solar yield strong during dry Harmattan months and reduces inverter thermal strain.',
                style: FusionTypography.bodySecondary(colors),
              ),
            ),
            const SizedBox(height: FusionSpacing.s16),
            ...List.generate(_tasks.length, (i) {
              final task = _tasks[i];
              return Padding(
                padding: const EdgeInsets.only(bottom: FusionSpacing.s12),
                child: FusionCard(
                  onTap: () {
                    setState(() {
                      _tasks[i] = task.copyWith(completed: !task.completed);
                    });
                    _save();
                  },
                  child: Row(
                    children: [
                      Icon(
                        task.completed
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        color: task.completed
                            ? colors.success
                            : colors.textSecondary,
                      ),
                      const SizedBox(width: FusionSpacing.s12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              task.title,
                              style: FusionTypography.body(colors).copyWith(
                                decoration: task.completed
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              task.cadence,
                              style: FusionTypography.caption(colors),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: FusionSpacing.s12),
            FusionPrimaryButton(
              label: 'Book Technician Inspection',
              icon: Icons.engineering_outlined,
              onPressed: () => Navigator.pushNamed(context, '/installers'),
            ),
          ],
        ),
      ),
    );
  }
}
