import 'package:flutter/material.dart';
import '../core/design_system/fusion_ui.dart';
import '../models/installer.dart';

class InstallersView extends StatefulWidget {
  const InstallersView({super.key});

  @override
  State<InstallersView> createState() => _InstallersViewState();
}

class _InstallersViewState extends State<InstallersView> {
  String _region = 'All';
  String _query = '';

  static final List<Installer> _sampleInstallers = [
    Installer(
      id: 'inst-1',
      name: 'SunGrid Engineering Ltd.',
      region: 'Lagos',
      specialization: ['Hybrid Inverters', 'Lithium Banks', 'Panel Cleaning'],
      rating: 4.9,
      reviewCount: 42,
      isAvailable: true,
      phone: '+2348000000101',
      whatsappNumber: '+2348000000101',
      certifications: ['NEMSA Certified', 'COREN Registered'],
      isVerified: false,
      bio: 'Sample installer profile specializing in residential 5–15 kVA hybrid solar commissioning across Lekki and Ikeja.',
      yearsOfExperience: 7,
      completedJobs: 185,
      responseTimeMinutes: 35,
      serviceAreas: ['Lekki', 'Victoria Island', 'Ikeja', 'Ikoyi'],
      businessAddress: 'Plot 14, Admiralty Way, Lekki Phase 1, Lagos',
    ),
    Installer(
      id: 'inst-2',
      name: 'ArewaClean Solar Services',
      region: 'Abuja',
      specialization: ['Panel Maintenance', 'Harmattan Cleaning', 'Diagnostics'],
      rating: 4.8,
      reviewCount: 29,
      isAvailable: true,
      phone: '+2348000000202',
      whatsappNumber: '+2348000000202',
      certifications: ['REAN Member', 'IEC Safety'],
      isVerified: false,
      bio: 'Sample regional solar diagnostics and seasonal array cleaning team serving Wuse, Maitama, and Gwarinpa.',
      yearsOfExperience: 5,
      completedJobs: 112,
      responseTimeMinutes: 45,
      serviceAreas: ['Wuse II', 'Maitama', 'Gwarinpa'],
      businessAddress: 'Suite 204, Aminu Kano Crescent, Wuse II, Abuja',
    ),
    Installer(
      id: 'inst-3',
      name: 'DeltaVolt Power Systems',
      region: 'Port Harcourt',
      specialization: ['Battery Audits', 'Surge Protection', 'Inverter Repair'],
      rating: 4.7,
      reviewCount: 18,
      isAvailable: false,
      phone: '+2348000000303',
      whatsappNumber: '+2348000000303',
      certifications: ['COREN Registered'],
      isVerified: false,
      bio: 'Sample partner technician team focused on hybrid inverter repairs, earthing upgrades, and battery balancing.',
      yearsOfExperience: 6,
      completedJobs: 94,
      responseTimeMinutes: 60,
      serviceAreas: ['GRA Phase 2', 'Trans-Amadi', 'Rumuokoro'],
      businessAddress: 'No. 28 Evo Road, GRA Phase 2, Port Harcourt',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    final filtered = _sampleInstallers.where((inst) {
      final matchesRegion = _region == 'All' || inst.region == _region;
      final q = _query.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          inst.name.toLowerCase().contains(q) ||
          inst.specialization.any((s) => s.toLowerCase().contains(q));
      return matchesRegion && matchesQuery;
    }).toList();

    return Scaffold(
      backgroundColor: colors.background,
      appBar: FusionAppBar(
        title: 'Solar Installers',
        actions: [
          TextButton(
            onPressed: () => Navigator.pushNamed(context, '/become-vendor'),
            child: const Text('Apply'),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: FusionSpacing.screenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FusionCard(
                backgroundColor: colors.info.withValues(alpha: 0.08),
                borderColor: colors.info.withValues(alpha: 0.25),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline_rounded, color: colors.info, size: 20),
                    const SizedBox(width: FusionSpacing.s12),
                    Expanded(
                      child: Text(
                        'Sample Partner Directory: Profiles below illustrate the VoltNaira installer & maintenance booking experience before live marketplace vetting launches.',
                        style: FusionTypography.caption(colors),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: FusionSpacing.s16),
              FusionTextField(
                label: 'Search installers or services',
                hint: 'Panel cleaning, Lithium, Lekki…',
                prefixIcon: Icons.search_rounded,
                onChanged: (v) => setState(() => _query = v),
              ),
              const SizedBox(height: FusionSpacing.s12),
              ChartTimeSelector(
                options: const ['All', 'Lagos', 'Abuja', 'Port Harcourt'],
                selected: _region,
                onSelected: (v) => setState(() => _region = v),
              ),
              const SizedBox(height: FusionSpacing.s16),
              if (filtered.isEmpty)
                const EmptyState(
                  icon: Icons.engineering_outlined,
                  title: 'No installers match your search',
                  description: 'Try clearing filters or selecting All regions.',
                )
              else
                ...filtered.map(
                  (inst) => Padding(
                    padding: const EdgeInsets.only(bottom: FusionSpacing.s12),
                    child: FusionCard(
                      onTap: () => Navigator.pushNamed(
                        context,
                        '/installer-profile',
                        arguments: inst,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: colors.softAccent,
                                  borderRadius: FusionRadius.mdBorder,
                                ),
                                child: Icon(Icons.engineering_rounded,
                                    color: colors.primary),
                              ),
                              const SizedBox(width: FusionSpacing.s12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(inst.name,
                                        style: FusionTypography.h3(colors)),
                                    Text(
                                      '${inst.region} · ${inst.yearsOfExperience} yrs exp · ~${inst.responseTimeMinutes}m response',
                                      style: FusionTypography.caption(colors),
                                    ),
                                  ],
                                ),
                              ),
                              StatusBadge(
                                label: inst.isAvailable
                                    ? 'Sample Available'
                                    : 'Busy',
                                kind: inst.isAvailable
                                    ? FusionStatusKind.healthy
                                    : FusionStatusKind.neutral,
                              ),
                            ],
                          ),
                          const SizedBox(height: FusionSpacing.s12),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: inst.specialization
                                .map(
                                  (s) => StatusBadge(
                                    label: s,
                                    kind: FusionStatusKind.info,
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: FusionSpacing.s8),
              FusionSecondaryButton(
                label: 'Apply as Certified Solar Partner',
                icon: Icons.handshake_outlined,
                onPressed: () => Navigator.pushNamed(context, '/become-vendor'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
