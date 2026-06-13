class UserProfile {
  final String fullName;
  final String email;
  final String phone;
  final String city;
  final bool isVendor;
  final DateTime joinedDate;

  UserProfile({
    this.fullName = '',
    this.email = '',
    this.phone = '',
    this.city = 'Lagos',
    this.isVendor = false,
    DateTime? joinedDate,
  }) : joinedDate = joinedDate ?? DateTime.now();

  String get avatarInitials {
    if (fullName.trim().isEmpty) return 'U';
    final parts = fullName.trim().split(' ');
    if (parts.length > 1) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts[0].substring(0, parts[0].length >= 2 ? 2 : 1).toUpperCase();
  }

  UserProfile copyWith({
    String? fullName,
    String? email,
    String? phone,
    String? city,
    bool? isVendor,
    DateTime? joinedDate,
  }) {
    return UserProfile(
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      city: city ?? this.city,
      isVendor: isVendor ?? this.isVendor,
      joinedDate: joinedDate ?? this.joinedDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'city': city,
      'isVendor': isVendor,
      'joinedDate': joinedDate.toIso8601String(),
    };
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      fullName: json['fullName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      city: json['city'] as String? ?? 'Lagos',
      isVendor: json['isVendor'] as bool? ?? false,
      joinedDate: json['joinedDate'] != null ? DateTime.tryParse(json['joinedDate']) : null,
    );
  }
}
