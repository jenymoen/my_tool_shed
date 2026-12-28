import 'package:cloud_firestore/cloud_firestore.dart';

const Object _unset = Object();

DateTime? _parseNullableDate(dynamic value) {
  if (value == null) return null;
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is String && value.isNotEmpty) return DateTime.tryParse(value);
  return null;
}

class Tool {
  final String id;
  final String name;
  final String? imagePath;
  final String? brand;
  final bool isBorrowed;
  final DateTime? borrowDate;
  final DateTime? returnDate;
  final String? borrowedBy;
  final String? borrowedById;
  final List<BorrowHistory> borrowHistory;
  final String? borrowerPhone;
  final String? borrowerEmail;
  final String? notes;
  final String? category;
  final bool isAvailableForCommunity;
  final List<String> allowedBorrowers;
  final double communityRating;
  final int totalCommunityRatings;
  final String ownerId;
  final String ownerName;
  final bool requiresApproval;
  final String? location;
  final String? condition;
  final DateTime lastMaintenanceDate;
  final String? maintenanceNotes;

  Tool({
    required this.id,
    required this.name,
    this.imagePath,
    this.brand,
    this.isBorrowed = false,
    this.borrowDate,
    this.returnDate,
    this.borrowedBy,
    this.borrowedById,
    List<BorrowHistory>? borrowHistory,
    this.borrowerPhone,
    this.borrowerEmail,
    this.notes,
    this.category,
    this.isAvailableForCommunity = false,
    List<String>? allowedBorrowers,
    this.communityRating = 0.0,
    this.totalCommunityRatings = 0,
    required this.ownerId,
    required this.ownerName,
    this.requiresApproval = true,
    this.location,
    this.condition,
    DateTime? lastMaintenanceDate,
    this.maintenanceNotes,
  })  : borrowHistory = borrowHistory ?? [],
        allowedBorrowers = allowedBorrowers ?? [],
        lastMaintenanceDate = lastMaintenanceDate ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'imagePath': imagePath,
      'brand': brand,
      'isBorrowed': isBorrowed,
      'borrowDate': borrowDate != null ? Timestamp.fromDate(borrowDate!) : null,
      'returnDate': returnDate != null ? Timestamp.fromDate(returnDate!) : null,
      'borrowedBy': borrowedBy,
      'borrowedById': borrowedById,
      'borrowHistory': borrowHistory.map((x) => x.toMap()).toList(),
      'borrowerPhone': borrowerPhone,
      'borrowerEmail': borrowerEmail,
      'notes': notes,
      'category': category,
      'isAvailableForCommunity': isAvailableForCommunity,
      'allowedBorrowers': allowedBorrowers,
      'communityRating': communityRating,
      'totalCommunityRatings': totalCommunityRatings,
      'ownerId': ownerId,
      'ownerName': ownerName,
      'requiresApproval': requiresApproval,
      'location': location,
      'condition': condition,
      'lastMaintenanceDate': Timestamp.fromDate(lastMaintenanceDate),
      'maintenanceNotes': maintenanceNotes,
    };
  }

  factory Tool.fromMap(Map<String, dynamic> map, {String? documentId}) {
    final resolvedId = documentId ??
        (map['documentId'] as String?) ??
        (map['id'] as String?) ??
        '';

    return Tool(
      id: resolvedId,
      name: (map['name'] as String?)?.trim().isNotEmpty == true
          ? map['name'] as String
          : 'Unnamed Tool',
      imagePath: map['imagePath'] as String?,
      brand: map['brand'] as String?,
      isBorrowed: map['isBorrowed'] as bool? ?? false,
      borrowDate: _parseNullableDate(map['borrowDate']),
      returnDate: _parseNullableDate(map['returnDate']),
      borrowedBy: map['borrowedBy'] as String?,
      borrowedById: map['borrowedById'] as String?,
      borrowHistory: (map['borrowHistory'] as List<dynamic>?)
              ?.whereType<Map<String, dynamic>>()
              .map(BorrowHistory.fromMap)
              .toList() ??
          [],
      borrowerPhone: map['borrowerPhone'] as String?,
      borrowerEmail: map['borrowerEmail'] as String?,
      notes: map['notes'] as String?,
      category: map['category'] as String?,
      isAvailableForCommunity: map['isAvailableForCommunity'] as bool? ?? false,
      allowedBorrowers: List<String>.from(map['allowedBorrowers'] ?? []),
      communityRating: (map['communityRating'] as num?)?.toDouble() ?? 0.0,
      totalCommunityRatings:
          (map['totalCommunityRatings'] as num?)?.toInt() ?? 0,
      ownerId: map['ownerId'] as String? ?? 'unknown',
      ownerName: map['ownerName'] as String? ?? 'Unknown Owner',
      requiresApproval: map['requiresApproval'] as bool? ?? true,
      location: map['location'] as String?,
      condition: map['condition'] as String?,
      lastMaintenanceDate:
          _parseNullableDate(map['lastMaintenanceDate']) ?? DateTime.now(),
      maintenanceNotes: map['maintenanceNotes'] as String?,
    );
  }

  Tool copyWith({
    String? id,
    String? name,
    Object? imagePath = _unset,
    Object? brand = _unset,
    bool? isBorrowed,
    Object? borrowDate = _unset,
    Object? returnDate = _unset,
    Object? borrowedBy = _unset,
    Object? borrowedById = _unset,
    List<BorrowHistory>? borrowHistory,
    Object? borrowerPhone = _unset,
    Object? borrowerEmail = _unset,
    Object? notes = _unset,
    Object? category = _unset,
    bool? isAvailableForCommunity,
    List<String>? allowedBorrowers,
    double? communityRating,
    int? totalCommunityRatings,
    String? ownerId,
    String? ownerName,
    bool? requiresApproval,
    Object? location = _unset,
    Object? condition = _unset,
    DateTime? lastMaintenanceDate,
    Object? maintenanceNotes = _unset,
  }) {
    return Tool(
      id: id ?? this.id,
      name: name ?? this.name,
      imagePath:
          identical(imagePath, _unset) ? this.imagePath : imagePath as String?,
      brand: identical(brand, _unset) ? this.brand : brand as String?,
      isBorrowed: isBorrowed ?? this.isBorrowed,
      borrowDate: identical(borrowDate, _unset)
          ? this.borrowDate
          : borrowDate as DateTime?,
      returnDate: identical(returnDate, _unset)
          ? this.returnDate
          : returnDate as DateTime?,
      borrowedBy: identical(borrowedBy, _unset)
          ? this.borrowedBy
          : borrowedBy as String?,
      borrowedById: identical(borrowedById, _unset)
          ? this.borrowedById
          : borrowedById as String?,
      borrowHistory: borrowHistory ?? this.borrowHistory,
      borrowerPhone: identical(borrowerPhone, _unset)
          ? this.borrowerPhone
          : borrowerPhone as String?,
      borrowerEmail: identical(borrowerEmail, _unset)
          ? this.borrowerEmail
          : borrowerEmail as String?,
      notes: identical(notes, _unset) ? this.notes : notes as String?,
      category:
          identical(category, _unset) ? this.category : category as String?,
      isAvailableForCommunity:
          isAvailableForCommunity ?? this.isAvailableForCommunity,
      allowedBorrowers: allowedBorrowers ?? this.allowedBorrowers,
      communityRating: communityRating ?? this.communityRating,
      totalCommunityRatings:
          totalCommunityRatings ?? this.totalCommunityRatings,
      ownerId: ownerId ?? this.ownerId,
      ownerName: ownerName ?? this.ownerName,
      requiresApproval: requiresApproval ?? this.requiresApproval,
      location:
          identical(location, _unset) ? this.location : location as String?,
      condition:
          identical(condition, _unset) ? this.condition : condition as String?,
      lastMaintenanceDate: lastMaintenanceDate ?? this.lastMaintenanceDate,
      maintenanceNotes: identical(maintenanceNotes, _unset)
          ? this.maintenanceNotes
          : maintenanceNotes as String?,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'name': name,
        'imagePath': imagePath,
        'brand': brand,
        'isBorrowed': isBorrowed,
        'borrowDate':
            borrowDate == null ? null : Timestamp.fromDate(borrowDate!),
        'returnDate':
            returnDate == null ? null : Timestamp.fromDate(returnDate!),
        'borrowedBy': borrowedBy,
        'borrowedById': borrowedById,
        'borrowerPhone': borrowerPhone,
        'borrowerEmail': borrowerEmail,
        'notes': notes,
        'category': category,
        'isAvailableForCommunity': isAvailableForCommunity,
        'allowedBorrowers': allowedBorrowers,
        'communityRating': communityRating,
        'totalCommunityRatings': totalCommunityRatings,
        'ownerId': ownerId,
        'ownerName': ownerName,
        'requiresApproval': requiresApproval,
        'location': location,
        'condition': condition,
        'lastMaintenanceDate': Timestamp.fromDate(lastMaintenanceDate),
        'maintenanceNotes': maintenanceNotes,
      };

  factory Tool.fromFirestore(DocumentSnapshot<Map<String, dynamic>> snapshot,
      SnapshotOptions? options) {
    final data = snapshot.data();
    if (data == null) {
      throw Exception('Document data is null');
    }
    return Tool.fromMap(data, documentId: snapshot.id);
  }
}

