import 'package:flutter/material.dart';

import '../../../../app/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../models/gas_station_model.dart';
import '../viewmodels/register_station_viewmodel.dart';

class RegisterStationStepTwoPage extends StatefulWidget {

  final String name;
  final String cnpj;
  final String phone;
  final String email;
  final String password;

  const RegisterStationStepTwoPage({
    super.key,
    required this.name,
    required this.cnpj,
    required this.phone,
    required this.email,
    required this.password,
  });

  @override
  State<RegisterStationStepTwoPage> createState() =>
      _RegisterStationStepTwoPageState();
}

class _RegisterStationStepTwoPageState
    extends State<RegisterStationStepTwoPage> {

  final RegisterStationViewModel _viewModel =
      RegisterStationViewModel();

  final TextEditingController _addressController =
      TextEditingController();

  final TextEditingController _neighborhoodController =
      TextEditingController();

  final TextEditingController _cityController =
      TextEditingController();

  bool _isLoading = false;

  Future<void> _finishRegister() async {

    final errorMessage = _viewModel.validateStepTwo(
      address: _addressController.text,
      neighborhood: _neighborhoodController.text,
      city: _cityController.text,
    );

    if (errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage)),
      );
      return;
    }

    try {

      setState(() {
        _isLoading = true;
      });

      final station = GasStationModel(
        name: widget.name,
        cnpj: widget.cnpj,
        phone: widget.phone,
        email: widget.email,
        password: widget.password,
        address: _addressController.text.trim(),
        neighborhood: _neighborhoodController.text.trim(),
        city: _cityController.text.trim(),
      );

      await _viewModel.registerStation(station);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Posto cadastrado com sucesso!',
          ),
        ),
      );

      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.login,
        (route) => false,
      );

    } catch (e) {

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao cadastrar posto: $e'),
        ),
      );

    } finally {

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _addressController.dispose();
    _neighborhoodController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,

      appBar: AppBar(
        title: const Text('Endereço do Posto'),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),

          child: Column(
            children: [

              const Icon(
                Icons.location_on_outlined,
                size: 52,
                color: AppTheme.green,
              ),

              const SizedBox(height: 16),

              const Text(
                'Localização',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textLight,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Informe o endereço do posto.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppTheme.textMuted,
                ),
              ),

              const SizedBox(height: 32),

              CustomTextField(
                label: 'Endereço',
                hint: 'Ex: Avenida Brasil, 1000',
                icon: Icons.map_outlined,
                controller: _addressController,
              ),

              const SizedBox(height: 16),

              CustomTextField(
                label: 'Bairro',
                hint: 'Ex: Centro',
                icon: Icons.location_city_outlined,
                controller: _neighborhoodController,
              ),

              const SizedBox(height: 16),

              CustomTextField(
                label: 'Cidade',
                hint: 'Ex: Bebedouro',
                icon: Icons.place_outlined,
                controller: _cityController,
              ),

              const SizedBox(height: 28),

              CustomButton(
                text: 'Finalizar Cadastro',
                isLoading: _isLoading,
                onPressed: _finishRegister,
              ),
            ],
          ),
        ),
      ),
    );
  }
}