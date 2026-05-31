import 'package:flutter/material.dart';

import '../../../app/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../auth/services/auth_service.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() =>
      _ProfilePageState();
}

class _ProfilePageState
    extends State<ProfilePage> {

  final AuthService _authService =
      AuthService();

  final TextEditingController
      _nameController =
      TextEditingController();

  final TextEditingController
      _emailController =
      TextEditingController();

  final TextEditingController
      _phoneController =
      TextEditingController();

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {

    final data =
        await _authService
            .getCurrentUserData();

    if (data != null) {

      _nameController.text =
          data['name'] ?? '';

      _emailController.text =
          data['email'] ?? '';

      _phoneController.text =
          data['phone'] ?? '';
    }

    if (mounted) {

      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showMessage(String message) {

    ScaffoldMessenger.of(context)
        .showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _editInfo({
    required String title,
    required TextEditingController
        controller,
    required Future<void> Function(
      String value,
    )
        onSave,
  }) async {

    final TextEditingController
        tempController =
        TextEditingController(
      text: controller.text,
    );

    await showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          backgroundColor:
              AppTheme.card,

          title: Text(
            'Alterar $title',
            style: const TextStyle(
              color:
                  AppTheme.textLight,
            ),
          ),

          content: TextField(
            controller: tempController,

            style: const TextStyle(
              color:
                  AppTheme.textLight,
            ),

            decoration: InputDecoration(
              enabledBorder:
                  OutlineInputBorder(
                borderSide:
                    BorderSide(
                  color: Colors.white
                      .withValues(
                    alpha: 0.1,
                  ),
                ),
              ),

              focusedBorder:
                  const OutlineInputBorder(
                borderSide:
                    BorderSide(
                  color:
                      AppTheme.green,
                ),
              ),
            ),
          ),

          actions: [

            TextButton(
              onPressed: () {
                Navigator.pop(
                  context,
                );
              },

              child: const Text(
                'Cancelar',
                style: TextStyle(
                  color:
                      Colors.white70,
                ),
              ),
            ),

            TextButton(
              onPressed: () async {

                await onSave(
                  tempController.text
                      .trim(),
                );

                setState(() {
                  controller.text =
                      tempController
                          .text
                          .trim();
                });

                if (!mounted) return;

                Navigator.pop(
                  context,
                );

                _showMessage(
                  '$title atualizado com sucesso!',
                );
              },

              child: const Text(
                'Salvar',
                style: TextStyle(
                  color:
                      AppTheme.green,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _openChangePasswordModal() {

    final oldPasswordController =
        TextEditingController();

    final newPasswordController =
        TextEditingController();

    final confirmPasswordController =
        TextEditingController();

    showModalBottomSheet(
      context: context,
      backgroundColor:
          AppTheme.card,
      isScrollControlled: true,

      builder: (_) {
        return Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom:
                MediaQuery.of(
                          context,
                        )
                        .viewInsets
                        .bottom +
                    24,
          ),

          child: SingleChildScrollView(
            child: Column(
              mainAxisSize:
                  MainAxisSize.min,

              children: [

                const Text(
                  'Alterar senha',
                  style: TextStyle(
                    color:
                        AppTheme
                            .textLight,
                    fontSize: 22,
                    fontWeight:
                        FontWeight
                            .bold,
                  ),
                ),

                const SizedBox(
                  height: 24,
                ),

                CustomTextField(
                  label:
                      'Senha atual',
                  hint: '********',
                  icon: Icons
                      .lock_outline,
                  controller:
                      oldPasswordController,
                  obscureText: true,
                ),

                const SizedBox(
                  height: 16,
                ),

                CustomTextField(
                  label:
                      'Nova senha',
                  hint: '********',
                  icon: Icons
                      .lock_outline,
                  controller:
                      newPasswordController,
                  obscureText: true,
                ),

                const SizedBox(
                  height: 16,
                ),

                CustomTextField(
                  label:
                      'Confirmar nova senha',
                  hint: '********',
                  icon: Icons
                      .lock_outline,
                  controller:
                      confirmPasswordController,
                  obscureText: true,
                ),

                const SizedBox(
                  height: 24,
                ),

                CustomButton(
                  text:
                      'Salvar nova senha',

                  onPressed:
                      () async {

                    if (newPasswordController
                            .text !=
                        confirmPasswordController
                            .text) {

                      _showMessage(
                        'As senhas não coincidem.',
                      );

                      return;
                    }

                    try {

                      await _authService
                          .updatePassword(
                        oldPassword:
                            oldPasswordController
                                .text,
                        newPassword:
                            newPasswordController
                                .text,
                      );

                      if (!mounted)
                        return;

                      Navigator.pop(
                        context,
                      );

                      _showMessage(
                        'Senha alterada com sucesso!',
                      );

                    } catch (e) {

                      _showMessage(
                        'Erro ao alterar senha.',
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfoTile({
    required String title,
    required String value,
    required IconData icon,
    VoidCallback? onEdit,
  }) {

    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 18,
      ),

      decoration: BoxDecoration(
        color: AppTheme.background,

        borderRadius:
            BorderRadius.circular(
          16,
        ),

        border: Border.all(
          color: Colors.white
              .withValues(
            alpha: 0.05,
          ),
        ),
      ),

      child: Row(
        children: [

          Icon(
            icon,
            color: AppTheme.green,
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,

              children: [

                Text(
                  title,
                  style: TextStyle(
                    color: Colors
                        .white
                        .withValues(
                      alpha: 0.6,
                    ),
                    fontSize: 13,
                  ),
                ),

                const SizedBox(
                  height: 4,
                ),

                Text(
                  value,
                  style:
                      const TextStyle(
                    color: AppTheme
                        .textLight,
                    fontSize: 16,
                    fontWeight:
                        FontWeight
                            .w600,
                  ),
                ),
              ],
            ),
          ),

          if (onEdit != null)
            IconButton(
              onPressed: onEdit,
              icon: const Icon(
                Icons.edit,
                color:
                    AppTheme.green,
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor:
          AppTheme.background,

      appBar: AppBar(
        backgroundColor:
            AppTheme.background,

        elevation: 0,

        centerTitle: true,

        title: const Text(
          'Meu Perfil',
          style: TextStyle(
            color:
                AppTheme.textLight,
            fontWeight:
                FontWeight.bold,
          ),
        ),

        actions: [

          IconButton(
            onPressed: () {

              Navigator.pushNamed(
                context,
                AppRoutes.settings,
              );
            },

            icon: const Icon(
              Icons.settings,
              color:
                  AppTheme.textLight,
            ),
          ),
        ],
      ),

      body: SafeArea(
        child: Center(
          child:
              SingleChildScrollView(
            padding:
                const EdgeInsets.all(
              24,
            ),

            child: Container(
              padding:
                  const EdgeInsets.all(
                24,
              ),

              decoration:
                  BoxDecoration(
                color: AppTheme.card,

                borderRadius:
                    BorderRadius
                        .circular(
                  20,
                ),

                border: Border.all(
                  color: Colors.white
                      .withValues(
                    alpha: 0.05,
                  ),
                ),
              ),

              child: _isLoading
                  ? const Center(
                      child:
                          CircularProgressIndicator(
                        color:
                            AppTheme
                                .green,
                      ),
                    )
                  : Column(
                      children: [

                        const Icon(
                          Icons
                              .person_outline,
                          size: 48,
                          color:
                              AppTheme
                                  .green,
                        ),

                        const SizedBox(
                          height: 16,
                        ),

                        const Text(
                          'Dados do usuário',
                          style:
                              TextStyle(
                            fontSize:
                                24,
                            fontWeight:
                                FontWeight
                                    .bold,
                            color:
                                AppTheme
                                    .textLight,
                          ),
                        ),

                        const SizedBox(
                          height: 24,
                        ),

                        _buildInfoTile(
                          title: 'Nome',
                          value:
                              _nameController
                                  .text,
                          icon: Icons
                              .person_outline,
                          onEdit: () {

                            _editInfo(
                              title:
                                  'Nome',

                              controller:
                                  _nameController,

                              onSave:
                                  _authService
                                      .updateName,
                            );
                          },
                        ),

                        const SizedBox(
                          height: 16,
                        ),

                        _buildInfoTile(
                          title:
                              'E-mail',
                          value:
                              _emailController
                                  .text,
                          icon: Icons
                              .email_outlined,
                        ),

                        const SizedBox(
                          height: 16,
                        ),

                        _buildInfoTile(
                          title:
                              'Celular',
                          value:
                              _phoneController
                                  .text,
                          icon: Icons
                              .phone_outlined,
                          onEdit: () {

                            _editInfo(
                              title:
                                  'Celular',

                              controller:
                                  _phoneController,

                              onSave:
                                  _authService
                                      .updatePhone,
                            );
                          },
                        ),

                        const SizedBox(
                          height: 24,
                        ),

                        CustomButton(
                          text:
                              'Alterar senha',
                          onPressed:
                              _openChangePasswordModal,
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
