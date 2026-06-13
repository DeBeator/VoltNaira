class InstallerReview {
  final String reviewerName;
  final double rating;
  final String comment;
  final DateTime date;
  final String jobType;

  InstallerReview({
    required this.reviewerName,
    required this.rating,
    required this.comment,
    required this.date,
    required this.jobType,
  });
}

class Installer {
  final String id;
  final String name;
  final String region;
  final List<String> specialization;
  final double rating;
  final int reviewCount;
  final bool isAvailable;
  final String phone;
  final List<String> certifications;

  // New fields
  final bool isVerified;
  final DateTime? verifiedSince;
  final String bio;
  final int yearsOfExperience;
  final int completedJobs;
  final int responseTimeMinutes;
  final List<String> serviceAreas;
  final List<String> portfolioImages;
  final List<InstallerReview> reviews;
  final String whatsappNumber;
  final String? instagramHandle;
  final String businessAddress;

  Installer({
    required this.id,
    required this.name,
    required this.region,
    required this.specialization,
    required this.rating,
    required this.reviewCount,
    required this.isAvailable,
    required this.phone,
    required this.certifications,
    this.isVerified = false,
    this.verifiedSince,
    this.bio = '',
    this.yearsOfExperience = 0,
    this.completedJobs = 0,
    this.responseTimeMinutes = 60,
    this.serviceAreas = const [],
    this.portfolioImages = const [],
    this.reviews = const [],
    this.whatsappNumber = '',
    this.instagramHandle,
    this.businessAddress = '',
  });
}