class BorrowHistory {
  final String id;
  final String borrowerId;
  final String borrowerName;
  final String? borrowerPhone;
  final String? borrowerEmail;
  final DateTime borrowDate;
  final DateTime dueDate;
  final DateTime? returnDate;
  final String? notes;

  BorrowHistory({
    required this.id,
    required this.borrowerId,
    required this.borrowerName,
    this.borrowerPhone,
    this.borrowerEmail,
    required this.borrowDate,
    required this.dueDate,
    this.returnDate,
    this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'borrowerId': borrowerId,
      'borrowerName': borrowerName,
      'borrowerPhone': borrowerPhone,
      'borrowerEmail': borrowerEmail,
      'borrowDate': borrowDate.toIso8601String(),
      'dueDate': dueDate.toIso8601String(),
      'returnDate': returnDate?.toIso8601String(),
      'notes': notes,
    };
  }

  factory BorrowHistory.fromMap(Map<String, dynamic> map) {
    return BorrowHistory(
      id: map['id'] as String? ?? '',
      borrowerId: map['borrowerId'] as String? ?? 'unknown',
      borrowerName: map['borrowerName'] as String? ?? 'Unknown',
      borrowerPhone: map['borrowerPhone'] as String?,
      borrowerEmail: map['borrowerEmail'] as String?,
      borrowDate: _parseNullableDate(map['borrowDate']) ?? DateTime.now(),
      dueDate: _parseNullableDate(map['dueDate']) ?? DateTime.now(),
      returnDate: _parseNullableDate(map['returnDate']),
      notes: map['notes'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'borrowerId': borrowerId,
        'borrowerName': borrowerName,
        'borrowerPhone': borrowerPhone,
        'borrowerEmail': borrowerEmail,
        'borrowDate': Timestamp.fromDate(borrowDate),
        'dueDate': Timestamp.fromDate(dueDate),
        'returnDate':
            returnDate == null ? null : Timestamp.fromDate(returnDate!),
        'notes': notes,
      };

  factory BorrowHistory.fromFirestore(
      DocumentSnapshot<Map<String, dynamic>> snapshot,
      SnapshotOptions? options) {
    final data = snapshot.data() ?? <String, dynamic>{};
    return BorrowHistory(
      id: snapshot.id,
      borrowerId: data['borrowerId'] as String? ?? 'unknown',
      borrowerName: data['borrowerName'] as String? ?? 'Unknown',
      borrowerPhone: data['borrowerPhone'] as String?,
      borrowerEmail: data['borrowerEmail'] as String?,
      borrowDate: _parseNullableDate(data['borrowDate']) ?? DateTime.now(),
      dueDate: _parseNullableDate(data['dueDate']) ?? DateTime.now(),
      returnDate: _parseNullableDate(data['returnDate']),
      notes: data['notes'] as String?,
    );
  }

  BorrowHistory copyWith({
    String? id,
    String? borrowerId,
    String? borrowerName,
    Object? borrowerPhone = _unset,
    Object? borrowerEmail = _unset,
    DateTime? borrowDate,
    DateTime? dueDate,
    Object? returnDate = _unset,
    Object? notes = _unset,
  }) {
    return BorrowHistory(
      id: id ?? this.id,
      borrowerId: borrowerId ?? this.borrowerId,
      borrowerName: borrowerName ?? this.borrowerName,
      borrowerPhone: identical(borrowerPhone, _unset)
          ? this.borrowerPhone
          : borrowerPhone as String?,
      borrowerEmail: identical(borrowerEmail, _unset)
          ? this.borrowerEmail
          : borrowerEmail as String?,
      borrowDate: borrowDate ?? this.borrowDate,
      dueDate: dueDate ?? this.dueDate,
      returnDate: identical(returnDate, _unset)
          ? this.returnDate
          : returnDate as DateTime?,
      notes: identical(notes, _unset) ? this.notes : notes as String?,
    );
  }
}
