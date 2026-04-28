import 'package:equatable/equatable.dart';

enum GoalCategory {
  wedding,
  education,
  travel,
  business,
  emergency,
  gadget,
  realEstate,
  other,
}

enum GoalStatus { active, completed, cancelled }
enum AutoSaveFrequency { daily, weekly, monthly }

class SavingsGoalModel extends Equatable {
  final String id;
  final String userId;
  final String accountId;
  final String name;
  final String? description;
  final GoalCategory category;
  final double targetAmount;
  final double currentAmount;
  final bool autoSaveEnabled;
  final double autoSaveAmount;
  final AutoSaveFrequency? autoSaveFrequency;
  final DateTime? nextAutoSaveDate;
  final DateTime startDate;
  final DateTime? targetDate;
  final GoalStatus status;
  final DateTime? completedAt;
  final String? imageUrl;
  final DateTime createdAt;

  const SavingsGoalModel({
    required this.id,
    required this.userId,
    required this.accountId,
    required this.name,
    this.description,
    required this.category,
    required this.targetAmount,
    this.currentAmount = 0,
    this.autoSaveEnabled = false,
    this.autoSaveAmount = 0,
    this.autoSaveFrequency,
    this.nextAutoSaveDate,
    required this.startDate,
    this.targetDate,
    this.status = GoalStatus.active,
    this.completedAt,
    this.imageUrl,
    required this.createdAt,
  });

  double get progressPercentage =>
      targetAmount > 0 ? (currentAmount / targetAmount * 100).clamp(0, 100) : 0;

  double get remainingAmount =>
      (targetAmount - currentAmount).clamp(0, double.infinity);

  bool get isCompleted => status == GoalStatus.completed || currentAmount >= targetAmount;

  String get categoryEmoji {
    switch (category) {
      case GoalCategory.wedding: return '💍';
      case GoalCategory.education: return '📚';
      case GoalCategory.travel: return '✈️';
      case GoalCategory.business: return '💼';
      case GoalCategory.emergency: return '🏥';
      case GoalCategory.gadget: return '📱';
      case GoalCategory.realEstate: return '🏠';
      case GoalCategory.other: return '🎯';
    }
  }

  String get categoryLabel {
    switch (category) {
      case GoalCategory.wedding: return 'Mariage';
      case GoalCategory.education: return 'Études';
      case GoalCategory.travel: return 'Voyage';
      case GoalCategory.business: return 'Business';
      case GoalCategory.emergency: return 'Urgence';
      case GoalCategory.gadget: return 'Gadget';
      case GoalCategory.realEstate: return 'Immobilier';
      case GoalCategory.other: return 'Autre';
    }
  }

  SavingsGoalModel copyWith({
    double? currentAmount,
    bool? autoSaveEnabled,
    double? autoSaveAmount,
    AutoSaveFrequency? autoSaveFrequency,
    GoalStatus? status,
    DateTime? completedAt,
  }) => SavingsGoalModel(
        id: id,
        userId: userId,
        accountId: accountId,
        name: name,
        description: description,
        category: category,
        targetAmount: targetAmount,
        currentAmount: currentAmount ?? this.currentAmount,
        autoSaveEnabled: autoSaveEnabled ?? this.autoSaveEnabled,
        autoSaveAmount: autoSaveAmount ?? this.autoSaveAmount,
        autoSaveFrequency: autoSaveFrequency ?? this.autoSaveFrequency,
        nextAutoSaveDate: nextAutoSaveDate,
        startDate: startDate,
        targetDate: targetDate,
        status: status ?? this.status,
        completedAt: completedAt ?? this.completedAt,
        imageUrl: imageUrl,
        createdAt: createdAt,
      );

  factory SavingsGoalModel.fromJson(Map<String, dynamic> json) => SavingsGoalModel(
        id: json['id'] as String,
        userId: json['userId'] as String,
        accountId: json['accountId'] as String? ?? '',
        name: json['name'] as String,
        description: json['description'] as String?,
        category: GoalCategory.values.firstWhere(
            (e) => e.name == (json['category']?.toLowerCase() ?? 'other'),
            orElse: () => GoalCategory.other),
        targetAmount: (json['targetAmount'] as num).toDouble(),
        currentAmount: (json['currentAmount'] as num? ?? 0).toDouble(),
        autoSaveEnabled: json['isAutoSave'] as bool? ?? false,
        autoSaveAmount: (json['autoSaveAmount'] as num? ?? 0).toDouble(),
        autoSaveFrequency: json['autoSaveFrequency'] != null
            ? AutoSaveFrequency.values.firstWhere(
                (e) => e.name == json['autoSaveFrequency'],
                orElse: () => AutoSaveFrequency.monthly)
            : null,
        startDate: DateTime.parse(json['createdAt'] as String),
        targetDate: json['targetDate'] != null ? DateTime.parse(json['targetDate'] as String) : null,
        status: GoalStatus.values.firstWhere(
            (e) => e.name == (json['status']?.toLowerCase() ?? 'active'),
            orElse: () => GoalStatus.active),
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'name': name,
        'description': description,
        'category': category.name,
        'targetAmount': targetAmount,
        'currentAmount': currentAmount,
        'isAutoSave': autoSaveEnabled,
        'autoSaveAmount': autoSaveAmount,
        'autoSaveFrequency': autoSaveFrequency?.name,
        'targetDate': targetDate?.toIso8601String(),
        'status': status.name,
      };

  @override
  List<Object?> get props => [id, name, targetAmount, currentAmount, status];
}
