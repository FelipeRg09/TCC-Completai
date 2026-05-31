import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../app/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../viewmodels/login_viewmodel.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {

  final LoginViewModel _viewModel =
      LoginViewModel();

  final TextEditingController
      _emailController =
      TextEditingController();

  final TextEditingController
      _passwordController =
      TextEditingController();

  bool _isLoading = false;

  Future<void> _login() async {

    final errorMessage =
        _viewModel.validateLogin(
      email: _emailController.text,
      password: _passwordController.text,
    );

    if (errorMessage != null) {

      _showMessage(errorMessage);
      return;
    }

    try {

      setState(() {
        _isLoading = true;
      });

      await _viewModel.login(
        email: _emailController.text,
        password: _passwordController.text,
      );

      if (!mounted) return;

      _showMessage(
        'Login realizado com sucesso!',
      );

      final uid = FirebaseAuth
          .instance.currentUser!.uid;

      final userDoc =
          await FirebaseFirestore.instance
              .collection('users')
              .doc(uid)
              .get();

      final stationDoc =
          await FirebaseFirestore.instance
              .collection('gas_stations')
              .doc(uid)
              .get();

      if (stationDoc.exists &&
          stationDoc.data()?['type'] ==
              'gas_station') {

        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.stationProfile,
          (route) => false,
        );

      } else if (userDoc.exists &&
          userDoc.data()?['type'] ==
              'client') {

        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.profile,
          (route) => false,
        );

      } else {

        _showMessage(
          'Tipo de usuário não identificado.',
        );
      }

    } catch (e) {

      if (!mounted) return;

      _showMessage(
        'E-mail ou senha inválidos.',
      );

    } finally {

      if (mounted) {

        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showMessage(String message) {

    ScaffoldMessenger.of(context)
        .showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {

    _emailController.dispose();
    _passwordController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor:
          AppTheme.background,

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding:
                const EdgeInsets.all(24),

            child: Container(
              padding:
                  const EdgeInsets.all(24),

              decoration: BoxDecoration(
                color: AppTheme.card,

                borderRadius:
                    BorderRadius.circular(20),

                border: Border.all(
                  color: Colors.white
                      .withValues(alpha: 0.05),
                ),
              ),

              child: Column(
                children: [

                  const Icon(
                    Icons.bolt,
                    size: 48,
                    color: AppTheme.green,
                  ),

                  const SizedBox(height: 16),

                  const Text(
                    'Completai!',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight:
                          FontWeight.bold,
                      color:
                          AppTheme.textLight,
                    ),
                  ),

                  const SizedBox(height: 24),

                  CustomTextField(
                    label: 'E-mail',
                    hint: 'seu@email.com',
                    icon:
                        Icons.email_outlined,
                    controller:
                        _emailController,
                    keyboardType:
                        TextInputType
                            .emailAddress,
                  ),

                  const SizedBox(height: 16),

                  CustomTextField(
                    label: 'Senha',
                    hint: '********',
                    icon:
                        Icons.lock_outline,
                    controller:
                        _passwordController,
                    obscureText: true,
                  ),

                  const SizedBox(height: 24),

                  CustomButton(
                    text: 'Entrar',
                    isLoading: _isLoading,
                    onPressed: _login,
                  ),

                  const SizedBox(height: 16),

                  TextButton(
                    onPressed: () {

                      Navigator.pushNamed(
                        context,
                        AppRoutes
                            .forgotPassword,
                      );
                    },

                    child: const Text(
                      'Esqueci minha senha',
                      style: TextStyle(
                        color:
                            AppTheme.green,
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  TextButton(
                    onPressed: () {

                      Navigator.pushNamed(
                        context,
                        AppRoutes
                            .registerType,
                      );
                    },

                    child: const Text(
                      'Criar conta',
                      style: TextStyle(
                        color:
                            AppTheme.green,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

