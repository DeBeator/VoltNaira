import 'package:flutter/material.dart';

class BecomeVendorScreen extends StatefulWidget {
  const BecomeVendorScreen({Key? key}) : super(key: key);

  @override
  State<BecomeVendorScreen> createState() => _BecomeVendorScreenState();
}

class _BecomeVendorScreenState extends State<BecomeVendorScreen> {
  final PageController _pageController = PageController();
  int _currentStep = 0;

  // Form State
  String _businessName = '';
  String _region = 'Lagos';
  List<String> _specializations = [];
  
  final List<String> _availableSpecializations = [
    "Hybrid Inverter", "Lithium Battery Setup", "Off-Grid Systems", 
    "Panel Cleaning", "Emergency Repair", "Grid-Tie"
  ];
  final List<String> _cities = ['Lagos', 'Abuja', 'Port Harcourt', 'Ibadan', 'Kano', 'Enugu', 'Benin City'];

  void _nextStep() {
    if (_currentStep < 2) {
      _pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
      setState(() => _currentStep++);
    }
  }

  void _simulatePayment() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Flutterwave payment successful! ₦5,000 received.', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.greenAccent.shade700,
      ),
    );
    _nextStep();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('List Your Business', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: PageView(
          controller: _pageController,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            _buildStep1(context),
            _buildStep2(context),
            _buildStep3(context),
          ],
        ),
      ),
    );
  }

  Widget _buildStep1(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Step 1: Business Details', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Create a free listing in the VoltNaira marketplace.', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontSize: 14)),
          const SizedBox(height: 32),

          _buildTextField('Business Name', onChanged: (val) => _businessName = val),
          const SizedBox(height: 16),
          _buildTextField('Your Full Name'),
          const SizedBox(height: 16),
          _buildTextField('Phone Number', keyboardType: TextInputType.phone),
          const SizedBox(height: 16),
          _buildTextField('WhatsApp Number', keyboardType: TextInputType.phone),
          const SizedBox(height: 16),
          _buildTextField('Business Address'),
          const SizedBox(height: 16),

          DropdownButtonFormField<String>(
            value: _region,
            dropdownColor: Theme.of(context).cardColor,
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            decoration: InputDecoration(
              labelText: 'Region',
              labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5)),
              filled: true,
              fillColor: Theme.of(context).cardColor,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            ),
            items: _cities.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
            onChanged: (val) {
              if (val != null) setState(() => _region = val);
            },
          ),
          const SizedBox(height: 16),

          _buildTextField('Years of Experience', keyboardType: TextInputType.number),
          const SizedBox(height: 24),
          Text('Specializations', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _availableSpecializations.map((spec) {
              final isSelected = _specializations.contains(spec);
              return FilterChip(
                label: Text(spec),
                selected: isSelected,
                onSelected: (val) {
                  setState(() {
                    if (val) {
                      _specializations.add(spec);
                    } else {
                      _specializations.remove(spec);
                    }
                  });
                },
                backgroundColor: Theme.of(context).cardColor,
                selectedColor: primary.withOpacity(0.2),
                labelStyle: TextStyle(color: isSelected ? primary : Theme.of(context).colorScheme.onSurface),
                side: BorderSide(color: isSelected ? primary : Theme.of(context).colorScheme.outlineVariant),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
 
          TextFormField(
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            maxLines: 4,
            maxLength: 300,
            decoration: InputDecoration(
              labelText: 'Bio / Business Description',
              labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5)),
              filled: true,
              fillColor: Theme.of(context).cardColor,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              counterStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54)),
            ),
          ),
          const SizedBox(height: 32),

          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Theme.of(context).colorScheme.onPrimary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: _businessName.isNotEmpty ? _nextStep : null,
              child: const Text('Continue to Verification', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: TextButton(
              onPressed: () {
                _pageController.animateToPage(2, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                setState(() => _currentStep = 2);
              },
              child: Text('Skip — List for Free', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontSize: 16)),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildStep2(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Step 2: Get Verified', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Stand out and win more jobs with a Verified Badge.', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontSize: 14)),
          const SizedBox(height: 32),

          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: (Theme.of(context).brightness == Brightness.light ? Colors.blue.shade700 : Colors.blueAccent).withOpacity(0.3)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(Icons.verified, color: Theme.of(context).brightness == Brightness.light ? Colors.blue.shade700 : Colors.blueAccent, size: 28),
                    const SizedBox(width: 12),
                    Text('Verified Partner Benefits', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 18, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 24),
                _buildBenefitRow('Blue verified badge on your profile'),
                _buildBenefitRow('Priority placement in search results'),
                _buildBenefitRow('"VoltNaira Vetted" trust signal'),
                _buildBenefitRow('Access to escrow-protected bookings'),
                _buildBenefitRow('Customer review collection enabled'),
              ],
            ),
          ),
          const SizedBox(height: 32),

          Text('Plan Comparison', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
 
          // Comparison Table
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Table(
              border: TableBorder.symmetric(inside: BorderSide(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1))),
              columnWidths: const {
                0: FlexColumnWidth(2),
                1: FlexColumnWidth(1),
                2: FlexColumnWidth(1),
              },
              children: [
                TableRow(
                  children: [
                    Padding(padding: const EdgeInsets.all(16.0), child: Text('Feature', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontWeight: FontWeight.bold))),
                    Padding(padding: const EdgeInsets.all(16.0), child: Text('Free', textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontWeight: FontWeight.bold))),
                    Padding(padding: const EdgeInsets.all(16.0), child: Text('Verified', textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).brightness == Brightness.light ? Colors.blue.shade700 : Colors.blueAccent, fontWeight: FontWeight.bold))),
                  ],
                ),
                _buildTableRow('Listed in app', true, true),
                _buildTableRow('Verified badge', false, true),
                _buildTableRow('Priority ranking', false, true),
                _buildTableRow('Escrow bookings', false, true),
                _buildTableRow('Review system', false, true),
              ],
            ),
          ),
          const SizedBox(height: 32),
 
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).brightness == Brightness.light ? Colors.blue.shade700 : Colors.blueAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: _simulatePayment,
              child: const Text('Pay ₦5,000 to Get Verified', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: TextButton(
              onPressed: _nextStep,
              child: Text('Continue for Free', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontSize: 16)),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
 
  Widget _buildStep3(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
 
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle, color: Theme.of(context).brightness == Brightness.light ? Colors.green.shade700 : Colors.greenAccent, size: 80),
            const SizedBox(height: 24),
            Text(
              'Application Submitted! 🎉',
              textAlign: TextAlign.center,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text(
              'We\'ll review your listing within 24 hours and notify you.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7), fontSize: 16, height: 1.5),
            ),
            const SizedBox(height: 8),
            Text(
              'Your verified badge will be active after payment confirmation.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Theme.of(context).brightness == Brightness.light ? Colors.blue.shade700 : Colors.blueAccent, fontSize: 14, height: 1.5),
            ),
            const SizedBox(height: 48),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('Back to Profile', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
 
  Widget _buildBenefitRow(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          Icon(Icons.check, color: Theme.of(context).brightness == Brightness.light ? Colors.green.shade700 : Colors.greenAccent, size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7), fontSize: 14))),
        ],
      ),
    );
  }
 
  TableRow _buildTableRow(String feature, bool free, bool verified) {
    final successColor = Theme.of(context).brightness == Brightness.light ? Colors.green.shade700 : Colors.greenAccent;
    final verifiedColor = Theme.of(context).brightness == Brightness.light ? Colors.blue.shade700 : Colors.blueAccent;
    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(feature, style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
        ),
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Icon(free ? Icons.check : Icons.close, color: free ? successColor : Theme.of(context).colorScheme.onSurface.withOpacity(0.24), size: 18),
        ),
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Icon(verified ? Icons.check : Icons.close, color: verified ? verifiedColor : Theme.of(context).colorScheme.onSurface.withOpacity(0.24), size: 18),
        ),
      ],
    );
  }
 
  Widget _buildTextField(String label, {TextInputType? keyboardType, Function(String)? onChanged}) {
    return TextField(
      keyboardType: keyboardType,
      style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5)),
        filled: true,
        fillColor: Theme.of(context).cardColor,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      ),
    );
  }
}
