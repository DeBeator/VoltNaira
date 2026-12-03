import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/design_system/fusion_ui.dart';
import '../../providers/user_provider.dart';

class BecomeVendorScreen extends StatefulWidget {
  const BecomeVendorScreen({super.key});

  @override
  State<BecomeVendorScreen> createState() => _BecomeVendorScreenState();
}

class _BecomeVendorScreenState extends State<BecomeVendorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _bizCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _cityCtrl = TextEditingController(text: 'Lagos');
  final _specCtrl = TextEditingController(text: 'Hybrid Inverters, Solar Cleaning');
  bool _submitting = false;

  @override
  void dispose() {
    _bizCtrl.dispose();
    _phoneCtrl.dispose();
    _cityCtrl.dispose();
    _specCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    try {
      await context.read<UserProvider>().updateField(
            fullName: _bizCtrl.text.trim(),
            phone: _phoneCtrl.text.trim(),
            city: _cityCtrl.text.trim(),
            isVendor: true,
          );
      if (!mounted) return;
      FusionSnackbar.show(
        context,
        'Partner draft saved locally on this device.',
        isSuccess: true,
      );
      Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return Scaffold(
      backgroundColor: colors.background,
      appBar: const FusionAppBar(title: 'Partner Application'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: FusionSpacing.screenPadding,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FusionCard(
                  child: Text(
                    'Register your solar installation or panel maintenance business for the upcoming VoltNaira partner network.',
                    style: FusionTypography.bodySecondary(colors),
                  ),
                ),
                const SizedBox(height: FusionSpacing.s16),
                FusionCard(
                  elevated: true,
                  child: Column(
                    children: [
                      FusionTextField(
                        controller: _bizCtrl,
                        label: 'Business / Technician Name',
                        prefixIcon: Icons.business_outlined,
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Enter business name'
                            : null,
                      ),
                      const SizedBox(height: FusionSpacing.s12),
                      FusionTextField(
                        controller: _phoneCtrl,
                        label: 'Phone / WhatsApp',
                        keyboardType: TextInputType.phone,
                        prefixIcon: Icons.phone_outlined,
                        validator: (v) => (v == null || v.trim().length < 7)
                            ? 'Enter valid contact number'
                            : null,
                      ),
                      const SizedBox(height: FusionSpacing.s12),
                      FusionTextField(
                        controller: _cityCtrl,
                        label: 'Primary Service Region',
                        prefixIcon: Icons.location_on_outlined,
                      ),
                      const SizedBox(height: FusionSpacing.s12),
                      FusionTextField(
                        controller: _specCtrl,
                        label: 'Specializations',
                        maxLines: 2,
                        prefixIcon: Icons.build_outlined,
                      ),
                      const SizedBox(height: FusionSpacing.s20),
                      FusionPrimaryButton(
                        label: 'Save Partner Application',
                        isLoading: _submitting,
                        onPressed: _submit,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
