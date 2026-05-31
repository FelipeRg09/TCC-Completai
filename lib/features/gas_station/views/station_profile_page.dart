import 'package:flutter/material.dart';

import '../../../app/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../services/gas_station_service.dart';

class StationProfilePage extends StatefulWidget {
  const StationProfilePage({super.key});

  @override
  State<StationProfilePage> createState() =>
      _StationProfilePageState();
}

class _StationProfilePageState
    extends State<StationProfilePage> {

  final GasStationService _gasStationService =
      GasStationService();

  final TextEditingController _stationNameController =
      TextEditingController();

  final TextEditingController _cnpjController =
      TextEditingController();

  final TextEditingController _phoneController =
      TextEditingController();

  final TextEditingController _emailController =
      TextEditingController();

  final TextEditingController _addressController =
      TextEditingController();

  final TextEditingController _districtController =
      TextEditingController();

  final TextEditingController _cityController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadStationData();
  }

  Future<void> _loadStationData() async {

    final data =
        await _gasStationService
            .getCurrentStationData();

    if (data != null) {

      _stationNameController.text =
          data['name'] ?? '';

      _cnpjController.text =
          data['cnpj'] ?? '';

      _phoneController.text =
          data['phone'] ?? '';

      _emailController.text =
          data['email'] ?? '';

      _addressController.text =
          data['address'] ?? '';

      _districtController.text =
          data['neighborhood'] ?? '';

      _cityController.text =
          data['city'] ?? '';
    }

    if (mounted) {
      setState(() {});
    }
  }

  void _showMessage(String message) {

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _editField({
    required String title,
    required String field,
    required TextEditingController controller,
  }) async {

    final TextEditingController tempController =
        TextEditingController(
      text: controller.text,
    );

    await showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          backgroundColor: AppTheme.card,

          title: Text(
            'Alterar $title',
            style: const TextStyle(
              color: AppTheme.textLight,
            ),
          ),

          content: TextField(
            controller: tempController,

            style: const TextStyle(
              color: AppTheme.textLight,
            ),

            decoration: InputDecoration(
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(
                  color: Colors.white.withValues(
                    alpha: 0.1,
                  ),
                ),
              ),

              focusedBorder:
                  const OutlineInputBorder(
                borderSide: BorderSide(
                  color: AppTheme.green,
                ),
              ),
            ),
          ),

          actions: [

            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },

              child: const Text(
                'Cancelar',
                style: TextStyle(
                  color: Colors.white70,
                ),
              ),
            ),

            TextButton(
              onPressed: () async {

                await _gasStationService
                    .updateStationField(
                  field: field,
                  value: tempController.text,
                );

                setState(() {
                  controller.text =
                      tempController.text;
                });

                Navigator.pop(context);

                _showMessage(
                  '$title atualizado com sucesso!',
                );
              },

              child: const Text(
                'Salvar',
                style: TextStyle(
                  color: AppTheme.green,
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
      backgroundColor: AppTheme.card,
      isScrollControlled: true,

      builder: (_) {
        return Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom:
                MediaQuery.of(context)
                        .viewInsets
                        .bottom +
                    24,
          ),

          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,

              children: [

                const Text(
                  'Alterar senha',
                  style: TextStyle(
                    color: AppTheme.textLight,
                    fontSize: 22,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 24),

                CustomTextField(
                  label: 'Senha atual',
                  hint: '********',
                  icon: Icons.lock_outline,
                  controller:
                      oldPasswordController,
                  obscureText: true,
                ),

                const SizedBox(height: 16),

                CustomTextField(
                  label: 'Nova senha',
                  hint: '********',
                  icon: Icons.lock_outline,
                  controller:
                      newPasswordController,
                  obscureText: true,
                ),

                const SizedBox(height: 16),

                CustomTextField(
                  label:
                      'Confirmar nova senha',
                  hint: '********',
                  icon: Icons.lock_outline,
                  controller:
                      confirmPasswordController,
                  obscureText: true,
                ),

                const SizedBox(height: 24),

                CustomButton(
                  text: 'Salvar nova senha',

                  onPressed: () async {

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

                      await _gasStationService
                          .updatePassword(
                        oldPassword:
                            oldPasswordController.text,
                        newPassword:
                            newPasswordController.text,
                      );

                      Navigator.pop(context);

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
    bool editable = false,
    VoidCallback? onEdit,
  }) {

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 18,
      ),

      decoration: BoxDecoration(
        color: AppTheme.background,
        borderRadius:
            BorderRadius.circular(16),

        border: Border.all(
          color: Colors.white.withValues(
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
                  CrossAxisAlignment.start,

              children: [

                Text(
                  title,
                  style: TextStyle(
                    color: Colors.white
                        .withValues(alpha: 0.6),
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  value,
                  style: const TextStyle(
                    color: AppTheme.textLight,
                    fontSize: 16,
                    fontWeight:
                        FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          if (editable)
            IconButton(
              onPressed: onEdit,
              icon: const Icon(
                Icons.edit,
                color: AppTheme.green,
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: AppTheme.background,

      appBar: AppBar(
        backgroundColor:
            AppTheme.background,

        elevation: 0,

        centerTitle: true,

        title: const Text(
          'Perfil do posto',
          style: TextStyle(
            color: AppTheme.textLight,
            fontWeight: FontWeight.bold,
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
                    Icons.local_gas_station,
                    size: 48,
                    color: AppTheme.green,
                  ),

                  const SizedBox(height: 16),

                  const Text(
                    'Dados do posto',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight:
                          FontWeight.bold,
                      color:
                          AppTheme.textLight,
                    ),
                  ),

                  const SizedBox(height: 24),

                  _buildInfoTile(
                    title: 'Nome do posto',
                    value:
                        _stationNameController.text,
                    icon:
                        Icons.local_gas_station,
                    editable: true,
                    onEdit: () {
                      _editField(
                        title: 'Nome do posto',
                        field: 'name',
                        controller:
                            _stationNameController,
                      );
                    },
                  ),

                  const SizedBox(height: 16),

                  _buildInfoTile(
                    title: 'CNPJ',
                    value: _cnpjController.text,
                    icon:
                        Icons.badge_outlined,
                  ),

                  const SizedBox(height: 16),

                  _buildInfoTile(
                    title: 'Telefone',
                    value:
                        _phoneController.text,
                    icon:
                        Icons.phone_outlined,
                    editable: true,
                    onEdit: () {
                      _editField(
                        title: 'Telefone',
                        field: 'phone',
                        controller:
                            _phoneController,
                      );
                    },
                  ),

                  const SizedBox(height: 16),

                  _buildInfoTile(
                    title:
                        'E-mail administrativo',
                    value:
                        _emailController.text,
                    icon:
                        Icons.email_outlined,
                  ),

                  const SizedBox(height: 16),

                  _buildInfoTile(
                    title: 'Endereço',
                    value:
                        _addressController.text,
                    icon: Icons.map_outlined,
                    editable: true,
                    onEdit: () {
                      _editField(
                        title: 'Endereço',
                        field: 'address',
                        controller:
                            _addressController,
                      );
                    },
                  ),

                  const SizedBox(height: 16),

                  _buildInfoTile(
                    title: 'Bairro',
                    value:
                        _districtController.text,
                    icon:
                        Icons.location_city,
                    editable: true,
                    onEdit: () {
                      _editField(
                        title: 'Bairro',
                        field: 'neighborhood',
                        controller:
                            _districtController,
                      );
                    },
                  ),

                  const SizedBox(height: 16),

                  _buildInfoTile(
                    title: 'Cidade',
                    value: _cityController.text,
                    icon:
                        Icons.location_on_outlined,
                    editable: true,
                    onEdit: () {
                      _editField(
                        title: 'Cidade',
                        field: 'city',
                        controller:
                            _cityController,
                      );
                    },
                  ),

                  const SizedBox(height: 24),

                  CustomButton(
                    text: 'Alterar senha',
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
