import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_tool_shed/models/borrow_request.dart';
import 'package:my_tool_shed/models/community_member.dart';
import 'package:my_tool_shed/models/tool.dart';
import 'package:my_tool_shed/models/tool_rating.dart';

void main() {
  group('Tool & BorrowHistory models', () {
    test('Tool.copyWith can clear nullable borrow fields while preserving notes',
        () {
      final borrowStart = DateTime(2026, 12, 20);
      final borrowDue = DateTime(2026, 12, 30);

      final borrowedTool = Tool(
        id: 'tool-1',
        name: 'Sirkelsag',
        brand: 'Makita',
        ownerId: 'owner-1',
        ownerName: 'Jens',
        isBorrowed: true,
        borrowDate: borrowStart,
        returnDate: borrowDue,
        borrowedBy: 'Ola Nordmann',
        borrowedById: 'member-2',
        borrowerPhone: '99988777',
        borrowerEmail: 'ola@example.no',
        notes: 'Nytt sagblad montert i november',
      );

      final returnedTool = borrowedTool.copyWith(
        isBorrowed: false,
        borrowDate: null,
        returnDate: null,
        borrowedBy: null,
        borrowedById: null,
        borrowerPhone: null,
        borrowerEmail: null,
      );

      expect(returnedTool.isBorrowed, isFalse);
      expect(returnedTool.borrowDate, isNull);
      expect(returnedTool.returnDate, isNull);
      expect(returnedTool.borrowedBy, isNull);
      expect(returnedTool.borrowedById, isNull);
      expect(returnedTool.borrowerPhone, isNull);
      expect(returnedTool.borrowerEmail, isNull);
      // General tool notes must remain intact!
      expect(returnedTool.notes, 'Nytt sagblad montert i november');
      expect(returnedTool.brand, 'Makita');
    });

    test('Tool.fromMap handles Firestore Timestamps, ISO strings, and documentId',
        () {
      final due = DateTime(2026, 12, 31, 12, 0);
      final map = <String, dynamic>{
        'name': 'Vinkelsliper',
        'brand': 'Ryobi',
        'isBorrowed': true,
        'borrowDate': '2026-12-25T10:00:00.000',
        'returnDate': Timestamp.fromDate(due),
        'borrowedBy': 'Kari',
        'borrowedById': 'uid-kari',
        'communityRating': 4.5,
        'totalCommunityRatings': 2,
        'ownerId': 'uid-owner',
        'ownerName': 'Jens',
        'isAvailableForCommunity': true,
      };

      final tool = Tool.fromMap(map, documentId: 'doc-123');
      expect(tool.id, 'doc-123');
      expect(tool.name, 'Vinkelsliper');
      expect(tool.isBorrowed, isTrue);
      expect(tool.borrowDate, DateTime(2026, 12, 25, 10, 0));
      expect(tool.returnDate, due);
      expect(tool.borrowedBy, 'Kari');
      expect(tool.borrowedById, 'uid-kari');
      expect(tool.communityRating, 4.5);
      expect(tool.totalCommunityRatings, 2);
    });

    test('BorrowHistory round-trips through toMap and fromMap', () {
      final history = BorrowHistory(
        id: 'hist-1',
        borrowerId: 'uid-2',
        borrowerName: 'Per Hansen',
        borrowerPhone: '12345678',
        borrowDate: DateTime(2026, 12, 1),
        dueDate: DateTime(2026, 12, 8),
        returnDate: DateTime(2026, 12, 7),
        notes: 'Levert tilbake i topp stand',
      );

      final restored = BorrowHistory.fromMap(history.toMap());
      expect(restored.id, 'hist-1');
      expect(restored.borrowerName, 'Per Hansen');
      expect(restored.borrowerPhone, '12345678');
      expect(restored.notes, 'Levert tilbake i topp stand');
      expect(restored.returnDate, DateTime(2026, 12, 7));
    });
  });

  group('CommunityMember & ToolRating models', () {
    test('CommunityMember.initial never throws RangeError on empty or padded names',
        () {
      expect(CommunityMember(id: '1', name: 'ola').initial, 'O');
      expect(CommunityMember(id: '2', name: '  kari ').initial, 'K');
      expect(CommunityMember(id: '3', name: '').initial, '?');
      expect(CommunityMember(id: '4', name: '   ').initial, '?');
    });

    test('CommunityMember.copyWith can clear optional contact fields to null',
        () {
      final member = CommunityMember(
        id: 'm1',
        name: 'Jens',
        email: 'jens@example.com',
        phone: '90000000',
        address: 'Oslo',
        bio: 'Verktøyentusiast',
      );

      final cleared = member.copyWith(
        phone: null,
        address: null,
        bio: null,
      );

      expect(cleared.name, 'Jens');
      expect(cleared.email, 'jens@example.com');
      expect(cleared.phone, isNull);
      expect(cleared.address, isNull);
      expect(cleared.bio, isNull);
    });

    test('ToolRating.fromMap safely parses defaults and documentId', () {
      final rating = ToolRating.fromMap({
        'toolId': 't1',
        'raterId': 'u2',
        'raterName': 'Kari',
        'borrowerId': 'u2',
        'borrowerName': 'Kari',
        'rating': 5,
        'comment': 'Fungerte utmerket!',
      }, documentId: 'r-99');

      expect(rating.id, 'r-99');
      expect(rating.rating, 5.0);
      expect(rating.isReturned, isTrue);
      expect(rating.isOnTime, isTrue);
      expect(rating.isInGoodCondition, isTrue);
    });
  });

  group('BorrowRequest model', () {
    test('round-trips through toMap and fromMap and exposes status helpers',
        () {
      final start = DateTime(2026, 12, 29);
      final end = DateTime(2027, 1, 3);
      final req = BorrowRequest(
        id: 'req-1',
        toolId: 'tool-42',
        toolName: 'Laservater',
        borrowerId: 'uid-b',
        borrowerName: 'Ola',
        ownerId: 'uid-o',
        requestDate: start,
        dueDate: end,
        notes: 'Skal henge opp kjøkkenskap',
        status: 'pending',
      );

      expect(req.isPending, isTrue);
      expect(req.isApproved, isFalse);

      final restored =
          BorrowRequest.fromMap(req.toMap(), documentId: 'req-doc-1');
      expect(restored.id, 'req-doc-1');
      expect(restored.toolName, 'Laservater');
      expect(restored.borrowerName, 'Ola');
      expect(restored.requestDate, start);
      expect(restored.dueDate, end);
      expect(restored.notes, 'Skal henge opp kjøkkenskap');
      expect(restored.isPending, isTrue);

      final approved = BorrowRequest.fromMap(
        {...req.toMap(), 'status': 'approved'},
        documentId: 'req-doc-2',
      );
      expect(approved.isApproved, isTrue);
      expect(approved.isPending, isFalse);
    });
  });
}
