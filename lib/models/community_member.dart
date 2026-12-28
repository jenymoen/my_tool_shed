import 'package:cloud_firestore/cloud_firestore.dart';

const Object _unset = Object();

DateTime _parseDateOrNow(dynamic value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is String && value.isNotEmpty) {
    return DateTime.tryParse(value) ?? DateTime.now();
  }
  return DateTime.now();
}

class CommunityMember {
  final String id;
  final String name;
  final String? email;
  final String? phone;
  final String? photoUrl;
  final double rating;
  final int totalRatings;
  final List<String> trustedBy;
  final List<String> trustedUsers;
  final DateTime joinedDate;
  final bool isActive;
  final String? address;
  final String? bio;
  final int toolsShared;
  final int toolsBorrowed;

  CommunityMember({
    required this.id,
    required this.name,
    this.email,
    this.phone,
    this.photoUrl,
    this.rating = 0.0,
    this.totalRatings = 0,
    List<String>? trustedBy,
    List<String>? trustedUsers,
    DateTime? joinedDate,
    this.isActive = true,
    this.address,
    this.bio,
    this.toolsShared = 0,
    this.toolsBorrowed = 0,
  })  : trustedBy = trustedBy ?? [],
        trustedUsers = trustedUsers ?? [],
        joinedDate = joinedDate ?? DateTime.now();

  /// Safe avatar initial that never throws RangeError on empty strings.
  String get initial {
    final trimmed = name.trim();
    return trimmed.isNotEmpty ? trimmed[0].toUpperCase() : '?';
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'photoUrl': photoUrl,
      'rating': rating,
      'totalRatings': totalRatings,
      'trustedBy': trustedBy,
      'trustedUsers': trustedUsers,
      'joinedDate': Timestamp.fromDate(joinedDate),
      'isActive': isActive,
      'address': address,
      'bio': bio,
      'toolsShared': toolsShared,
      'toolsBorrowed': toolsBorrowed,
    };
  }

  factory CommunityMember.fromMap(Map<String, dynamic> map,
      {String? documentId}) {
    final resolvedId =
        documentId ?? (map['id'] as String?) ?? (map['documentId'] as String?) ?? '';
    final rawName = (map['name'] as String?)?.trim();

    return CommunityMember(
      id: resolvedId,
      name: (rawName != null && rawName.isNotEmpty) ? rawName : 'Unknown User',
      email: map['email'] as String?,
      phone: map['phone'] as String?,
      photoUrl: map['photoUrl'] as String?,
      rating: (map['rating'] as num?)?.toDouble() ?? 0.0,
      totalRatings: (map['totalRatings'] as num?)?.toInt() ?? 0,
      trustedBy: List<String>.from(map['trustedBy'] ?? []),
      trustedUsers: List<String>.from(map['trustedUsers'] ?? []),
      joinedDate: _parseDateOrNow(map['joinedDate']),
      isActive: map['isActive'] as bool? ?? true,
      address: map['address'] as String?,
      bio: map['bio'] as String?,
      toolsShared: (map['toolsShared'] as num?)?.toInt() ?? 0,
      toolsBorrowed: (map['toolsBorrowed'] as num?)?.toInt() ?? 0,
    );
  }

  CommunityMember copyWith({
    String? id,
    String? name,
    Object? email = _unset,
    Object? phone = _unset,
    Object? photoUrl = _unset,
    double? rating,
    int? totalRatings,
    List<String>? trustedBy,
    List<String>? trustedUsers,
    DateTime? joinedDate,
    bool? isActive,
    Object? address = _unset,
    Object? bio = _unset,
    int? toolsShared,
    int? toolsBorrowed,
  }) {
    return CommunityMember(
      id: id ?? this.id,
      name: name ?? this.name,
      email: identical(email, _unset) ? this.email : email as String?,
      phone: identical(phone, _unset) ? this.phone : phone as String?,
      photoUrl:
          identical(photoUrl, _unset) ? this.photoUrl : photoUrl as String?,
      rating: rating ?? this.rating,
      totalRatings: totalRatings ?? this.totalRatings,
      trustedBy: trustedBy ?? this.trustedBy,
      trustedUsers: trustedUsers ?? this.trustedUsers,
      joinedDate: joinedDate ?? this.joinedDate,
      isActive: isActive ?? this.isActive,
      address: identical(address, _unset) ? this.address : address as String?,
      bio: identical(bio, _unset) ? this.bio : bio as String?,
      toolsShared: toolsShared ?? this.toolsShared,
      toolsBorrowed: toolsBorrowed ?? this.toolsBorrowed,
    );
  }

  factory CommunityMember.fromFirestore(Map<String, dynamic> data,
      {String? documentId}) {
    return CommunityMember.fromMap(data, documentId: documentId);
  }

  Map<String, dynamic> toFirestore() => toMap();
}
