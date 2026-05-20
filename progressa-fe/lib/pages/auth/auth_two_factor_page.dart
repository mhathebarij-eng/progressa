import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:progressa/core/utils/toast_utils.dart';
import 'package:progressa/data/providers/auth_provider.dart';
import 'package:progressa/pages/dashboard/dashboard_page.dart';
import 'package:progressa/core/widgets/base/base_text_field.dart';

class AuthTwoFactorPage extends ConsumerStatefulWidget {
  final String email;

  const AuthTwoFactorPage({super.key, required this.email});

  @override
  ConsumerState<AuthTwoFactorPage> createState() => _AuthTwoFactorPageState();
}

class _AuthTwoFactorPageState extends ConsumerState<AuthTwoFactorPage> {
  final _codeController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _handleVerify() async {
    if (_codeController.text.length != 6) {
      ToastUtils.showError('Veuillez entrer un code valide à 6 chiffres.');
      return;
    }

    setState(() => _isLoading = true);
    final success = await ref
        .read(authStateProvider.notifier)
        .verify2fa(widget.email, _codeController.text.trim());

    if (mounted) {
      setState(() => _isLoading = false);
      if (success) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const DashboardPage()),
        );
      } else {
        ToastUtils.showError('Code incorrect. Veuillez réessayer.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Vérification à deux facteurs')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const Text(
              'Entrez le code à 6 chiffres de votre application d\'authentification',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 32),
            BaseTextField(
              controller: _codeController,
              keyboardType: TextInputType.number,
              label: 'Code de vérification',
              prefixIcon: Icons.lock_outline,
              maxLength: 6,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _handleVerify,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Vérifier'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
