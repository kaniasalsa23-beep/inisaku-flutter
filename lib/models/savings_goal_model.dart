class SavingsGoalModel {
  final String id;
  final String title;
  final double targetAmount;
  final double savedAmount;
  final DateTime targetDate;
  final String iconKey;

  const SavingsGoalModel({
    required this.id,
    required this.title,
    required this.targetAmount,
    required this.savedAmount,
    required this.targetDate,
    this.iconKey = 'laptop',
  });

  double get currentAmount => savedAmount;

  double get progress =>
      targetAmount <= 0 ? 0 : (savedAmount / targetAmount).clamp(0.0, 1.0);

  int get percentage => (progress * 100).round();

  SavingsGoalModel copyWith({
    String? id,
    String? title,
    double? targetAmount,
    double? savedAmount,
    DateTime? targetDate,
    String? iconKey,
  }) {
    return SavingsGoalModel(
      id: id ?? this.id,
      title: title ?? this.title,
      targetAmount: targetAmount ?? this.targetAmount,
      savedAmount: savedAmount ?? this.savedAmount,
      targetDate: targetDate ?? this.targetDate,
      iconKey: iconKey ?? this.iconKey,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'targetAmount': targetAmount,
        'savedAmount': savedAmount,
        'targetDate': targetDate.toIso8601String(),
        'iconKey': iconKey,
      };

  factory SavingsGoalModel.fromJson(Map<String, dynamic> json) {
    return SavingsGoalModel(
      id: json['id'] as String,
      title: json['title'] as String,
      targetAmount: (json['targetAmount'] as num).toDouble(),
      savedAmount: (json['savedAmount'] as num).toDouble(),
      targetDate: DateTime.parse(json['targetDate'] as String),
      iconKey: json['iconKey'] as String? ?? 'laptop',
    );
  }
}

class SavingsHistoryPoint {
  final String yearMonth; // e.g., "2026-12"
  final double totalSaved;

  const SavingsHistoryPoint({
    required this.yearMonth,
    required this.totalSaved,
  });

  Map<String, dynamic> toJson() => {
        'yearMonth': yearMonth,
        'totalSaved': totalSaved,
      };

  factory SavingsHistoryPoint.fromJson(Map<String, dynamic> json) {
    return SavingsHistoryPoint(
      yearMonth: json['yearMonth'] as String,
      totalSaved: (json['totalSaved'] as num).toDouble(),
    );
  }
}
