class SavingsGoal {
  final double targetAmount;
  final DateTime? targetDate;
  final DateTime createdAt;
  final String title;

  SavingsGoal({
    required this.targetAmount,
    this.targetDate,
    required this.createdAt,
    required this.title,
  });

  Map<String, dynamic> toJson() {
    return {
      'targetAmount': targetAmount,
      'targetDate': targetDate?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'title': title,
    };
  }

  factory SavingsGoal.fromJson(Map<String, dynamic> json) {
    return SavingsGoal(
      targetAmount: (json['targetAmount'] as num).toDouble(),
      targetDate: json['targetDate'] != null ? DateTime.parse(json['targetDate'] as String) : null,
      createdAt: DateTime.parse(json['createdAt'] as String),
      title: json['title'] as String,
    );
  }
}
