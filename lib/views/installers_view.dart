import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/installer.dart';
import '../core/utils/tour_keys.dart';
import '../core/widgets/feature_tooltip.dart';
import '../core/services/walkthrough_service.dart';

class InstallersView extends StatefulWidget {
  const InstallersView({Key? key}) : super(key: key);

  @override
  State<InstallersView> createState() => _InstallersViewState();
}

class _InstallersViewState extends State<InstallersView> {
  final List<Installer> _mockInstallers = [
    Installer(
      id: "1",
      name: "Tunde Olatunji",
      region: "Lagos",
      specialization: ["Hybrid Inverter", "Lithium Battery Setup"],
      rating: 4.8,
      reviewCount: 124,
      isAvailable: true,
      phone: "+2348000000001",
      certifications: ["COREN Certified", "Victron Platinum"],
      isVerified: true,
      verifiedSince: DateTime(2023, 5, 10),
      bio: "Expert solar engineer with deep knowledge of Victron systems and custom lithium banks. We guarantee 99% uptime for our residential clients.",
      yearsOfExperience: 8,
      completedJobs: 340,
      responseTimeMinutes: 15,
      serviceAreas: ["Ikeja", "Lekki", "Surulere", "Victoria Island"],
      portfolioImages: ["https://picsum.photos/seed/solar1/200", "https://picsum.photos/seed/solar2/200", "https://picsum.photos/seed/solar3/200"],
      whatsappNumber: "+2348000000001",
      instagramHandle: "@tunde_solartech",
      businessAddress: "14 Allen Avenue, Ikeja, Lagos",
      reviews: [
        InstallerReview(reviewerName: "Ade B.", rating: 5.0, comment: "Fantastic job installing my 5kVA setup.", date: DateTime(2025, 2, 10), jobType: "Hybrid Inverter"),
        InstallerReview(reviewerName: "Ngozi O.", rating: 4.5, comment: "Very professional but arrived a bit late.", date: DateTime(2025, 1, 22), jobType: "Lithium Upgrade"),
      ],
    ),
    Installer(
      id: "2",
      name: "Emeka Chinedu",
      region: "Abuja",
      specialization: ["Off-Grid Systems", "Panel Cleaning"],
      rating: 4.9,
      reviewCount: 89,
      isAvailable: true,
      phone: "+2348000000002",
      certifications: ["Solar Energy Int."],
      isVerified: true,
      verifiedSince: DateTime(2024, 1, 15),
      bio: "Specializing in massive off-grid installations for estates and commercial centers across the FCT.",
      yearsOfExperience: 6,
      completedJobs: 150,
      responseTimeMinutes: 30,
      serviceAreas: ["Maitama", "Wuse", "Gwarinpa"],
      portfolioImages: ["https://picsum.photos/seed/solar4/200", "https://picsum.photos/seed/solar5/200"],
      whatsappNumber: "+2348000000002",
      businessAddress: "Suite 4, Wuse Zone 5 Plaza, Abuja",
      reviews: [
        InstallerReview(reviewerName: "Dr. Aliyu", rating: 5.0, comment: "Cleaned my panels perfectly. Output increased by 30%.", date: DateTime(2025, 3, 5), jobType: "Panel Cleaning"),
        InstallerReview(reviewerName: "Sarah M.", rating: 4.8, comment: "Great off-grid setup for my clinic.", date: DateTime(2024, 11, 10), jobType: "Off-Grid Systems"),
      ],
    ),
    Installer(
      id: "3",
      name: "Amina Yusuf",
      region: "Kano",
      specialization: ["Hybrid Inverter", "Off-Grid Systems"],
      rating: 4.7,
      reviewCount: 205,
      isAvailable: false,
      phone: "+2348000000003",
      certifications: ["NSE Member"],
      isVerified: false,
      bio: "Northern Nigeria's premium solar service provider. We handle heavy dust environments with ease.",
      yearsOfExperience: 5,
      completedJobs: 210,
      responseTimeMinutes: 45,
      serviceAreas: ["Nassarawa", "Tarauni", "Fagge"],
      whatsappNumber: "+2348000000003",
      businessAddress: "Zoo Road, Kano",
      reviews: [
        InstallerReview(reviewerName: "Mustapha", rating: 4.5, comment: "Solid installation. Works great.", date: DateTime(2025, 1, 15), jobType: "Hybrid Inverter"),
      ],
    ),
    Installer(
      id: "4",
      name: "Damilola Adeyemi",
      region: "Lagos",
      specialization: ["Panel Cleaning"],
      rating: 4.5,
      reviewCount: 42,
      isAvailable: true,
      phone: "+2348000000004",
      certifications: ["VoltNaira Vetted"],
      isVerified: true,
      verifiedSince: DateTime(2025, 2, 1),
      bio: "Dedicated panel maintenance crew. We use specialized soft-bristle water-fed poles to ensure 0 scratches.",
      yearsOfExperience: 3,
      completedJobs: 400,
      responseTimeMinutes: 10,
      serviceAreas: ["Lekki", "Ajah", "Ikoyi"],
      portfolioImages: ["https://picsum.photos/seed/clean1/200", "https://picsum.photos/seed/clean2/200"],
      whatsappNumber: "+2348000000004",
      businessAddress: "Phase 1, Lekki",
      reviews: [
        InstallerReview(reviewerName: "Chief O.", rating: 5.0, comment: "Fast and spotless.", date: DateTime(2025, 3, 10), jobType: "Panel Cleaning"),
        InstallerReview(reviewerName: "Tolu", rating: 4.0, comment: "Good service.", date: DateTime(2025, 2, 28), jobType: "Panel Cleaning"),
      ],
    ),
    Installer(
      id: "5",
      name: "Chukwudi Okafor",
      region: "Port Harcourt",
      specialization: ["Lithium Battery Setup", "Emergency Repair"],
      rating: 4.6,
      reviewCount: 110,
      isAvailable: true,
      phone: "+2348000000005",
      certifications: ["Felicity Authorized"],
      isVerified: false,
      bio: "We fix what others broke. Emergency repair specialists in PH.",
      yearsOfExperience: 7,
      completedJobs: 180,
      responseTimeMinutes: 20,
      serviceAreas: ["GRA", "Obio-Akpor", "Eleme"],
      whatsappNumber: "+2348000000005",
      businessAddress: "Aba Road, PHC",
      reviews: [
        InstallerReview(reviewerName: "Boma", rating: 5.0, comment: "Saved me when my inverter blew a fuse at 10 PM.", date: DateTime(2025, 1, 5), jobType: "Emergency Repair"),
      ],
    ),
    Installer(
      id: "6",
      name: "Samuel Ojo",
      region: "Ibadan",
      specialization: ["Off-Grid Systems", "Hybrid Inverter"],
      rating: 4.4,
      reviewCount: 76,
      isAvailable: false,
      phone: "+2348000000006",
      certifications: ["COREN Certified"],
      isVerified: false,
      bio: "Reliable solar setups for the Oyo state region.",
      yearsOfExperience: 4,
      completedJobs: 95,
      responseTimeMinutes: 60,
      serviceAreas: ["Bodija", "Oluyole", "Challenge"],
      whatsappNumber: "+2348000000006",
      businessAddress: "Ring Road, Ibadan",
      reviews: [
        InstallerReview(reviewerName: "Femi", rating: 4.5, comment: "Neat wiring.", date: DateTime(2024, 12, 10), jobType: "Hybrid Inverter"),
      ],
    ),
    Installer(
      id: "7",
      name: "Bolanle Peters",
      region: "Lagos",
      specialization: ["Panel Cleaning", "Battery Check"],
      rating: 4.9,
      reviewCount: 310,
      isAvailable: true,
      phone: "+2348000000007",
      certifications: ["Victron Platinum", "NSE Member"],
      isVerified: true,
      verifiedSince: DateTime(2022, 8, 20),
      bio: "The absolute best maintenance crew in Lagos. We ensure your system lives past 10 years.",
      yearsOfExperience: 10,
      completedJobs: 890,
      responseTimeMinutes: 5,
      serviceAreas: ["Mainland", "Island"],
      portfolioImages: ["https://picsum.photos/seed/solar6/200"],
      whatsappNumber: "+2348000000007",
      instagramHandle: "@bolasolar",
      businessAddress: "Yaba, Lagos",
      reviews: [
        InstallerReview(reviewerName: "Mr. Kunle", rating: 5.0, comment: "They found a dead cell in my battery bank before it ruined the others. Lifesavers.", date: DateTime(2025, 3, 1), jobType: "Battery Check"),
        InstallerReview(reviewerName: "Ayo", rating: 5.0, comment: "Always punctual for quarterly cleaning.", date: DateTime(2025, 2, 15), jobType: "Panel Cleaning"),
      ],
    ),
    Installer(
      id: "8",
      name: "Ibrahim Musa",
      region: "Abuja",
      specialization: ["Hybrid Inverter", "Lithium Battery Setup"],
      rating: 4.8,
      reviewCount: 190,
      isAvailable: true,
      phone: "+2348000000008",
      certifications: ["VoltNaira Vetted"],
      isVerified: false,
      bio: "Quality inverter installations with premium parts.",
      yearsOfExperience: 5,
      completedJobs: 200,
      responseTimeMinutes: 40,
      serviceAreas: ["Asokoro", "Central Area"],
      whatsappNumber: "+2348000000008",
      businessAddress: "Garki, Abuja",
      reviews: [
        InstallerReview(reviewerName: "Hassan", rating: 4.5, comment: "Very good setup.", date: DateTime(2024, 10, 11), jobType: "Hybrid Inverter"),
      ],
    ),
  ];

