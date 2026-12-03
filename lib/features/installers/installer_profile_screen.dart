import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/design_system/fusion_ui.dart';
import '../../models/installer.dart';

class InstallerProfileScreen extends StatelessWidget {
  const InstallerProfileScreen({super.key});

  Future<void> _launchUri(BuildContext context, Uri uri, String errorMsg) async {
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else if (context.mounted) {
      FusionSnackbar.show(
        context,
        errorMsg,
      );
    }
  }

  void _showBookingSheet(BuildContext context, Installer inst) {
    final noteCtrl = TextEditingController();
    var service = inst.specialization.isNotEmpty
        ? inst.specialization.first
        : 'System Inspection';

    FusionBottomSheet.show(
      context: context,
      title: 'Request Service Inquiry',
      subtitle: 'Sample booking workflow for ${inst.name}',
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Column(
          children: [
            FusionDropdown<String>(
              label: 'Service Needed',
              value: service,
              items: inst.specialization.isNotEmpty
                  ? inst.specialization
                  : const ['System Inspection'],
              onChanged: (v) {
                if (v != null) setSheetState(() => service = v);
              },
            ),
            const SizedBox(height: FusionSpacing.s12),
            FusionTextField(
              controller: noteCtrl,
              label: 'Notes / Symptoms',
              hint: 'Dust on array, inverter error code, or battery audit',
              maxLines: 3,
            ),
            const SizedBox(height: FusionSpacing.s16),
            FusionPrimaryButton(
              label: 'Submit Sample Request',
              icon: Icons.send_rounded,
              onPressed: () {
                Navigator.pop(ctx);
                FusionSnackbar.show(
                  context,
                  'Sample inquiry prepared for ${inst.name} ($service).',
                  isSuccess: true,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    final arg = ModalRoute.of(context)?.settings.arguments;
    if (arg is! Installer) {
      return Scaffold(
        backgroundColor: colors.background,
        appBar: const FusionAppBar(title: 'Installer Profile'),
        body: Padding(
          padding: FusionSpacing.screenPadding,
          child: EmptyState(
            icon: Icons.engineering_outlined,
            title: 'Installer not selected',
            description: 'Pick an installer from the directory to view details.',
            primaryActionLabel: 'Go Back',
            onPrimaryAction: () => Navigator.pop(context),
          ),
        ),
      );
    }

    final inst = arg;
    return Scaffold(
      backgroundColor: colors.background,
      appBar: FusionAppBar(title: inst.name),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: FusionSpacing.screenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FusionCard(
                elevated: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: colors.softAccent,
                            borderRadius: FusionRadius.lgBorder,
                          ),
                          child: Icon(
                            Icons.engineering_rounded,
                            color: colors.primary,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: FusionSpacing.s16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(inst.name, style: FusionTypography.h2(colors)),
                              const SizedBox(height: 4),
                              Text(
                                '${inst.region} · ${inst.businessAddress}',
                                style: FusionTypography.caption(colors),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: FusionSpacing.s12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        const StatusBadge(
                          label: 'Sample Directory Listing',
                          kind: FusionStatusKind.info,
                        ),
                        StatusBadge(
                          label: '${inst.rating.toStringAsFixed(1)}★ (${inst.reviewCount})',
                          kind: FusionStatusKind.healthy,
                        ),
                      ],
                    ),
                    const SizedBox(height: FusionSpacing.s12),
                    Text(
                      inst.bio,
                      style: FusionTypography.bodySecondary(colors),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: FusionSpacing.s16),
              FusionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Specializations & Service Areas',
                        style: FusionTypography.h3(colors)),
                    const SizedBox(height: FusionSpacing.s12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ...inst.specialization.map(
                          (s) => StatusBadge(label: s, kind: FusionStatusKind.info),
                        ),
                        ...inst.certifications.map(
                          (c) => StatusBadge(label: c, kind: FusionStatusKind.healthy),
                        ),
                      ],
                    ),
                    if (inst.serviceAreas.isNotEmpty) ...[
                      const SizedBox(height: FusionSpacing.s12),
                      Text(
                        'Areas: ${inst.serviceAreas.join(', ')}',
                        style: FusionTypography.caption(colors),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: FusionSpacing.s16),
              FusionPrimaryButton(
                label: 'Request Service Booking',
                icon: Icons.calendar_today_outlined,
                onPressed: () => _showBookingSheet(context, inst),
              ),
              const SizedBox(height: FusionSpacing.s12),
              Row(
                children: [
                  Expanded(
                    child: FusionSecondaryButton(
                      label: 'Call',
                      icon: Icons.call_outlined,
                      onPressed: () => _launchUri(
                        context,
                        Uri.parse('tel:${inst.phone}'),
                        'Phone dialer unavailable on this device.',
                      ),
                    ),
                  ),
                  const SizedBox(width: FusionSpacing.s12),
                  Expanded(
                    child: FusionSecondaryButton(
                      label: 'WhatsApp',
                      icon: Icons.chat_outlined,
                      onPressed: () {
                        final clean = (inst.whatsappNumber.isNotEmpty
                                ? inst.whatsappNumber
                                : inst.phone)
                            .replaceAll('+', '')
                            .replaceAll(' ', '');
                        _launchUri(
                          context,
                          Uri.parse('https://wa.me/$clean'),
                          'Could not open WhatsApp.',
                        );
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
