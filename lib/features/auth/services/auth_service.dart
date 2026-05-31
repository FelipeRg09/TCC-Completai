import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_model.dart';

class AuthService {
  // Instância do Firebase Authentication
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Instância do Firestore
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  // =========================
  // CADASTRO DE USUÁRIO
  // =========================
  Future<void> registerUser(UserModel user) async {
    try {
      print('Iniciando cadastro...');

      // Cria usuário no Authentication
      final UserCredential credential =
          await _auth.createUserWithEmailAndPassword(
        email: user.email,
        password: user.password,
      );

      print('Usuário autenticado criado.');

      // UID único gerado pelo Firebase
      final String uid = credential.user!.uid;

      print('UID: $uid');

      // Salva dados adicionais no Firestore
      await _firestore.collection('users').doc(uid).set({
        'uid': uid,
        'name': user.name,
        'email': user.email,
        'phone': user.phone,
        'type': 'client',
        'createdAt': DateTime.now().toIso8601String(),
      });

      print('Usuário salvo no Firestore.');

    } on FirebaseAuthException catch (e) {

      // Erros específicos do Authentication
      print('ERRO AUTH: ${e.code}');
      rethrow;

    } catch (e) {

      // Outros erros
      print('ERRO FIREBASE: $e');
      rethrow;
    }
  }

// =========================
  // LOGIN
  // =========================
  Future<void> login({
    required String email,
    required String password,
  }) async {
    try {

      print('Iniciando login...');

      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      print('Login realizado com sucesso.');

    } on FirebaseAuthException catch (e) {

      print('ERRO LOGIN: ${e.code}');
      rethrow;

    } catch (e) {

      print('ERRO GERAL LOGIN: $e');
      rethrow;
    }
  }

  // =========================
  // BUSCAR DADOS DO USUÁRIO
  // =========================
  Future<Map<String, dynamic>?> getCurrentUserData() async {
    final user = _auth.currentUser;

    if (user == null) return null;

    final doc = await _firestore
        .collection('users')
        .doc(user.uid)
        .get();

    return doc.data();
  }

  // =========================
  // ATUALIZAR NOME
  // =========================
  Future<void> updateName(String name) async {
    final user = _auth.currentUser;

    if (user == null) return;

    await _firestore
        .collection('users')
        .doc(user.uid)
        .update({
      'name': name,
    });
  }

  // =========================
  // ATUALIZAR CELULAR
  // =========================
  Future<void> updatePhone(String phone) async {
    final user = _auth.currentUser;

    if (user == null) return;

    await _firestore
        .collection('users')
        .doc(user.uid)
        .update({
      'phone': phone,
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
