import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String> uploadListingImage(
      {required File imageFile, required String listingId}) async {
    final ref = _storage.ref().child('listings').child('$listingId.jpg');
    final task = await ref.putFile(
        imageFile, SettableMetadata(contentType: 'image/jpeg'));
    return await task.ref.getDownloadURL();
  }

  Future<void> deleteListingImage(String listingId) async {
    try {
      await _storage.ref().child('listings').child('$listingId.jpg').delete();
    } catch (_) {}
  }
}
