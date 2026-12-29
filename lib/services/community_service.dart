import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:my_tool_shed/models/borrow_request.dart';
import 'package:my_tool_shed/models/community_member.dart';
import 'package:my_tool_shed/models/tool.dart';
import 'package:my_tool_shed/models/tool_rating.dart';
import 'package:my_tool_shed/utils/logger.dart';

class CommunityService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _communityMembersCollection = 'community_members';
  final String _toolRatingsCollection = 'tool_ratings';

  static String _fallbackDisplayName(User user) {
    final displayName = user.displayName?.trim();
    if (displayName != null && displayName.isNotEmpty) {
      return displayName;
    }
    final emailPrefix = user.email?.split('@').first.trim();
    if (emailPrefix != null && emailPrefix.isNotEmpty) {
      return emailPrefix;
    }
    return 'Member';
  }

  /// Ensures the authenticated user has valid documents in both `users/{uid}`
  /// and `community_members/{uid}` without overwriting existing profile fields.
  Future<void> ensureCurrentUserProfile(User? user) async {
    if (user == null) return;

    final userRef = _firestore.collection('users').doc(user.uid);
    final memberRef =
        _firestore.collection(_communityMembersCollection).doc(user.uid);

    final results = await Future.wait([userRef.get(), memberRef.get()]);
    final userDoc = results[0];
    final memberDoc = results[1];

    if (userDoc.exists && memberDoc.exists) {
      return;
    }

    final defaultMember = CommunityMember(
      id: user.uid,
      name: _fallbackDisplayName(user),
      email: user.email,
      photoUrl: user.photoURL,
    );

    final batch = _firestore.batch();
    if (!userDoc.exists) {
      batch.set(userRef, defaultMember.toFirestore());
    }
    if (!memberDoc.exists) {
      batch.set(memberRef, defaultMember.toMap());
    }
    await batch.commit();
  }

  Future<void> addCommunityMember(CommunityMember member) async {
    final currentUid = FirebaseAuth.instance.currentUser?.uid;
    if (currentUid == null || currentUid != member.id) {
      throw Exception('You can only create your own community profile.');
    }
    await updateCommunityMember(member);
  }

  Future<void> updateCommunityMember(CommunityMember member) async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null || currentUser.uid != member.id) {
      throw Exception('You only have permission to edit your own profile.');
    }

    try {
      final batch = _firestore.batch();
      final userRef = _firestore.collection('users').doc(member.id);
      final communityRef =
          _firestore.collection(_communityMembersCollection).doc(member.id);

      batch.set(userRef, member.toFirestore(), SetOptions(merge: true));
      batch.set(communityRef, member.toMap(), SetOptions(merge: true));

      // Keep ownerName in sync on the user's tools
      final userToolsSnap = await userRef.collection('tools').get();
      for (final toolDoc in userToolsSnap.docs) {
        batch.update(toolDoc.reference, {'ownerName': member.name});
        final isShared =
            toolDoc.data()['isAvailableForCommunity'] as bool? ?? false;
        if (isShared) {
          batch.update(_firestore.collection('tools').doc(toolDoc.id), {
            'ownerName': member.name,
          });
        }
      }

      await batch.commit();

      if (currentUser.displayName != member.name) {
        await currentUser.updateDisplayName(member.name);
      }
    } catch (e, stackTrace) {
      AppLogger.error('Error updating community member', e, stackTrace);
      rethrow;
    }
  }

  Future<CommunityMember?> getCommunityMember(String memberId) async {
    if (memberId.isEmpty) return null;
    final doc = await _firestore
        .collection(_communityMembersCollection)
        .doc(memberId)
        .get();
    if (doc.exists && doc.data() != null) {
      return CommunityMember.fromMap(doc.data()!, documentId: doc.id);
    }
    return null;
  }

  Stream<List<CommunityMember>> getCommunityMembers() {
    return _firestore.collection(_communityMembersCollection).snapshots().map(
        (snapshot) => snapshot.docs
            .map((doc) =>
                CommunityMember.fromMap(doc.data(), documentId: doc.id))
            .toList());
  }

  // Trust System Operations
  Future<void> addTrust(String fromUserId, String toUserId) async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null || currentUser.uid != fromUserId) {
      throw Exception('You must be signed in to update your trust network.');
    }
    if (toUserId.isEmpty || fromUserId == toUserId) {
      throw Exception('Invalid member selected.');
    }

    await ensureCurrentUserProfile(currentUser);

    final fromUserRef =
        _firestore.collection(_communityMembersCollection).doc(fromUserId);
    final toUserRef =
        _firestore.collection(_communityMembersCollection).doc(toUserId);

    final toUserDoc = await toUserRef.get();
    if (!toUserDoc.exists) {
      throw Exception('Target member profile does not exist.');
    }

    final batch = _firestore.batch();
    batch.update(fromUserRef, {
      'trustedUsers': FieldValue.arrayUnion([toUserId]),
    });
    batch.update(toUserRef, {
      'trustedBy': FieldValue.arrayUnion([fromUserId]),
    });
    await batch.commit();
  }

  Future<void> removeTrust(String fromUserId, String toUserId) async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null || currentUser.uid != fromUserId) {
      throw Exception('You must be signed in to update your trust network.');
    }
    if (toUserId.isEmpty || fromUserId == toUserId) {
      throw Exception('Invalid member selected.');
    }

    await ensureCurrentUserProfile(currentUser);

    final fromUserRef =
        _firestore.collection(_communityMembersCollection).doc(fromUserId);
    final toUserRef =
        _firestore.collection(_communityMembersCollection).doc(toUserId);

    final toUserDoc = await toUserRef.get();

    final batch = _firestore.batch();
    batch.update(fromUserRef, {
      'trustedUsers': FieldValue.arrayRemove([toUserId]),
    });
    if (toUserDoc.exists) {
      batch.update(toUserRef, {
        'trustedBy': FieldValue.arrayRemove([fromUserId]),
      });
    }
    await batch.commit();
  }

  /// Atomically adds a tool rating and updates the tool's true average rating (0.0 - 5.0).
  Future<void> addToolRating(ToolRating rating) async {
    if (rating.toolId.isEmpty) {
      throw Exception('Tool ID is required to submit a rating.');
    }

    final ratingRef = _firestore.collection(_toolRatingsCollection).doc();
    final toolRef = _firestore.collection('tools').doc(rating.toolId);
    final clampedScore = rating.rating.clamp(0.0, 5.0).toDouble();

    await _firestore.runTransaction((transaction) async {
      final toolSnapshot = await transaction.get(toolRef);
      if (!toolSnapshot.exists || toolSnapshot.data() == null) {
        throw Exception('Community tool not found.');
      }

      final toolData = toolSnapshot.data()!;
      final oldCount =
          (toolData['totalCommunityRatings'] as num?)?.toInt() ?? 0;
      final oldAvg =
          (toolData['communityRating'] as num?)?.toDouble() ?? 0.0;

      final newCount = oldCount + 1;
      final newAvg = ((oldAvg * oldCount) + clampedScore) / newCount;

      final ratingMap = rating.toMap()
        ..['id'] = ratingRef.id
        ..['rating'] = clampedScore;

      transaction.set(ratingRef, ratingMap);
      transaction.update(toolRef, {
        'totalCommunityRatings': newCount,
        'communityRating': newAvg,
      });
    });
  }

  Stream<List<ToolRating>> getToolRatings(String toolId) {
    if (toolId.isEmpty) {
      return Stream.value(const <ToolRating>[]);
    }
    return _firestore
        .collection(_toolRatingsCollection)
        .where('toolId', isEqualTo: toolId)
        .orderBy('ratingDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ToolRating.fromMap(doc.data(), documentId: doc.id))
            .toList());
  }

  // Tool Sharing Operations
  Future<void> updateToolSharingSettings(Tool tool) async {
    try {
      final currentUserId = FirebaseAuth.instance.currentUser?.uid;
      if (currentUserId == null) {
        throw Exception('You must be logged in to update tool settings');
      }
      if (tool.ownerId != currentUserId) {
        throw Exception('You do not have permission to update this tool');
      }
      if (tool.id.isEmpty) {
        throw Exception('Tool ID cannot be empty');
      }

      final toolRef = _firestore
          .collection('users')
          .doc(tool.ownerId)
          .collection('tools')
          .doc(tool.id);

      final docSnapshot = await toolRef.get();
      if (!docSnapshot.exists) {
        throw Exception('Tool document does not exist');
      }

      final updateData = tool.toFirestore();
      final communityToolRef = _firestore.collection('tools').doc(tool.id);

      final batch = _firestore.batch();
      batch.set(toolRef, updateData, SetOptions(merge: true));

      if (!tool.isAvailableForCommunity) {
        batch.delete(communityToolRef);
      } else {
        batch.set(communityToolRef, updateData, SetOptions(merge: true));
      }

      await batch.commit();
      AppLogger.info('Tool sharing settings updated for tool ${tool.id}');
    } catch (e, stackTrace) {
      AppLogger.error('Error updating tool sharing settings', e, stackTrace);
      rethrow;
    }
  }

  Stream<List<Tool>> getCommunityTools() {
    return _firestore
        .collection('tools')
        .where('isAvailableForCommunity', isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Tool.fromMap(doc.data(), documentId: doc.id))
            .toList());
  }

  Stream<List<Tool>> getMemberCommunityTools(String ownerId) {
    if (ownerId.isEmpty) {
      return Stream.value(const <Tool>[]);
    }
    return _firestore
        .collection('tools')
        .where('ownerId', isEqualTo: ownerId)
        .where('isAvailableForCommunity', isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Tool.fromMap(doc.data(), documentId: doc.id))
            .toList());
  }

  // Tool Recommendations
  Stream<List<Tool>> getRecommendedTools(String userId) {
    if (userId.isEmpty) {
      return Stream.value(const <Tool>[]);
    }

    return _firestore
        .collection(_communityMembersCollection)
        .doc(userId)
        .snapshots()
        .asyncMap((userDoc) async {
      if (!userDoc.exists || userDoc.data() == null) {
        return <Tool>[];
      }

      final user =
          CommunityMember.fromMap(userDoc.data()!, documentId: userDoc.id);
      if (user.trustedUsers.isEmpty) {
        return <Tool>[];
      }

      // Firestore whereIn supports at most 30 elements per query
      final List<Tool> results = [];
      const int chunkSize = 30;
      for (var i = 0; i < user.trustedUsers.length; i += chunkSize) {
        final end = (i + chunkSize < user.trustedUsers.length)
            ? i + chunkSize
            : user.trustedUsers.length;
        final chunk = user.trustedUsers.sublist(i, end);

        final querySnapshot = await _firestore
            .collection('tools')
            .where('ownerId', whereIn: chunk)
            .where('isAvailableForCommunity', isEqualTo: true)
            .orderBy('communityRating', descending: true)
            .limit(10)
            .get();

        results.addAll(querySnapshot.docs
            .map((doc) => Tool.fromMap(doc.data(), documentId: doc.id)));
      }

      results.sort((a, b) => b.communityRating.compareTo(a.communityRating));
      return results.take(10).toList();
    });
  }

  Stream<CommunityMember> getMemberStream(String userId) {
    if (userId.isEmpty) {
      return Stream.value(CommunityMember(
        id: '',
        name: 'Unknown User',
        trustedBy: const [],
        trustedUsers: const [],
      ));
    }

    return _firestore
        .collection(_communityMembersCollection)
        .doc(userId)
        .snapshots()
        .map((doc) {
      if (!doc.exists || doc.data() == null) {
        return CommunityMember(
          id: userId,
          name: 'Unknown User',
          trustedBy: const [],
          trustedUsers: const [],
        );
      }
      return CommunityMember.fromFirestore(doc.data()!, documentId: doc.id);
    });
  }

  // --- Borrow Request Operations ---

  Future<void> submitBorrowRequest(BorrowRequest request) async {
    await _firestore.collection('borrow_requests').add(request.toMap());
  }

  Stream<List<BorrowRequest>> getIncomingBorrowRequests(String ownerId) {
    if (ownerId.isEmpty) {
      return Stream.value(const <BorrowRequest>[]);
    }
    return _firestore
        .collection('borrow_requests')
        .where('ownerId', isEqualTo: ownerId)
        .snapshots()
        .map((snapshot) {
      final list = snapshot.docs
          .map((doc) => BorrowRequest.fromMap(doc.data(), documentId: doc.id))
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  Stream<List<BorrowRequest>> getOutgoingBorrowRequests(String borrowerId) {
    if (borrowerId.isEmpty) {
      return Stream.value(const <BorrowRequest>[]);
    }
    return _firestore
        .collection('borrow_requests')
        .where('borrowerId', isEqualTo: borrowerId)
        .snapshots()
        .map((snapshot) {
      final list = snapshot.docs
          .map((doc) => BorrowRequest.fromMap(doc.data(), documentId: doc.id))
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  /// Approves or declines an incoming borrow request. When approved, atomically
  /// marks both the owner's tool and the shared community copy as borrowed.
  Future<void> respondToBorrowRequest(
    BorrowRequest request, {
    required bool approve,
  }) async {
    final currentUid = FirebaseAuth.instance.currentUser?.uid;
    if (currentUid == null || currentUid != request.ownerId) {
      throw Exception('Only the tool owner can respond to this request.');
    }

    final batch = _firestore.batch();
    final requestRef =
        _firestore.collection('borrow_requests').doc(request.id);

    batch.update(requestRef, {
      'status': approve ? 'approved' : 'declined',
    });

    if (approve && request.toolId.isNotEmpty) {
      final borrowerMember = await getCommunityMember(request.borrowerId);
      final borrowFields = <String, dynamic>{
        'isBorrowed': true,
        'borrowedBy': request.borrowerName,
        'borrowedById': request.borrowerId,
        'borrowDate': Timestamp.fromDate(request.requestDate),
        'returnDate': Timestamp.fromDate(request.dueDate),
        'borrowerPhone': borrowerMember?.phone,
        'borrowerEmail': borrowerMember?.email,
      };

      final userToolRef = _firestore
          .collection('users')
          .doc(request.ownerId)
          .collection('tools')
          .doc(request.toolId);
      final communityToolRef =
          _firestore.collection('tools').doc(request.toolId);

      batch.update(userToolRef, borrowFields);
      batch.update(communityToolRef, borrowFields);
    }

    await batch.commit();
  }
}
