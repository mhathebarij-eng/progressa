import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:progressa/core/utils/validators.dart';
import 'package:progressa/core/widgets/base/base_button.dart';
import 'package:progressa/core/widgets/base/base_text_field.dart';

class AuthSignupPage extends ConsumerStatefulWidget {
  const AuthSignupPage({super.key});

  @override
  ConsumerState<AuthSignupPage> createState() => _AuthSignupPageState();
}

class _AuthSignupPageState extends ConsumerState<AuthSignupPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  Future<void> _signup() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    // Placeholder for signup logic as AuthNotifier doesn't have it yet
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Échec de la connexion. Veuillez vérifier vos identifiants.',
          ),
        ), // Fallback
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('S\'inscrire')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 32),
              Text(
                'Créer un compte',
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                'Rejoignez-nous pour commencer votre voyage',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),
              BaseTextField(
                controller: _nameController,
                label: 'Nom complet',
                prefixIcon: Icons.person_outline,
                validator: (val) => Validators.minLength(val, 3, 'Nom complet'),
              ),
              const SizedBox(height: 16),
              BaseTextField(
                controller: _emailController,
                label: 'Adresse e-mail',
                prefixIcon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                validator: Validators.email,
              ),
              const SizedBox(height: 16),
              BaseTextField(
                controller: _passwordController,
                label: 'Mot de passe',
                prefixIcon: Icons.lock_outline,
                obscureText: true,
                validator: (val) =>
                    Validators.minLength(val, 8, 'Mot de passe'),
              ),
              const SizedBox(height: 32),
              BaseButton(
                text: 'S\'inscrire',
                onPressed: _signup,
                isLoading: _isLoading,
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Vous avez déjà un compte ?'),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Se connecter'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