  final List<String> _filters = ["All", "Lithium Battery Setup", "Hybrid Inverter", "Off-Grid Systems", "Panel Cleaning"];
  String _selectedFilter = "All";
  String _searchQuery = "";
  String _userRegion = "Lagos";
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadRegion();
    _checkHint();
  }

  Future<void> _scrollToKey(GlobalKey key) async {
    final context = key.currentContext;
    if (context == null) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return;
    final position = box.localToGlobal(Offset.zero);
    final screenHeight = MediaQuery.of(context).size.height;
    
    if (position.dy > screenHeight * 0.7 || position.dy < 0) {
      await Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
        alignment: 0.3,
      );
      await Future.delayed(const Duration(milliseconds: 450));
    }
  }

  Future<void> _checkHint() async {
    final isComplete = await WalkthroughService.isTourComplete('hint_verified');
    if (!isComplete) {
      Future.delayed(const Duration(milliseconds: 600), () async {
        if (mounted) {
          await _scrollToKey(TourKeys.verifiedBadgeKey);
          if (!mounted) return;
          FeatureTooltip.show(
            context: context,
            targetKey: TourKeys.verifiedBadgeKey,
            title: "Verified installers",
            body: "VoltNaira-verified engineers have been background-checked and certified. Look for the blue ✓ badge.",
            onNext: () => WalkthroughService.completeTour('hint_verified'),
            onSkip: () => WalkthroughService.completeTour('hint_verified'),
            isLastStep: true,
          );
        }
      });
    }
  }

  Future<void> _loadRegion() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userRegion = prefs.getString('user_region') ?? "Lagos";
    });
  }

  Future<void> _saveRegion(String region) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_region', region);
    setState(() {
      _userRegion = region;
    });
  }

  void _showRegionPicker() {
    final cities = ['Lagos', 'Abuja', 'Port Harcourt', 'Ibadan', 'Kano', 'Enugu', 'Benin City', 'Kaduna', 'Jos', 'Aba'];
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text('Select Your City', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              Expanded(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: cities.length,
                  itemBuilder: (ctx, i) {
                    final city = cities[i];
                    return ListTile(
                      title: Text(city, style: TextStyle(color: city == _userRegion ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.onSurface)),
                      trailing: city == _userRegion ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary) : null,
                      onTap: () {
                        _saveRegion(city);
                        Navigator.pop(ctx);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  List<Installer> get _filteredInstallers {
    return _mockInstallers.where((inst) {
      final matchesSearch = inst.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          inst.region.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesFilter = _selectedFilter == "All" || inst.specialization.contains(_selectedFilter);
      return matchesSearch && matchesFilter;
    }).toList();
  }

  void _callInstaller(String phone) async {
    final uri = Uri.parse("tel:$phone");
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not launch dialer.')));
      }
    }
  }

  void _showBookingSheet(Installer installer) {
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
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Header
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Find an Installer',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface),
                ),
                GestureDetector(
                  onTap: _showRegionPicker,
                  child: Chip(
                    avatar: const Icon(Icons.location_on, size: 16, color: Colors.black),
                    label: Text(_userRegion, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    padding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
          ),

          // 2. Search & Filters
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: TextField(
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
              onChanged: (val) => setState(() => _searchQuery = val),
              decoration: InputDecoration(
                hintText: 'Search by name or region...',
                hintStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54)),
                prefixIcon: Icon(Icons.search, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54)),
                filled: true,
                fillColor: Theme.of(context).cardColor,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: _filters.map((f) {
                final isSelected = _selectedFilter == f;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: FilterChip(
                    label: Text(f),
                    selected: isSelected,
                    onSelected: (val) => setState(() => _selectedFilter = f),
                    backgroundColor: Theme.of(context).cardColor,
                    selectedColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                    labelStyle: TextStyle(color: isSelected ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.onSurface),
                    side: BorderSide(color: isSelected ? Theme.of(context).colorScheme.primary : Colors.transparent),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),

          // 3. ListView of Installer Cards
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _filteredInstallers.length,
              itemBuilder: (context, index) {
                final inst = _filteredInstallers[index];
                return _buildInstallerCard(inst, isFirst: index == 0);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstallerCard(Installer inst, {bool isFirst = false}) {
    final primary = Theme.of(context).colorScheme.primary;
    final isLight = Theme.of(context).brightness == Brightness.light;
    final availableColor = inst.isAvailable 
        ? (isLight ? Colors.green.shade700 : Colors.greenAccent) 
        : Colors.grey;

    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(context, '/installer-profile', arguments: inst);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        constraints: const BoxConstraints(minHeight: 100),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              inst.name,
                              style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 18, fontWeight: FontWeight.bold),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (inst.isVerified) ...[
                            const SizedBox(width: 8),
                            Container(
                              key: isFirst ? TourKeys.verifiedBadgeKey : null,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: const [
                                  Icon(Icons.verified, color: Colors.blue, size: 16),
                                  SizedBox(width: 2),
                                  Text('Verified', style: TextStyle(color: Colors.blue, fontSize: 12, fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${inst.yearsOfExperience} yrs exp · ${inst.completedJobs} jobs · ~${inst.responseTimeMinutes}min response',
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: availableColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    inst.isAvailable ? 'Available' : 'Busy',
                    style: TextStyle(
                      color: availableColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.star, color: Colors.amber, size: 16),
                const SizedBox(width: 4),
                Text('${inst.rating.toStringAsFixed(1)} ', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.bold)),
                Flexible(child: Text('(${inst.reviewCount} reviews)', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontSize: 12), overflow: TextOverflow.ellipsis)),
                const Spacer(),
                Icon(Icons.location_on, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), size: 14),
                const SizedBox(width: 4),
                Text(inst.region, style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontSize: 12)),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: inst.certifications.map((c) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1)),
                  ),
                  child: Text(c, style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7), fontSize: 10)),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _callInstaller(inst.phone),
                    icon: Icon(Icons.phone, size: 18, color: Theme.of(context).colorScheme.onSurface),
                    label: Text('Call Now', style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.24)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: inst.isAvailable ? () => _showBookingSheet(inst) : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      disabledBackgroundColor: Theme.of(context).colorScheme.onSurface.withOpacity(0.1),
                    ),
                    child: const Text('Book Service', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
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
