import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/design_system/fusion_ui.dart';
import '../../models/user_profile.dart';
import '../../providers/user_provider.dart';

enum _AuthMode { signIn, register, reset }

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();

  _AuthMode _mode = _AuthMode.register;
  String _selectedCity = 'Lagos';
  bool _obscurePassword = true;
  bool _isSubmitting = false;
  bool _awaitingVerification = false;
  bool _resetSent = false;

  static const _cities = [
    'Lagos',
    'Abuja (FCT)',
    'Port Harcourt',
    'Ibadan',
    'Kano',
    'Enugu',
    'Benin City',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    final existing = context.read<UserProvider>().userProfile;
    if (existing != null) {
      _nameCtrl.text = existing.fullName;
      _emailCtrl.text = existing.email;
      _phoneCtrl.text = existing.phone;
      if (_cities.contains(existing.city)) {
        _selectedCity = existing.city;
      }
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_mode == _AuthMode.reset) {
      if (!_emailCtrl.text.contains('@')) {
        FusionSnackbar.show(
          context,
          'Enter a valid email address to continue.',
          isError: true,
        );
        return;
      }
      setState(() => _resetSent = true);
      FusionSnackbar.show(
        context,
        'Local recovery workflow ready — no remote email server is attached in this build.',
      );
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    if (_mode == _AuthMode.register && !_awaitingVerification) {
      setState(() => _awaitingVerification = true);
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final userProvider = context.read<UserProvider>();
      final existing = userProvider.userProfile;
      final fullName = _nameCtrl.text.trim().isNotEmpty
          ? _nameCtrl.text.trim()
          : (existing?.fullName.isNotEmpty == true
                ? existing!.fullName
                : _emailCtrl.text.split('@').first);

      await userProvider.saveProfile(
        UserProfile(
          fullName: fullName,
          email: _emailCtrl.text.trim(),
          phone: _phoneCtrl.text.trim(),
          city: _selectedCity,
          isVendor: existing?.isVendor ?? false,
          joinedDate: existing?.joinedDate ?? DateTime.now(),
        ),
      );

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('is_logged_in', true);
      final setupComplete = prefs.getBool('hardware_setup_complete') ?? false;

      if (!mounted) return;
      if (setupComplete) {
        Navigator.pushNamedAndRemoveUntil(context, '/dashboard', (_) => false);
      } else {
        Navigator.pushNamed(context, '/theme-selection');
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return Scaffold(
      backgroundColor: colors.background,
      appBar: const FusionAppBar(title: 'Account Access'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: FusionSpacing.screenPadding,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FusionCard(
                  backgroundColor: colors.info.withValues(alpha: 0.08),
                  borderColor: colors.info.withValues(alpha: 0.25),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.shield_outlined, color: colors.info, size: 20),
                      const SizedBox(width: FusionSpacing.s12),
                      Expanded(
                        child: Text(
                          'Local Device Account: Credentials and household details are stored privately on this device. Cloud authentication sync is planned for a future release.',
                          style: FusionTypography.caption(colors),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: FusionSpacing.s16),
                Row(
                  children: [
                    _ModeChip(
                      label: 'Sign Up',
                      selected: _mode == _AuthMode.register,
                      onTap: () => setState(() {
                        _mode = _AuthMode.register;
                        _awaitingVerification = false;
                        _resetSent = false;
                      }),
                    ),
                    const SizedBox(width: FusionSpacing.s8),
                    _ModeChip(
                      label: 'Sign In',
                      selected: _mode == _AuthMode.signIn,
                      onTap: () => setState(() {
                        _mode = _AuthMode.signIn;
                        _awaitingVerification = false;
                        _resetSent = false;
                      }),
                    ),
                    const SizedBox(width: FusionSpacing.s8),
                    _ModeChip(
                      label: 'Reset',
                      selected: _mode == _AuthMode.reset,
                      onTap: () => setState(() {
                        _mode = _AuthMode.reset;
                        _awaitingVerification = false;
                        _resetSent = false;
                      }),
                    ),
                  ],
                ),
                const SizedBox(height: FusionSpacing.s20),
                if (_awaitingVerification && _mode == _AuthMode.register) ...[
                  FusionCard(
                    elevated: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const StatusBadge(
                          label: 'Local Verification Step',
                          kind: FusionStatusKind.info,
                        ),
                        const SizedBox(height: FusionSpacing.s12),
                        Text(
                          'Confirm your household email',
                          style: FusionTypography.h2(colors),
                        ),
                        const SizedBox(height: FusionSpacing.s8),
                        Text(
                          'Enter any 6-digit confirmation code to confirm ${_emailCtrl.text.trim()} on this device (prototype verification step).',
                          style: FusionTypography.bodySecondary(colors),
                        ),
                        const SizedBox(height: FusionSpacing.s16),
                        FusionTextField(
                          controller: _otpCtrl,
                          label: '6-digit Confirmation Code',
                          hint: '123456',
                          keyboardType: TextInputType.number,
                          maxLength: 6,
                          prefixIcon: Icons.verified_user_outlined,
                          validator: (v) {
                            if (v == null || v.trim().length < 4) {
                              return 'Enter at least 4 digits to verify locally';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: FusionSpacing.s16),
                        FusionPrimaryButton(
                          label: 'Verify & Continue',
                          isLoading: _isSubmitting,
                          onPressed: _submit,
                        ),
                        const SizedBox(height: FusionSpacing.s8),
                        FusionSecondaryButton(
                          label: 'Edit Details',
                          onPressed: () =>
                              setState(() => _awaitingVerification = false),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  FusionCard(
                    elevated: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _mode == _AuthMode.register
                              ? 'Create your VoltNaira profile'
                              : (_mode == _AuthMode.signIn
                                    ? 'Welcome back'
                                    : 'Reset local access'),
                          style: FusionTypography.h2(colors),
                        ),
                        const SizedBox(height: FusionSpacing.s16),
                        if (_mode == _AuthMode.register) ...[
                          FusionTextField(
                            controller: _nameCtrl,
                            label: 'Full Name',
                            hint: 'Adebayo Ogunlesi',
                            prefixIcon: Icons.person_outline_rounded,
                            validator: (v) =>
                                (v == null || v.trim().length < 2)
                                    ? 'Enter your full name'
                                    : null,
                          ),
                          const SizedBox(height: FusionSpacing.s12),
                        ],
                        FusionTextField(
                          controller: _emailCtrl,
                          label: 'Email Address',
                          hint: 'name@example.com',
                          keyboardType: TextInputType.emailAddress,
                          prefixIcon: Icons.email_outlined,
                          validator: (v) =>
                              (v == null || !v.contains('@'))
                                  ? 'Enter a valid email'
                                  : null,
                        ),
                        if (_mode != _AuthMode.reset) ...[
                          const SizedBox(height: FusionSpacing.s12),
                          if (_mode == _AuthMode.register) ...[
                            FusionTextField(
                              controller: _phoneCtrl,
                              label: 'Phone Number (Optional)',
                              hint: '+234 800 000 0000',
                              keyboardType: TextInputType.phone,
                              prefixIcon: Icons.phone_outlined,
                            ),
                            const SizedBox(height: FusionSpacing.s12),
                            FusionDropdown<String>(
                              label: 'City / Region',
                              value: _selectedCity,
                              items: _cities,
                              prefixIcon: Icons.location_on_outlined,
                              onChanged: (v) {
                                if (v != null) setState(() => _selectedCity = v);
                              },
                            ),
                            const SizedBox(height: FusionSpacing.s12),
                          ],
                          FusionTextField(
                            controller: _passwordCtrl,
                            label: 'Passcode / Password',
                            obscureText: _obscurePassword,
                            prefixIcon: Icons.lock_outline_rounded,
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                              onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword,
                              ),
                            ),
                            validator: (v) => (v == null || v.length < 6)
                                ? 'Minimum 6 characters'
                                : null,
                          ),
                          if (_mode == _AuthMode.register) ...[
                            const SizedBox(height: FusionSpacing.s12),
                            FusionTextField(
                              controller: _confirmPasswordCtrl,
                              label: 'Confirm Password',
                              obscureText: _obscurePassword,
                              prefixIcon: Icons.lock_reset_outlined,
                              validator: (v) => v != _passwordCtrl.text
                                  ? 'Passwords do not match'
                                  : null,
                            ),
                          ],
                        ],
                        if (_resetSent) ...[
                          const SizedBox(height: FusionSpacing.s12),
                          const StatusBadge(
                            label:
                                'Local profile remains accessible via Sign In.',
                            kind: FusionStatusKind.healthy,
                          ),
                        ],
                        const SizedBox(height: FusionSpacing.s20),
                        FusionPrimaryButton(
                          label: _mode == _AuthMode.register
                              ? 'Continue to Verification'
                              : (_mode == _AuthMode.signIn
                                    ? 'Sign In'
                                    : 'Prepare Reset'),
                          isLoading: _isSubmitting,
                          onPressed: _submit,
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: FusionSpacing.s16),
                FusionSecondaryButton(
                  label: 'Skip Sign In & Configure System',
                  onPressed: () async {
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.setBool('is_logged_in', true);
                    if (!context.mounted) return;
                    Navigator.pushNamed(context, '/theme-selection');
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ModeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ModeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.fusionColors;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: FusionRadius.pillBorder,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? colors.primary : colors.surface,
            borderRadius: FusionRadius.pillBorder,
            border: Border.all(
              color: selected ? colors.primary : colors.border,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: FusionTypography.label(colors).copyWith(
              color: selected ? colors.onPrimary : colors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
