import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';
import '../../models/installer.dart';

class InstallerProfileScreen extends StatelessWidget {
  const InstallerProfileScreen({Key? key}) : super(key: key);

  void _launchWhatsApp(String phone, BuildContext context) async {
    final cleanPhone = phone.replaceAll('+', '').replaceAll(' ', '');
    final uri = Uri.parse("https://wa.me/$cleanPhone");
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not launch WhatsApp.')));
      }
    }
  }

  void _callInstaller(String phone, BuildContext context) async {
    final uri = Uri.parse("tel:$phone");
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not launch dialer.')));
      }
    }
  }

  void _showBookingSheet(BuildContext context, Installer installer) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) {
        return _BookingSheet(installer: installer);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final inst = ModalRoute.of(context)!.settings.arguments as Installer;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 100), // Space for bottom bar
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // SECTION 1 — Hero header
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      height: 200,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF2C3E50), Color(0xFF000000)],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: -40,
                      left: 16,
                      child: Stack(
                        children: [
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: Theme.of(context).cardColor,
                              shape: BoxShape.circle,
                              border: Border.all(color: Theme.of(context).scaffoldBackgroundColor, width: 4),
                            ),
                            child: Center(
                              child: Text(
                                inst.name.isNotEmpty ? inst.name[0].toUpperCase() : 'U',
                                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: primaryColor),
                              ),
                            ),
                          ),
                          if (inst.isVerified)
                            const Positioned(
                              bottom: 0,
                              right: 0,
                              child: Icon(Icons.verified, color: Colors.blue, size: 24),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 50),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(inst.name, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.location_on, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), size: 14),
                          const SizedBox(width: 4),
                          Text('${inst.businessAddress.isNotEmpty ? inst.businessAddress : 'No Address'} • ${inst.region}', 
                              style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontSize: 12)),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // SECTION 2 — Quick stats row
                      Row(
                        children: [
                          Expanded(child: _buildStatBox('Rating', '${inst.rating.toStringAsFixed(1)}', Icons.star, Theme.of(context).brightness == Brightness.light ? Colors.orange.shade800 : Colors.amber)),
                          const SizedBox(width: 8),
                          Expanded(child: _buildStatBox('Jobs', '${inst.completedJobs}', Icons.handyman, primaryColor)),
                          const SizedBox(width: 8),
                          Expanded(child: _buildStatBox('Response', '${inst.responseTimeMinutes}m', Icons.timer, Theme.of(context).brightness == Brightness.light ? Colors.blue.shade700 : Colors.blueAccent)),
                          const SizedBox(width: 8),
                          Expanded(child: _buildStatBox('Exp.', '${inst.yearsOfExperience}y', Icons.work, Theme.of(context).brightness == Brightness.light ? Colors.green.shade700 : Colors.greenAccent)),
                        ],
                      ),
                      const SizedBox(height: 32),

                      // SECTION 3 — About
                      Text('About', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface)),
                      const SizedBox(height: 8),
                      Text(inst.bio.isNotEmpty ? inst.bio : 'No bio available.', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7), fontSize: 14, height: 1.5)),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: inst.specialization.map((s) => Chip(
                          label: Text(s, style: TextStyle(color: primaryColor, fontSize: 12)),
                          backgroundColor: primaryColor.withOpacity(0.1),
                          side: BorderSide.none,
                        )).toList(),
                      ),
                      const SizedBox(height: 32),

                      // SECTION 4 — Service Areas
                      Text('Areas Covered', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface)),
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: inst.serviceAreas.isNotEmpty 
                            ? inst.serviceAreas.map((area) => Padding(
                                padding: const EdgeInsets.only(right: 8.0),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).cardColor,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Text(area, style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7))),
                                ),
                              )).toList()
                            : [Text('No specific areas listed.', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54)))],
                        ),
                      ),
                      const SizedBox(height: 32),

                      // SECTION 5 — Portfolio
                      if (inst.portfolioImages.isNotEmpty) ...[
                        Text('Portfolio', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface)),
                        const SizedBox(height: 12),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: inst.portfolioImages.map((img) => Padding(
                              padding: const EdgeInsets.only(right: 12.0),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.network(
                                  img,
                                  width: 120,
                                  height: 120,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => Container(
                                    width: 120,
                                    height: 120,
                                    color: Theme.of(context).cardColor,
                                    child: Icon(Icons.broken_image, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.24)),
                                  ),
                                ),
                              ),
                            )).toList(),
                          ),
                        ),
                        const SizedBox(height: 32),
                      ],

                      // SECTION 6 — Reviews
                      Text('Customer Reviews (${inst.reviews.length})', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface)),
                      const SizedBox(height: 16),
                      if (inst.reviews.isEmpty)
                        Text('No reviews yet.', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54)))
                      else ...[
                        Row(
                          children: [
                            Text(inst.rating.toStringAsFixed(1), style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface)),
                            const SizedBox(width: 16),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: List.generate(5, (index) => Icon(
                                    index < inst.rating.floor() ? Icons.star : Icons.star_border,
                                    color: Theme.of(context).brightness == Brightness.light ? Colors.orange.shade800 : Colors.amber,
                                    size: 20,
                                  )),
                                ),
                                const SizedBox(height: 4),
                                Text('Based on ${inst.reviewCount} ratings', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontSize: 12)),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: inst.reviews.length,
                          itemBuilder: (context, index) {
                            final review = inst.reviews[index];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 16),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Theme.of(context).cardColor,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          CircleAvatar(
                                            radius: 16,
                                            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                                            child: Text(review.reviewerName[0].toUpperCase(), style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontSize: 12)),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(review.reviewerName, style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.bold)),
                                        ],
                                      ),
                                      Text(DateFormat('MMM yyyy').format(review.date), style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38), fontSize: 12)),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Row(
                                        children: List.generate(5, (starIdx) => Icon(
                                          starIdx < review.rating.floor() ? Icons.star : Icons.star_border,
                                          color: Theme.of(context).brightness == Brightness.light ? Colors.orange.shade800 : Colors.amber,
                                          size: 14,
                                        )),
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                                        child: Text(review.jobType, style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontSize: 10)),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(review.comment, style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7), fontSize: 14, height: 1.4)),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          // SECTION 7 — Contact actions (sticky bottom bar)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                border: Border(top: BorderSide(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1))),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(Theme.of(context).brightness == Brightness.dark ? 0.5 : 0.05), blurRadius: 10, offset: const Offset(0, -5)),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _launchWhatsApp(inst.whatsappNumber, context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: BorderSide(color: Theme.of(context).brightness == Brightness.light ? Colors.green.shade700 : Colors.green),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.chat, color: Theme.of(context).brightness == Brightness.light ? Colors.green.shade700 : Colors.green, size: 18),
                          const SizedBox(width: 8),
                          Text('WhatsApp', style: TextStyle(color: Theme.of(context).brightness == Brightness.light ? Colors.green.shade700 : Colors.green, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.24)),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      icon: Icon(Icons.phone, color: Theme.of(context).colorScheme.onSurface),
                      onPressed: () => _callInstaller(inst.phone, context),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: inst.isAvailable ? () => _showBookingSheet(context, inst) : null,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        disabledBackgroundColor: Theme.of(context).colorScheme.onSurface.withOpacity(0.1),
                      ),
                      child: const Text('Book Service', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatBox(String label, String value, IconData icon, Color color) {
    return Builder(
      builder: (context) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1)),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(height: 8),
              Text(value, style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 2),
              Text(label, style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontSize: 10)),
            ],
          ),
        );
      }
    );
  }
}

