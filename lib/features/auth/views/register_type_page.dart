import 'package:flutter/material.dart';

import '../../../../app/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/custom_button.dart';

class RegisterTypePage extends StatelessWidget {
  const RegisterTypePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,

      appBar: AppBar(
        title: const Text('Criar conta'),
      ),

      body: Padding(
        padding: const EdgeInsets.all(24),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Como você deseja se cadastrar?',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppTheme.textLight,
              ),
            ),

            const SizedBox(height: 12),

            const Text(
              'Escolha o tipo de conta para continuar no Completai!',
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.textMuted,
              ),
            ),

            const SizedBox(height: 32),

            CustomButton(
              text: 'Sou cliente',
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.registerUser);
              },
            ),

            const SizedBox(height: 16),

            CustomButton(
              text: 'Sou posto de combustível',
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  AppRoutes.registerStationStepOne,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}