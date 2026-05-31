import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../app/app_routes.dart';
import '../../../core/theme/app_theme.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  Future<void> _goToProfile(BuildContext context) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) return;

    final stationDoc = await FirebaseFirestore.instance
        .collection('gas_stations')
        .doc(uid)
        .get();

    if (!context.mounted) return;

    if (stationDoc.exists && stationDoc.data()?['type'] == 'gas_station') {
      Navigator.pushNamed(context, AppRoutes.stationProfile);
    } else {
      Navigator.pushNamed(context, AppRoutes.profile);
    }
  }

  Future<void> _logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();

    if (!context.mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.login,
      (route) => false,
    );
  }

  Future<void> _deleteAccount(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) {
        return AlertDialog(
          backgroundColor: AppTheme.card,
          title: const Text(
            'Excluir conta',
            style: TextStyle(color: AppTheme.textLight),
          ),
          content: const Text(
            'Tem certeza que deseja excluir sua conta? Essa ação não poderá ser desfeita.',
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text(
                'Cancelar',
                style: TextStyle(color: Colors.white70),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text(
                'Excluir',
                style: TextStyle(color: Colors.redAccent),
              ),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    try {
      final uid = user.uid;

      final firestore = FirebaseFirestore.instance;

      final stationDoc =
          await firestore.collection('gas_stations').doc(uid).get();

      if (stationDoc.exists) {
        await firestore.collection('gas_stations').doc(uid).delete();
      } else {
        await firestore.collection('users').doc(uid).delete();
      }

      await user.delete();

      if (!context.mounted) return;

      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.login,
        (route) => false,
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Erro ao excluir conta. Faça login novamente e tente de novo.',
          ),
        ),
      );
    }
  }

  Widget _buildOptionTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color iconColor = AppTheme.green,
    Color textColor = AppTheme.textLight,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.05),
        ),
      ),
      child: ListTile(
        leading: Icon(icon, color: iconColor),
        title: Text(
          title,
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.w600,
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
          color: Colors.white54,
        ),
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.background,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Configurações',
          style: TextStyle(
            color: AppTheme.textLight,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Minha conta',
                style: TextStyle(
                  color: AppTheme.textLight,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              _buildOptionTile(
                icon: Icons.person_outline,
                title: 'Editar perfil',
                onTap: () {
                  _goToProfile(context);
                },
              ),
              const SizedBox(height: 32),
              const Text(
                'Sessão',
                style: TextStyle(
                  color: AppTheme.textLight,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              _buildOptionTile(
                icon: Icons.logout,
                title: 'Sair da conta',
                iconColor: Colors.redAccent,
                textColor: Colors.redAccent,
                onTap: () {
                  _logout(context);
                },
              ),
              const SizedBox(height: 32),
              const Text(
                'Zona de perigo',
                style: TextStyle(
                  color: Colors.redAccent,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              _buildOptionTile(
                icon: Icons.delete_outline,
                title: 'Excluir conta',
                iconColor: Colors.redAccent,
                textColor: Colors.redAccent,
                onTap: () {
                  _deleteAccount(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}