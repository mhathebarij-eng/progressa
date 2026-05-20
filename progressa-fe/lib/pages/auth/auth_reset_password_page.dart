import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:progressa/core/utils/toast_utils.dart';
import 'package:progressa/data/providers/auth_provider.dart';
import 'package:progressa/core/widgets/base/base_text_field.dart';

class AuthResetPasswordPage extends ConsumerStatefulWidget {
  final String email;

  const AuthResetPasswordPage({super.key, required this.email});

  @override
  ConsumerState<AuthResetPasswordPage> createState() =>
      _AuthResetPasswordPageState();
}

class _AuthResetPasswordPageState extends ConsumerState<AuthResetPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _emailController;
  final _codeController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.email);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _codeController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleReset() async {
    if (!_formKey.currentState!.validate()) return;

    if (_passwordController.text != _confirmPasswordController.text) {
      ToastUtils.showError('Les mots de passe ne correspondent pas');
      return;
    }

    setState(() => _isLoading = true);
    final success = await ref
        .read(authStateProvider.notifier)
        .resetPassword(
          _emailController.text.trim(),
          _codeController.text.trim(),
          _passwordController.text.trim(),
        );

    if (mounted) {
      setState(() => _isLoading = false);
      if (success) {
        ToastUtils.showSuccess('Mot de passe réinitialisé avec succès');
        Navigator.of(context).popUntil((route) => route.isFirst);
      } else {
        ToastUtils.showError('Échec de la réinitialisation, vérifiez le code');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Confirmer la réinitialisation')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BaseTextField(
                controller: _emailController,
                label: 'Adresse e-mail',
                validator: (val) => val!.isEmpty ? 'Ce champ est requis' : null,
              ),
              const SizedBox(height: 16),
              BaseTextField(
                controller: _codeController,
                label: 'Code de vérification',
                validator: (val) => val!.isEmpty ? 'Ce champ est requis' : null,
              ),
              const SizedBox(height: 16),
              BaseTextField(
                controller: _passwordController,
                label: 'Nouveau mot de passe',
                obscureText: true,
                validator: (val) => val!.isEmpty ? 'Ce champ est requis' : null,
              ),
              const SizedBox(height: 16),
              BaseTextField(
                controller: _confirmPasswordController,
                label: 'Confirmer le nouveau mot de passe',
                obscureText: true,
                validator: (val) {
                  if (val!.isEmpty) {
                    return 'Ce champ est requis';
                  }
                  if (val != _passwordController.text) {
                    return 'Les mots de passe ne correspondent pas';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _isLoading ? null : _handleReset,
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Réinitialiser le mot de passe'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
