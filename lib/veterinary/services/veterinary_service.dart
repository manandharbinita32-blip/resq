
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class VeterinaryService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  Future<void> registerVeterinarian({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String clinicName,
    required String qualification,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user!;

    try {
      await _firestore
          .collection('veterinarians')
          .doc(user.uid)
          .set({
        'uid': user.uid,
        'name': name.trim(),
        'email': email.trim(),
        'phone': phone.trim(),
        'clinicName': clinicName.trim(),
        'qualification': qualification.trim(),
        'role': 'veterinarian',
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Do not leave the newly registered veterinarian signed in.
      await _auth.signOut();
    } catch (e) {
      await user.delete();
      rethrow;
    }
  }

  Future<DocumentSnapshot<Map<String, dynamic>>> getVeterinarian(
      String uid,
      ) {
    return _firestore
        .collection('veterinarians')
        .doc(uid)
        .get();
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> veterinarianStatus(
      String uid,
      ) {
    return _firestore
        .collection('veterinarians')
        .doc(uid)
        .snapshots();
  }

  Future<UserCredential> loginVeterinarian({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    try {
      final uid = credential.user!.uid;
      final application = await getVeterinarian(uid);

      if (!application.exists) {
        throw Exception('Veterinary account not found.');
      }

      final data = application.data();

      if (data?['role'] != 'veterinarian') {
        throw Exception('Invalid veterinary account.');
      }

      if (data?['status'] != 'approved') {
        if (data?['status'] == 'rejected') {
          throw Exception(
            'Your veterinary application has been rejected.',
          );
        }

        throw Exception(
          'Your account is waiting for admin approval.',
        );
      }

      return credential;
    } catch (e) {
      await _auth.signOut();
      rethrow;
    }
  }

  Future<void> logoutVeterinarian() async {
    await _auth.signOut();
  }
}
