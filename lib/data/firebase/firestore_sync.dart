import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../../domain/models/cargo.dart';
import '../../domain/models/user.dart';
import '../../firebase_options.dart';

class FirestoreSync {
  FirestoreSync._();
  final _auth = fb.FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;
  Future<void> _signedIn = Future.value();

  static Future<FirestoreSync?> connect() async {
    try {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
      return FirestoreSync._();
    } catch (e) {
      debugPrint('Firebase холбогдоогүй, зөвхөн SQLite ажиллана: $e');
      return null;
    }
  }

  void signIn(User user, String password) => _signedIn = _signIn(user, password).catchError(_log);
  void signOut() => _signedIn = _auth.signOut().catchError(_log);

  void addCargo(Cargo cargo, CargoHistory history) => _write(() => _cargo(cargo.id).set({
    ...cargo.toMap(),
    'owner_uid': _auth.currentUser!.uid,
    'history': [history.toMap()],
  }));
  void updateCargo(Cargo cargo) => _write(() => _cargo(cargo.id).update({
    'track_code': cargo.trackCode, 'description': cargo.description,
  }));
  void deleteCargo(String cargoId) => _write(() => _cargo(cargoId).delete());
  void setWeight(String cargoId, double weight, int price) =>
      _write(() => _cargo(cargoId).update({'weight': weight, 'price': price}));
  void changeStatus(CargoHistory history) => _write(() => _cargo(history.cargoId).update({
    'status': history.status.name,
    'history': FieldValue.arrayUnion([history.toMap()]),
  }));

  DocumentReference<Map<String, dynamic>> _cargo(String id) => _db.collection('cargos').doc(id);
  void _write(Future<void> Function() action) => _signedIn.then((_) => action()).catchError(_log);
  void _log(Object e) => debugPrint('Firestore алдаа: $e');

  Future<void> _signIn(User user, String password) async {
    final email = '${user.phone}@cargo.app';
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
    } on fb.FirebaseAuthException {
      await _auth.createUserWithEmailAndPassword(email: email, password: password);
    }
    final doc = _db.collection('users').doc(_auth.currentUser!.uid);
    if ((await doc.get()).exists) return;
    await doc.set({'name': user.name, 'phone': user.phone, 'role': UserRole.user.name});
  }
}