class _BookingSheet extends StatefulWidget {
  final Installer installer;
  const _BookingSheet({Key? key, required this.installer}) : super(key: key);

  @override
  State<_BookingSheet> createState() => _BookingSheetState();
}

class _BookingSheetState extends State<_BookingSheet> {
  final Map<String, double> _servicePrices = {
    "Panel Cleaning": 5000,
    "Full Inspection": 15000,
    "Battery Check": 8000,
    "Emergency Repair": 25000,
  };

  late String _selectedService;

  @override
  void initState() {
    super.initState();
    _selectedService = _servicePrices.keys.first;
  }

  @override
  Widget build(BuildContext context) {
    final price = _servicePrices[_selectedService]!;
    final format = NumberFormat('#,##0');
    final primary = Theme.of(context).colorScheme.primary;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 24,
        right: 24,
        top: 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Book ${widget.installer.name}', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Select a service type to proceed to payment.', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontSize: 14)),
          const SizedBox(height: 24),
          
          DropdownButtonFormField<String>(
            value: _selectedService,
            dropdownColor: Theme.of(context).cardColor,
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            decoration: InputDecoration(
              labelText: 'Service Type',
              labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5)),
              filled: true,
              fillColor: Theme.of(context).scaffoldBackgroundColor,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            ),
            items: _servicePrices.keys.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
            onChanged: (val) {
              if (val != null) setState(() => _selectedService = val);
            },
          ),
          const SizedBox(height: 24),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: primary.withOpacity(0.5)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total Escrow Amount:', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7))),
                Text('₦${format.format(price)}', style: TextStyle(color: primary, fontSize: 24, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          const SizedBox(height: 32),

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
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Flutterwave payment trigger mock successful! Escrow locked.', style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
                    backgroundColor: Colors.greenAccent.shade700,
                  ),
                );
              },
              child: const Text('Proceed to Payment', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
