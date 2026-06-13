import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class FAQItem {
  final String category;
  final String question;
  final String answer;

  FAQItem({
    required this.category,
    required this.question,
    required this.answer,
  });
}

class HelpCenterScreen extends StatefulWidget {
  const HelpCenterScreen({super.key});

  @override
  State<HelpCenterScreen> createState() => _HelpCenterScreenState();
}

class _HelpCenterScreenState extends State<HelpCenterScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  final List<FAQItem> _faqList = [
    // Category: Understanding Your Numbers
    FAQItem(
      category: "Understanding Your Numbers",
      question: "How is 'Saved Today' calculated?",
      answer: "We compare your solar system generation directly against your utility grid tariff band or the cost of petrol PMS fuel generators. Every kilowatt-hour produced by solar represents money kept in your pocket.",
    ),
    FAQItem(
      category: "Understanding Your Numbers",
      question: "What does Time-To-Empty (TTE) mean?",
      answer: "Time-To-Empty is a real-time smart calculation estimating how many hours your battery storage will last based on your current load demand and current State of Charge (SoC).",
    ),
    FAQItem(
      category: "Understanding Your Numbers",
      question: "What is PV Efficiency?",
      answer: "PV efficiency is the percentage of expected solar energy your panels actually harvest compared to their total nominal capacity rating under standard solar peak hours.",
    ),
    FAQItem(
      category: "Understanding Your Numbers",
      question: "How are DISCO bands used?",
      answer: "DISCO electricity bands represent grid pricing categories in Nigeria (Bands A to E). Selecting your tariff band in Settings ensures that VoltNaira calculates your cost savings correctly.",
    ),

    // Category: Connecting Your Inverter
    FAQItem(
      category: "Connecting Your Inverter",
      question: "How do I connect my Solarman dongle?",
      answer: "Go to Connection settings, enter your Solarman Cloud credentials, provide your logger serial number (found on the WiFi dongle stick), and tap Test Connection to begin live sync.",
    ),
    FAQItem(
      category: "Connecting Your Inverter",
      question: "My inverter brand isn't supported, what do I do?",
      answer: "No worries! VoltNaira includes a Manual Entry mode. Tap the '+' button on the dashboard to log your inverter's current stats (solar watts, load, battery %) manually anytime.",
    ),
    FAQItem(
      category: "Connecting Your Inverter",
      question: "Why does it say 'Offline'?",
      answer: "An Offline status means that the app hasn't received new solar readings recently. Check your WiFi dongle's power supply, verify router internet, or re-test the connection.",
    ),

    // Category: Installers & Vendors
    FAQItem(
      category: "Installers & Vendors",
      question: "How are installers verified?",
      answer: "Installers pay a verification fee of ₦5,000 to cover profile moderation, technical certifications verification, and field background checks, ensuring the safety of solar owners.",
    ),
    FAQItem(
      category: "Installers & Vendors",
      question: "How do I become a listed installer?",
      answer: "Tapping 'Become a Vendor' in your profile settings launches our onboarding workflow. Complete the registration form and list your services on the marketplace.",
    ),
    FAQItem(
      category: "Installers & Vendors",
      question: "Is my payment to an installer protected?",
      answer: "VoltNaira integrates Flutterwave payments under an escrow agreement. Funds are securely held in transit and only released to the installer after you verify the solar setup.",
    ),

    // Category: Account & Billing
    FAQItem(
      category: "Account & Billing",
      question: "What's included in Premium?",
      answer: "Premium tier unlocks advanced inverter diagnostics, automated health notifications, battery health reports, and detailed exportable savings reports.",
    ),
    FAQItem(
      category: "Account & Billing",
      question: "How does the referral program work?",
      answer: "Invite friends using your unique code. Once they complete their hardware setup step, both you and your friend get 30 days of Premium dashboard access automatically!",
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _launchUrl(String urlString) async {
    final Uri uri = Uri.parse(urlString);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open link: $urlString')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final onSurface = Theme.of(context).colorScheme.onSurface;

    // Filter FAQs based on search query
    final filteredFaqs = _faqList.where((item) {
      final query = _searchQuery.toLowerCase();
      return item.question.toLowerCase().contains(query) ||
          item.answer.toLowerCase().contains(query) ||
          item.category.toLowerCase().contains(query);
    }).toList();

    // Group FAQs by category
    final Map<String, List<FAQItem>> groupedFaqs = {};
    for (var faq in filteredFaqs) {
      groupedFaqs.putIfAbsent(faq.category, () => []).add(faq);
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Help Center', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: onSurface),
      ),
      body: Column(
        children: [
          // 1. Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              controller: _searchController,
              onChanged: (val) {
                setState(() {
                  _searchQuery = val;
                });
              },
              style: TextStyle(color: onSurface),
              decoration: InputDecoration(
                hintText: 'Search FAQ, keywords, categories...',
                hintStyle: TextStyle(color: onSurface.withOpacity(0.4)),
                prefixIcon: Icon(Icons.search, color: onSurface.withOpacity(0.5)),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.clear, color: onSurface.withOpacity(0.5)),
                        onPressed: () {
                          setState(() {
                            _searchController.clear();
                            _searchQuery = "";
                          });
                        },
                      )
                    : null,
                filled: true,
                fillColor: Theme.of(context).cardColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: primary, width: 1.5),
                ),
              ),
            ),
          ),

          // 2. FAQs Content List
          Expanded(
            child: filteredFaqs.isEmpty
                ? _buildEmptyState(context)
                : ListView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    children: [
                      ...groupedFaqs.entries.map((entry) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(left: 8.0, top: 16.0, bottom: 8.0),
                              child: Text(
                                entry.key.toUpperCase(),
                                style: TextStyle(
                                  color: primary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(
                                color: Theme.of(context).cardColor,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: onSurface.withOpacity(0.08)),
                              ),
                              child: Column(
                                children: entry.value.map((faq) {
                                  final isLast = entry.value.last == faq;
                                  return Column(
                                    children: [
                                      Theme(
                                        data: Theme.of(context).copyWith(
                                          dividerColor: Colors.transparent,
                                        ),
                                        child: ExpansionTile(
                                          title: Text(
                                            faq.question,
                                            style: TextStyle(
                                              color: onSurface,
                                              fontWeight: FontWeight.w600,
                                              fontSize: 14,
                                            ),
                                          ),
                                          iconColor: primary,
                                          collapsedIconColor: onSurface.withOpacity(0.54),
                                          children: [
                                            Padding(
                                              padding: const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 16.0),
                                              child: Text(
                                                faq.answer,
                                                style: TextStyle(
                                                  color: onSurface.withOpacity(0.7),
                                                  fontSize: 13,
                                                  height: 1.5,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (!isLast)
                                        Divider(
                                          height: 1,
                                          thickness: 1,
                                          indent: 16,
                                          endIndent: 16,
                                          color: onSurface.withOpacity(0.06),
                                        ),
                                    ],
                                  );
                                }).toList(),
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                        );
                      }),

                      const SizedBox(height: 24),

                      // 3. "Still Need Help?" Footer Card
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              primary.withOpacity(0.12),
                              primary.withOpacity(0.04),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: primary.withOpacity(0.25)),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'Still need help? ⚡',
                              style: TextStyle(
                                color: onSurface,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Our support team is active 24/7 to resolve inverter dongle connectivity or tariff calculation issues.',
                              style: TextStyle(
                                color: onSurface.withOpacity(0.7),
                                fontSize: 13,
                                height: 1.4,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 20),
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF25D366), // WhatsApp Green
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                    elevation: 0,
                                  ).buildElevatedButton(
                                    onPressed: () => _launchUrl("https://wa.me/2348030000000"),
                                    child: const Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.chat_bubble_outline_rounded, size: 20),
                                        SizedBox(width: 8),
                                        Text('WhatsApp', style: TextStyle(fontWeight: FontWeight.bold)),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: ElevatedButton.styleFrom(
                                    backgroundColor: primary,
                                    foregroundColor: Colors.black,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                    elevation: 0,
                                  ).buildElevatedButton(
                                    onPressed: () => _launchUrl("mailto:support@voltnaira.com"),
                                    child: const Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.mail_outline_rounded, size: 20),
                                        SizedBox(width: 8),
                                        Text('Email Support', style: TextStyle(fontWeight: FontWeight.bold)),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 64,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.24),
            ),
            const SizedBox(height: 16),
            Text(
              'No FAQs found',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Try searching for keywords like 'TTE', 'Solarman', 'verified', or 'escrow'.",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54),
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Simple extension helper for clean ElevateButton design
extension _ButtonDesignExtension on ButtonStyle {
  Widget buildElevatedButton({required VoidCallback onPressed, required Widget child}) {
    return ElevatedButton(
      style: this,
      onPressed: onPressed,
      child: child,
    );
  }
}
