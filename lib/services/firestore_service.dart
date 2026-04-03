import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/service_listing.dart';
import '../models/mock_data.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  static const _col = 'services';

  /// Real-time stream of all listings, ordered newest first.
  Stream<List<ServiceListing>> getListingsStream() {
    return _db
        .collection(_col)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => ServiceListing.fromFirestore(d)).toList());
  }

  /// Create a new listing. If id is empty, Firestore generates one.
  Future<void> createListing(ServiceListing listing) async {
    final docId =
        listing.id.isEmpty ? _db.collection(_col).doc().id : listing.id;
    await _db
        .collection(_col)
        .doc(docId)
        .set(listing.copyWith(id: docId).toFirestore());
  }

  /// Update an existing listing.
  Future<void> updateListing(ServiceListing listing) async {
    await _db
        .collection(_col)
        .doc(listing.id)
        .update(listing.toFirestore());
  }

  /// Delete a listing by id.
  Future<void> deleteListing(String id) async {
    await _db.collection(_col).doc(id).delete();
  }

  /// Seed mock listings on first run (only if collection is empty).
  Future<void> seedIfEmpty() async {
    final snap = await _db.collection(_col).limit(1).get();
    if (snap.docs.isNotEmpty) return;
    final batch = _db.batch();
    for (final l in mockListings) {
      batch.set(_db.collection(_col).doc(l.id), l.toFirestore());
    }
    await batch.commit();
  }
}
