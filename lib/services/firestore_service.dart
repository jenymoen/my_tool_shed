import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:my_tool_shed/models/tool.dart';
import 'package:my_tool_shed/services/storage_service.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  User? get currentUser => _auth.currentUser;

  CollectionReference<Tool> _userToolsCollection() {
    final uid = currentUser?.uid;
    if (uid == null) {
      throw Exception('User not logged in for Firestore operations');
    }
    return _db
        .collection('users')
        .doc(uid)
        .collection('tools')
        .withConverter<Tool>(
          fromFirestore: Tool.fromFirestore,
          toFirestore: (Tool tool, options) => tool.toFirestore(),
        );
  }

  Stream<List<Tool>> getToolsStream() {
    return _userToolsCollection().snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => doc.data()).toList();
    });
  }

  Future<String> addTool(Tool tool) async {
    final docRef = await _userToolsCollection().add(tool);
    if (tool.isAvailableForCommunity) {
      await _db
          .collection('tools')
          .doc(docRef.id)
          .set(tool.toFirestore(), SetOptions(merge: true));
    }
    return docRef.id;
  }

  /// Atomically updates the user's tool and keeps the community `/tools/{id}` copy in sync.
  Future<void> updateTool(Tool tool) async {
    final uid = currentUser?.uid;
    if (uid == null) {
      throw Exception('User not logged in for Firestore operations');
    }
    if (tool.id.isEmpty) {
      throw Exception('Tool ID cannot be empty for update operation');
    }

    final batch = _db.batch();
    final userToolRef =
        _db.collection('users').doc(uid).collection('tools').doc(tool.id);
    final communityToolRef = _db.collection('tools').doc(tool.id);
    final data = tool.toFirestore();

    batch.update(userToolRef, data);
    if (tool.isAvailableForCommunity) {
      batch.set(communityToolRef, data, SetOptions(merge: true));
    } else {
      batch.delete(communityToolRef);
    }

    await batch.commit();
  }

  /// Deletes the tool, its borrowHistory subcollection, and any shared community copy.
  Future<void> deleteTool(String toolId) async {
    final uid = currentUser?.uid;
    if (uid == null) {
      throw Exception('User not logged in for Firestore operations');
    }
    if (toolId.isEmpty) {
      throw Exception('Tool ID cannot be empty for delete operation');
    }

    await deleteAllBorrowHistoryForTool(toolId);

    final batch = _db.batch();
    final userToolRef =
        _db.collection('users').doc(uid).collection('tools').doc(toolId);
    final communityToolRef = _db.collection('tools').doc(toolId);

    batch.delete(userToolRef);
    batch.delete(communityToolRef);
    await batch.commit();
  }

  // --- Borrow History Methods (subcollection of tools) ---

  CollectionReference<BorrowHistory> _borrowHistoryCollection(String toolId) {
    final uid = currentUser?.uid;
    if (uid == null) {
      throw Exception('User not logged in for Firestore operations');
    }
    if (toolId.isEmpty) {
      throw Exception('Tool ID cannot be empty for borrow history operations');
    }
    return _db
        .collection('users')
        .doc(uid)
        .collection('tools')
        .doc(toolId)
        .collection('borrowHistory')
        .withConverter<BorrowHistory>(
          fromFirestore: BorrowHistory.fromFirestore,
          toFirestore: (BorrowHistory history, options) =>
              history.toFirestore(),
        );
  }

  Stream<List<BorrowHistory>> getBorrowHistoryStream(String toolId) {
    return _borrowHistoryCollection(toolId)
        .orderBy('borrowDate', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => doc.data()).toList();
    });
  }

  Future<void> addBorrowHistory(String toolId, BorrowHistory history) async {
    await _borrowHistoryCollection(toolId).add(history);
  }

  Future<void> updateBorrowHistory(String toolId, BorrowHistory history) async {
    if (history.id.isEmpty) {
      throw Exception('BorrowHistory ID cannot be empty for update operation');
    }
    return _borrowHistoryCollection(toolId)
        .doc(history.id)
        .update(history.toFirestore());
  }

  Future<void> deleteBorrowHistoryEntry(String toolId, String historyId) async {
    if (historyId.isEmpty) {
      throw Exception('BorrowHistory ID cannot be empty for delete operation');
    }
    return _borrowHistoryCollection(toolId).doc(historyId).delete();
  }

  Future<void> deleteAllBorrowHistoryForTool(String toolId) async {
    final snapshot = await _borrowHistoryCollection(toolId).get();
    if (snapshot.docs.isEmpty) return;

    final batch = _db.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  /// Deletes all Firestore and Storage data owned by the current user prior to account deletion.
  Future<void> deleteAllCurrentUserData() async {
    final uid = currentUser?.uid;
    if (uid == null) {
      throw Exception('User not logged in');
    }

    final storageService = StorageService();
    final toolsSnap = await _userToolsCollection().get();

    for (final toolDoc in toolsSnap.docs) {
      final tool = toolDoc.data();
      if (tool.imagePath != null) {
        await storageService.deleteToolImage(tool.imagePath);
      }
      await deleteTool(toolDoc.id);
    }

    // Delete incoming/outgoing borrow requests involving this user
    final incomingReqs = await _db
        .collection('borrow_requests')
        .where('ownerId', isEqualTo: uid)
        .get();
    final outgoingReqs = await _db
        .collection('borrow_requests')
        .where('borrowerId', isEqualTo: uid)
        .get();

    final batch = _db.batch();
    for (final doc in incomingReqs.docs) {
      batch.delete(doc.reference);
    }
    for (final doc in outgoingReqs.docs) {
      batch.delete(doc.reference);
    }
    batch.delete(_db.collection('community_members').doc(uid));
    batch.delete(_db.collection('users').doc(uid));
    await batch.commit();
  }
}
