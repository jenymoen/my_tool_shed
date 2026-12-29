import 'package:cloud_firestore/cloud_firestore.dart';

class BorrowRequest {
  final String id;
  final String toolId;
  final String toolName;
  final String borrowerId;
  final String borrowerName;
  final String ownerId;
  final DateTime requestDate;
  final DateTime dueDate;
  final String? notes;
  final String status; // 'pending', 'approved', 'declined'
  final DateTime createdAt;

  BorrowRequest({
    required this.id,
    required this.toolId,
    required this.toolName,
    required this.borrowerId,
    required this.borrowerName,
    required this.ownerId,
    required this.requestDate,
    required this.dueDate,
    this.notes,
    this.status = 'pending',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isDeclined => status == 'declined';

  static DateTime _parseDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value) ?? DateTime.now();
    }
    return DateTime.now();
  }

  Map<String, dynamic> toMap() {
    return {
      'toolId': toolId,
      'toolName': toolName,
      'borrowerId': borrowerId,
      'borrowerName': borrowerName,
      'ownerId': ownerId,
      'requestDate': Timestamp.fromDate(requestDate),
      'dueDate': Timestamp.fromDate(dueDate),
      'notes': notes,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory BorrowRequest.fromMap(Map<String, dynamic> map,
      {String? documentId}) {
    return BorrowRequest(
      id: documentId ?? (map['id'] as String?) ?? '',
      toolId: map['toolId'] as String? ?? '',
      toolName: map['toolName'] as String? ?? 'Tool',
      borrowerId: map['borrowerId'] as String? ?? '',
      borrowerName: map['borrowerName'] as String? ?? 'Unknown',
      ownerId: map['ownerId'] as String? ?? '',
      requestDate: _parseDate(map['requestDate']),
      dueDate: _parseDate(map['dueDate']),
      notes: map['notes'] as String?,
      status: map['status'] as String? ?? 'pending',
      createdAt: _parseDate(map['createdAt']),
    );
  }
}
