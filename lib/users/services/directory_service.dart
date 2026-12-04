
import 'package:cloud_firestore/cloud_firestore.dart';

class DirectoryService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  Stream<List<Map<String, dynamic>>> getServices() {
    return _firestore
        .collection('services')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return doc.data();
      }).toList();
    });
  }
}
