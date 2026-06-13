class LeaderboardEntry {
  final int rank;
  final String displayName;
  final String region;
  final double monthlySavings;
  final String systemType;
  final bool isCurrentUser;

  LeaderboardEntry({
    required this.rank,
    required this.displayName,
    required this.region,
    required this.monthlySavings,
    required this.systemType,
    this.isCurrentUser = false,
  });

  LeaderboardEntry copyWith({
    int? rank,
    String? displayName,
    String? region,
    double? monthlySavings,
    String? systemType,
    bool? isCurrentUser,
  }) {
    return LeaderboardEntry(
      rank: rank ?? this.rank,
      displayName: displayName ?? this.displayName,
      region: region ?? this.region,
      monthlySavings: monthlySavings ?? this.monthlySavings,
      systemType: systemType ?? this.systemType,
      isCurrentUser: isCurrentUser ?? this.isCurrentUser,
    );
  }
}
