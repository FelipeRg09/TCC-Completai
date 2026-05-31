import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/gas_station_model.dart';

class GasStationService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> registerStation(GasStationModel station) async {
    final UserCredential credential =
        await _auth.createUserWithEmailAndPassword(
      email: station.email,
      password: station.password,
    );

    final String uid = credential.user!.uid;

    await _firestore.collection('gas_stations').doc(uid).set({
      'uid': uid,
      'name': station.name,
      'cnpj': station.cnpj,
      'phone': station.phone,
      'email': station.email,
      'address': station.address,
      'neighborhood': station.neighborhood,
      'city': station.city,
      'type': 'gas_station',
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  // =========================
  // BUSCAR DADOS DO POSTO
  // =========================
  Future<Map<String, dynamic>?> getCurrentStationData() async {

    final user = _auth.currentUser;

    if (user == null) return null;

    final doc = await _firestore
        .collection('gas_stations')
        .doc(user.uid)
        .get();

    return doc.data();
  }

  // =========================
  // ATUALIZAR DADOS DO POSTO
  // =========================
  Future<void> updateStationField({
    required String field,
    required String value,
  }) async {

    final user = _auth.currentUser;

    if (user == null) return;

    await _firestore
        .collection('gas_stations')
        .doc(user.uid)
        .update({
      field: value,
    });
  }

  // =========================
  // ALTERAR SENHA
  // =========================
  Future<void> updatePassword({
    required String oldPassword,
    required String newPassword,
  }) async {

    final user = _auth.currentUser;

    if (user == null || user.email == null) return;

    final credential = EmailAuthProvider.credential(
      email: user.email!,
      password: oldPassword,
    );

    await user.reauthenticateWithCredential(
      credential,
    );

    await user.updatePassword(newPassword);
  }
}

