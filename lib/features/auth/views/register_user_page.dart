import 'package:flutter/material.dart';
import '../../../../app/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../viewmodels/register_user_viewmodel.dart';
import 'package:flutter/services.dart';

class RegisterUserPage extends StatefulWidget {
  const RegisterUserPage({super.key});

  @override
  State<RegisterUserPage> createState() => _RegisterUserPageState();
}

class _RegisterUserPageState extends State<RegisterUserPage> {
  final RegisterUserViewModel _viewModel = RegisterUserViewModel();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isLoading = false;

  Future<void> _registerUser() async {
    if (_nameController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _phoneController.text.isEmpty ||
        _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preencha todos os campos.')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await _viewModel.register(
        name: _nameController.text,
        email: _emailController.text,
        phone: _phoneController.text,
        password: _passwordController.text,
      );
    } catch (error) {
      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao cadastrar: $error'),
        ),
      );

      return;
    }

    setState(() {
      _isLoading = false;
    });

    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Conta criada com sucesso!')));

    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.login,
      (route) => false,
    );
  }

  @override
  void dispose() {
    // Libera os controllers da memória quando a tela é fechada.
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,

      appBar: AppBar(title: const Text('Cadastro - Usuário')),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),

          child: Column(
            children: [
              const Icon(Icons.bolt, size: 52, color: AppTheme.green),

              const SizedBox(height: 16),

              const Text(
                'Torne-se um Usuário',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textLight,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Junte-se ao Completai! e economize agora.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.textMuted),
              ),

              const SizedBox(height: 32),

              CustomTextField(
                label: 'Nome completo',
                hint: 'Ex: Marcos Vinicius',
                icon: Icons.person_outline,
                controller: _nameController,
              ),

              const SizedBox(height: 16),

              CustomTextField(
                label: 'E-mail',
                hint: 'email@exemplo.com',
                icon: Icons.email_outlined,
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
              ),

              const SizedBox(height: 16),

              CustomTextField(
                label: 'Celular',
                hint: '17999999999',
                icon: Icons.phone_outlined,
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(11),
                ],
              ),

              const SizedBox(height: 16),

              CustomTextField(
                label: 'Senha',
                hint: '********',
                icon: Icons.lock_outline,
                controller: _passwordController,
                obscureText: true,
              ),

              const SizedBox(height: 28),

              CustomButton(
                text: 'Criar Conta',
                isLoading: _isLoading,
                onPressed: _registerUser,
              ),

              const SizedBox(height: 20),

              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text(
                  'Já possui uma conta? Fazer Login',
                  style: TextStyle(color: AppTheme.green),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
