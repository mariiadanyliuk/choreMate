import 'package:cloud_firestore/cloud_firestore.dart';

/// Household (Firestore `households/{householdId}`): the shared space whose
/// members split the chores.
class Household {
  const Household({
    required this.id,
    required this.name,
    required this.ownerId,
    required this.inviteCode,
    this.createdAt,
  });

  final String id;
  final String name;
  final String ownerId;
  final String inviteCode;
  final DateTime? createdAt;

  factory Household.fromFirestore(String id, Map<String, dynamic> data) {
    return Household(
      id: id,
      name: (data['name'] as String?) ?? '',
      ownerId: (data['ownerId'] as String?) ?? '',
      inviteCode: (data['inviteCode'] as String?) ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() => <String, dynamic>{
    'name': name,
    'ownerId': ownerId,
    'inviteCode': inviteCode,
    'createdAt': createdAt == null
        ? FieldValue.serverTimestamp()
        : Timestamp.fromDate(createdAt!),
  };
}

/// Role of a person inside a household.
enum MemberRole { admin, member }

/// Household member (Firestore `households/{householdId}/members/{uid}`).
class HouseholdMember {
  const HouseholdMember({
    required this.id,
    required this.displayName,
    required this.email,
    required this.initials,
    this.role = MemberRole.member,
    this.photoUrl,
    this.joinedAt,
  });

  final String id;
  final String displayName;
  final String email;
  final String initials;
  final MemberRole role;
  final String? photoUrl;
  final DateTime? joinedAt;

  bool get isAdmin => role == MemberRole.admin;

  factory HouseholdMember.fromFirestore(String id, Map<String, dynamic> data) {
    return HouseholdMember(
      id: id,
      displayName: (data['displayName'] as String?) ?? '',
      email: (data['email'] as String?) ?? '',
      initials: (data['initials'] as String?) ?? '',
      role: data['role'] == 'admin' ? MemberRole.admin : MemberRole.member,
      photoUrl: data['photoUrl'] as String?,
      joinedAt: (data['joinedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() => <String, dynamic>{
    'displayName': displayName,
    'email': email,
    'initials': initials,
    'role': role.name,
    'photoUrl': photoUrl,
    'joinedAt': joinedAt == null
        ? FieldValue.serverTimestamp()
        : Timestamp.fromDate(joinedAt!),
  };
}

/// Initials for an avatar placeholder, e.g. «Марія Данилюк» → «МД».
String initialsFor(String name, {String fallback = '?'}) {
  final List<String> parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((String part) => part.isNotEmpty)
      .toList();
  if (parts.isEmpty) return fallback;
  final String first = parts.first.substring(0, 1);
  final String second = parts.length > 1 ? parts[1].substring(0, 1) : '';
  return (first + second).toUpperCase();
}
