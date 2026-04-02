import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfile {
  final String id;
  final String name;
  final String email;
  final String currencyCode;
  final String currencySymbol;
  final double startingBalance;
  final double? dailySpendingLimit;
  final int currentStreak;
  final DateTime? lastNoSpendDay;
  final int avatarIndex;
  final DateTime? createdAt;
  final bool onboardingCompleted;

  UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.currencyCode,
    required this.currencySymbol,
    this.startingBalance = 0.0,
    this.dailySpendingLimit,
    this.currentStreak = 0,
    this.lastNoSpendDay,
    this.avatarIndex = 0,
    this.createdAt,
    this.onboardingCompleted = false,
  });

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'email': email,
      'currencyCode': currencyCode,
      'currencySymbol': currencySymbol,
      'startingBalance': startingBalance,
      'dailySpendingLimit': dailySpendingLimit,
      'currentStreak': currentStreak,
      'lastNoSpendDay': lastNoSpendDay != null ? Timestamp.fromDate(lastNoSpendDay!) : null,
      'avatarIndex': avatarIndex,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
      'onboardingCompleted': onboardingCompleted,
    };
  }

  factory UserProfile.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserProfile(
      id: doc.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      currencyCode: data['currencyCode'] ?? 'INR',
      currencySymbol: data['currencySymbol'] ?? '₹',
      startingBalance: (data['startingBalance'] ?? 0.0).toDouble(),
      dailySpendingLimit: (data['dailySpendingLimit'] as num?)?.toDouble(),
      currentStreak: data['currentStreak'] ?? 0,
      lastNoSpendDay: (data['lastNoSpendDay'] as Timestamp?)?.toDate(),
      avatarIndex: data['avatarIndex'] ?? 0,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      onboardingCompleted: data['onboardingCompleted'] ?? false,
    );
  }

  UserProfile copyWith({
    String? name,
    String? email,
    String? currencyCode,
    String? currencySymbol,
    double? startingBalance,
    double? dailySpendingLimit,
    int? currentStreak,
    DateTime? lastNoSpendDay,
    int? avatarIndex,
    bool? onboardingCompleted,
  }) {
    return UserProfile(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      currencyCode: currencyCode ?? this.currencyCode,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      startingBalance: startingBalance ?? this.startingBalance,
      dailySpendingLimit: dailySpendingLimit ?? this.dailySpendingLimit,
      currentStreak: currentStreak ?? this.currentStreak,
      lastNoSpendDay: lastNoSpendDay ?? this.lastNoSpendDay,
      avatarIndex: avatarIndex ?? this.avatarIndex,
      createdAt: createdAt,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    );
  }
}
