import 'package:cloud_firestore/cloud_firestore.dart';

/// Minimal Firestore operations used by [FirestoreEventRepository].
///
/// Keeping this behind an interface lets repository tests use a fake.
abstract interface class FirestoreDataSource {
  Stream<List<Map<String, dynamic>>> watchCollection(String collection);
  Future<List<Map<String, dynamic>>> fetchCollection(String collection);
  Future<Map<String, dynamic>?> fetchDocument(String collection, String id);
  Future<void> setDocument(
    String collection,
    String id,
    Map<String, dynamic> data,
  );
}

/// Production [FirestoreDataSource] backed by Cloud Firestore.
class FirebaseFirestoreDataSource implements FirestoreDataSource {
  FirebaseFirestoreDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  @override
  Stream<List<Map<String, dynamic>>> watchCollection(String collection) {
    return _firestore
        .collection(collection)
        .snapshots()
        .map(_snapshotToMaps);
  }

  @override
  Future<List<Map<String, dynamic>>> fetchCollection(String collection) async {
    final QuerySnapshot<Map<String, dynamic>> snapshot = await _firestore
        .collection(collection)
        .get();
    return _snapshotToMaps(snapshot);
  }

  @override
  Future<Map<String, dynamic>?> fetchDocument(
    String collection,
    String id,
  ) async {
    final DocumentSnapshot<Map<String, dynamic>> snapshot = await _firestore
        .collection(collection)
        .doc(id)
        .get();
    if (!snapshot.exists) {
      return null;
    }
    return _documentToMap(snapshot);
  }

  @override
  Future<void> setDocument(
    String collection,
    String id,
    Map<String, dynamic> data,
  ) async {
    await _firestore
        .collection(collection)
        .doc(id)
        .set(data, SetOptions(merge: true));
  }

  List<Map<String, dynamic>> _snapshotToMaps(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) {
    return snapshot.docs.map(_documentToMap).toList();
  }

  Map<String, dynamic> _documentToMap(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final Map<String, dynamic> data =
        Map<String, dynamic>.of(document.data() ?? <String, dynamic>{});
    data['id'] = document.id;
    return data;
  }
}
