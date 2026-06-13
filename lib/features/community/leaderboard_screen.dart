import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/leaderboard_entry.dart';
import '../../providers/user_provider.dart';
import '../../providers/system_provider.dart';
import '../../providers/savings_provider.dart';

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  List<LeaderboardEntry> _getRawMockEntries() {
    return [
      LeaderboardEntry(rank: 0, displayName: "Chidi O.", region: "Lagos", monthlySavings: 92000, systemType: "Luminous"),
      LeaderboardEntry(rank: 0, displayName: "Amadi K.", region: "Port Harcourt", monthlySavings: 85500, systemType: "Victron"),
      LeaderboardEntry(rank: 0, displayName: "Fatima B.", region: "Abuja", monthlySavings: 78000, systemType: "Growatt"),
      LeaderboardEntry(rank: 0, displayName: "Oluwaseun A.", region: "Ibadan", monthlySavings: 71200, systemType: "Felicity"),
      LeaderboardEntry(rank: 0, displayName: "Nneka E.", region: "Enugu", monthlySavings: 64800, systemType: "Must"),
      LeaderboardEntry(rank: 0, displayName: "Tunde S.", region: "Lagos", monthlySavings: 59000, systemType: "Luminous"),
      LeaderboardEntry(rank: 0, displayName: "Chioma U.", region: "Lagos", monthlySavings: 52400, systemType: "Victron"),
      LeaderboardEntry(rank: 0, displayName: "Musa D.", region: "Kano", monthlySavings: 46500, systemType: "Growatt"),
      LeaderboardEntry(rank: 0, displayName: "Funmi O.", region: "Ibadan", monthlySavings: 41000, systemType: "Felicity"),
      LeaderboardEntry(rank: 0, displayName: "Yusuf M.", region: "Abuja", monthlySavings: 35600, systemType: "Must"),
      LeaderboardEntry(rank: 0, displayName: "Efe O.", region: "Benin City", monthlySavings: 29000, systemType: "Luminous"),
      LeaderboardEntry(rank: 0, displayName: "Emeka N.", region: "Enugu", monthlySavings: 24500, systemType: "Growatt"),
      LeaderboardEntry(rank: 0, displayName: "Bolanle A.", region: "Lagos", monthlySavings: 18200, systemType: "Victron"),
      LeaderboardEntry(rank: 0, displayName: "Ibrahim K.", region: "Kano", monthlySavings: 12500, systemType: "Felicity"),
      LeaderboardEntry(rank: 0, displayName: "Uche C.", region: "Port Harcourt", monthlySavings: 8900, systemType: "Must"),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final userProv = Provider.of<UserProvider>(context);
    final sysProv = Provider.of<SystemProvider>(context);
    final savingsProv = Provider.of<SavingsProvider>(context);

    // Current User Data
    final profile = userProv.userProfile;
    final sysProfile = sysProv.profile;
    
    final currentUserDisplayName = profile?.fullName.isNotEmpty == true ? profile!.fullName : "You";
    final currentUserRegion = profile?.city.isNotEmpty == true ? profile!.city : "Lagos";
    final currentUserInverter = sysProfile?.inverterBrand.isNotEmpty == true ? sysProfile!.inverterBrand : "Luminous";
    
    // Estimate monthly savings based on actual lifetimeSavings (lifetime / 30, with a floor to make it realistic)
    final double userMonthlySavings = (savingsProv.lifetimeSavings > 0) 
        ? (savingsProv.lifetimeSavings / 30.0) 
        : 15400.0; // fallback default if new user with 0 savings

    final double userAllTimeSavings = savingsProv.lifetimeSavings > 0 
        ? savingsProv.lifetimeSavings 
        : 15400.0 * 2.5; // fallback default

    final currentUserEntryMonth = LeaderboardEntry(
      rank: 0,
      displayName: currentUserDisplayName,
      region: currentUserRegion,
      monthlySavings: userMonthlySavings,
      systemType: currentUserInverter,
      isCurrentUser: true,
    );

    final currentUserEntryAllTime = LeaderboardEntry(
      rank: 0,
      displayName: currentUserDisplayName,
      region: currentUserRegion,
      monthlySavings: userAllTimeSavings, // monthly savings fields repurposed for total savings here
      systemType: currentUserInverter,
      isCurrentUser: true,
    );

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          title: const Text('Community Leaderboard', style: TextStyle(fontWeight: FontWeight.bold)),
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: IconThemeData(color: Theme.of(context).colorScheme.onSurface),
          bottom: TabBar(
            indicatorColor: Theme.of(context).colorScheme.primary,
            labelColor: Theme.of(context).colorScheme.primary,
            unselectedLabelColor: Theme.of(context).colorScheme.onSurface.withOpacity(0.54),
            labelStyle: const TextStyle(fontWeight: FontWeight.bold),
            tabs: const [
              Tab(text: "This Month"),
              Tab(text: "All Time"),
              Tab(text: "Your Region"),
            ],
          ),
        ),
        body: Column(
          children: [
            // 1. Header Info Banner
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.08)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.workspace_premium_outlined, color: Colors.amberAccent, size: 40),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '🏆 Top Savers in Nigeria',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Rankings based on monthly ₦ savings vs grid & fuel generators.',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            // 2. Leaderboards Views
            Expanded(
              child: TabBarView(
                children: [
                  _buildLeaderboardTab(context, currentUserEntryMonth, isAllTime: false, filterRegion: null),
                  _buildLeaderboardTab(context, currentUserEntryAllTime, isAllTime: true, filterRegion: null),
                  _buildLeaderboardTab(context, currentUserEntryMonth, isAllTime: false, filterRegion: currentUserRegion),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLeaderboardTab(
    BuildContext context,
    LeaderboardEntry currentUserEntry, {
    required bool isAllTime,
    String? filterRegion,
  }) {
    // 1. Assemble list
    final List<LeaderboardEntry> list = [];
    final mockEntries = _getRawMockEntries();
    
    for (var item in mockEntries) {
      if (isAllTime) {
        // Project all time savings for mock users
        list.add(LeaderboardEntry(
          rank: 0,
          displayName: item.displayName,
          region: item.region,
          monthlySavings: item.monthlySavings * 12.0, // all time savings stored in monthlySavings field
          systemType: item.systemType,
        ));
      } else {
        list.add(item);
      }
    }
    
    // Add current user
    list.add(currentUserEntry);
    
    // 2. Filter if region is set
    List<LeaderboardEntry> sortedList = list;
    if (filterRegion != null) {
      sortedList = list
          .where((e) => e.region.toLowerCase() == filterRegion.toLowerCase() || e.isCurrentUser)
          .toList();
    }
    
    // 3. Sort
    sortedList.sort((a, b) => b.monthlySavings.compareTo(a.monthlySavings));
    
    // 4. Assign ranks
    final List<LeaderboardEntry> rankedList = [];
    for (int i = 0; i < sortedList.length; i++) {
      rankedList.add(sortedList[i].copyWith(rank: i + 1));
    }

    // Find current user rank
    final currentUserIndex = rankedList.indexWhere((e) => e.isCurrentUser);
    final userRank = currentUserIndex != -1 ? rankedList[currentUserIndex].rank : 0;
    final isUserInTop15 = currentUserIndex != -1 && currentUserIndex < 15;

    // visible items (cap at 15 for normal display, and display top 3 on podium)
    final top3 = rankedList.take(3).toList();
    final remaining = rankedList.skip(3).take(12).toList(); // ranks 4 to 15

    final currencyFormat = NumberFormat('#,##0');

    return Stack(
      children: [
        Column(
          children: [
            // Top 3 Podium
            if (top3.isNotEmpty) _buildPodium(context, top3, isAllTime),
            
            // List View
            Expanded(
              child: ListView.separated(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 8,
                  bottom: !isUserInTop15 && userRank > 0 ? 88.0 : 24.0, // extra padding if sticky footer is shown
                ),
                itemCount: remaining.length,
                separatorBuilder: (context, index) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final item = remaining[index];
                  return _buildUserRow(context, item, isAllTime, currencyFormat);
                },
              ),
            ),
          ],
        ),

        // Sticky Footer if current user is rank > 15
        if (!isUserInTop15 && userRank > 0)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                border: Border(
                  top: BorderSide(color: Theme.of(context).colorScheme.primary.withOpacity(0.3), width: 1),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    radius: 20,
                    child: Text(
                      '#$userRank',
                      style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${currentUserEntry.displayName} (You)',
                          style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${currentUserEntry.region} · ${currentUserEntry.systemType} System',
                          style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.54), fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '₦${currencyFormat.format(currentUserEntry.monthlySavings)}',
                        style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      Text(
                        isAllTime ? 'Total Saved' : 'Est. Monthly',
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4), fontSize: 10),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPodium(BuildContext context, List<LeaderboardEntry> top3, bool isAllTime) {
    // Top 3 entries. Order in podium: [2nd, 1st, 3rd]
    LeaderboardEntry? first = top3.isNotEmpty ? top3[0] : null;
    LeaderboardEntry? second = top3.length > 1 ? top3[1] : null;
    LeaderboardEntry? third = top3.length > 2 ? top3[2] : null;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // 2nd Place
          if (second != null)
            Expanded(child: _buildPodiumCard(context, second, 2, isAllTime))
          else
            const Expanded(child: SizedBox()),

          const SizedBox(width: 12),

          // 1st Place (taller)
          if (first != null)
            Expanded(child: _buildPodiumCard(context, first, 1, isAllTime))
          else
            const Expanded(child: SizedBox()),

          const SizedBox(width: 12),

          // 3rd Place
          if (third != null)
            Expanded(child: _buildPodiumCard(context, third, 3, isAllTime))
          else
            const Expanded(child: SizedBox()),
        ],
      ),
    );
  }

  Widget _buildPodiumCard(BuildContext context, LeaderboardEntry entry, int rank, bool isAllTime) {
    final isCurrentUser = entry.isCurrentUser;
    final primary = Theme.of(context).colorScheme.primary;
    final onSurface = Theme.of(context).colorScheme.onSurface;
    final numFormat = NumberFormat('#,##0');

    Color medalColor;
    double height;
    IconData rankIcon;
    switch (rank) {
      case 1:
        medalColor = const Color(0xFFFFD700); // Gold
        height = 160.0;
        rankIcon = Icons.emoji_events;
        break;
      case 2:
        medalColor = const Color(0xFFC0C0C0); // Silver
        height = 135.0;
        rankIcon = Icons.military_tech;
        break;
      case 3:
      default:
        medalColor = const Color(0xFFCD7F32); // Bronze
        height = 115.0;
        rankIcon = Icons.workspace_premium;
        break;
    }

    // Avatar initials
    final initials = entry.displayName.split(' ').map((e) => e.isNotEmpty ? e[0] : '').take(2).join('').toUpperCase();

    return Container(
      height: height,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isCurrentUser ? primary : medalColor.withOpacity(0.4),
          width: isCurrentUser ? 2.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: medalColor.withOpacity(0.08),
            blurRadius: 8,
            spreadRadius: 2,
          )
        ],
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              CircleAvatar(
                radius: rank == 1 ? 26 : 22,
                backgroundColor: isCurrentUser ? primary : medalColor.withOpacity(0.12),
                child: Text(
                  initials.isNotEmpty ? initials : "U",
                  style: TextStyle(
                    color: isCurrentUser ? Colors.black : onSurface,
                    fontWeight: FontWeight.bold,
                    fontSize: rank == 1 ? 16 : 14,
                  ),
                ),
              ),
              Positioned(
                bottom: -2,
                right: -2,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: medalColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(rankIcon, size: rank == 1 ? 14 : 12, color: Colors.black),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            entry.displayName + (isCurrentUser ? " (You)" : ""),
            style: TextStyle(
              color: onSurface,
              fontWeight: FontWeight.bold,
              fontSize: rank == 1 ? 13 : 11,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            entry.region,
            style: TextStyle(
              color: onSurface.withOpacity(0.54),
              fontSize: 10,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '₦${numFormat.format(entry.monthlySavings)}',
              style: TextStyle(
                color: isCurrentUser ? primary : medalColor,
                fontWeight: FontWeight.bold,
                fontSize: rank == 1 ? 14 : 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserRow(BuildContext context, LeaderboardEntry entry, bool isAllTime, NumberFormat currencyFormat) {
    final isCurrentUser = entry.isCurrentUser;
    final primary = Theme.of(context).colorScheme.primary;
    final onSurface = Theme.of(context).colorScheme.onSurface;

    final initials = entry.displayName.split(' ').map((e) => e.isNotEmpty ? e[0] : '').take(2).join('').toUpperCase();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isCurrentUser ? primary : onSurface.withOpacity(0.08),
          width: isCurrentUser ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          // Rank
          SizedBox(
            width: 32,
            child: Text(
              '#${entry.rank}',
              style: TextStyle(
                color: isCurrentUser ? primary : onSurface.withOpacity(0.54),
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          
          // Avatar
          CircleAvatar(
            backgroundColor: isCurrentUser ? primary : onSurface.withOpacity(0.06),
            radius: 20,
            child: Text(
              initials.isNotEmpty ? initials : "U",
              style: TextStyle(
                color: isCurrentUser ? Colors.black : onSurface,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 16),
          
          // Name and Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.displayName + (isCurrentUser ? " (You)" : ""),
                  style: TextStyle(
                    color: onSurface,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: onSurface.withOpacity(0.04),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        entry.region,
                        style: TextStyle(color: onSurface.withOpacity(0.54), fontSize: 10),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${entry.systemType} System',
                      style: TextStyle(color: onSurface.withOpacity(0.4), fontSize: 10),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Savings
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '₦${currencyFormat.format(entry.monthlySavings)}',
                style: TextStyle(
                  color: isCurrentUser ? primary : onSurface,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              Text(
                isAllTime ? 'Total Saved' : 'Est. Monthly',
                style: TextStyle(
                  color: onSurface.withOpacity(0.4),
                  fontSize: 9,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
