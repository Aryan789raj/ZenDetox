import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String email;
  final String? displayName;
  final String? photoUrl;
  final String subscriptionStatus; // 'free' | 'premium' | 'trial'
  final DateTime? subscriptionExpiry;
  final List<String> goals;
  final DateTime createdAt;
  final int totalScore;
  final int currentStreak;
  final int longestStreak;

  const UserModel({
    required this.id,
    required this.email,
    this.displayName,
    this.photoUrl,
    this.subscriptionStatus = 'free',
    this.subscriptionExpiry,
    this.goals = const [],
    required this.createdAt,
    this.totalScore = 0,
    this.currentStreak = 0,
    this.longestStreak = 0,
  });

  bool get isPremium =>
      subscriptionStatus == 'premium' ||
      (subscriptionStatus == 'trial' &&
          subscriptionExpiry != null &&
          subscriptionExpiry!.isAfter(DateTime.now()));

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      id: doc.id,
      email: data['email'] ?? '',
      displayName: data['display_name'],
      photoUrl: data['photo_url'],
      subscriptionStatus: data['subscription_status'] ?? 'free',
      subscriptionExpiry: data['subscription_expiry'] != null
          ? (data['subscription_expiry'] as Timestamp).toDate()
          : null,
      goals: List<String>.from(data['goals'] ?? []),
      createdAt: data['created_at'] != null
          ? (data['created_at'] as Timestamp).toDate()
          : DateTime.now(),
      totalScore: data['total_score'] ?? 0,
      currentStreak: data['current_streak'] ?? 0,
      longestStreak: data['longest_streak'] ?? 0,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'email': email,
        'display_name': displayName,
        'photo_url': photoUrl,
        'subscription_status': subscriptionStatus,
        'subscription_expiry':
            subscriptionExpiry != null ? Timestamp.fromDate(subscriptionExpiry!) : null,
        'goals': goals,
        'created_at': Timestamp.fromDate(createdAt),
        'total_score': totalScore,
        'current_streak': currentStreak,
        'longest_streak': longestStreak,
      };

  UserModel copyWith({
    String? displayName,
    String? photoUrl,
    String? subscriptionStatus,
    DateTime? subscriptionExpiry,
    List<String>? goals,
    int? totalScore,
    int? currentStreak,
    int? longestStreak,
  }) {
    return UserModel(
      id: id,
      email: email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      subscriptionStatus: subscriptionStatus ?? this.subscriptionStatus,
      subscriptionExpiry: subscriptionExpiry ?? this.subscriptionExpiry,
      goals: goals ?? this.goals,
      createdAt: createdAt,
      totalScore: totalScore ?? this.totalScore,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
    );
  }
}
