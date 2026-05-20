import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:progressa/core/utils/toast_utils.dart';
import 'package:progressa/data/providers/auth_provider.dart';

import 'package:progressa/core/widgets/base/base_text_field.dart';

class SecurityPage extends ConsumerStatefulWidget {
  const SecurityPage({super.key});

  @override
  ConsumerState<SecurityPage> createState() => _SecurityPageState();
}

class _SecurityPageState extends ConsumerState<SecurityPage> {
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _toggleTwoFactor(bool value) async {
    if (value) {
      // Enable 2FA (activates directly, no email needed)
      final success = await ref.read(authStateProvider.notifier).enable2fa();
      if (success) {
        ToastUtils.showSuccess('2FA activé avec succès');
        ref.read(authStateProvider.notifier).checkAuth();
      } else {
        ToastUtils.showError('Échec de l\'activation du 2FA');
      }
    } else {
      // Disable 2FA
      final success = await ref.read(authStateProvider.notifier).disable2fa();
      if (success) {
        ToastUtils.showSuccess('2FA désactivé avec succès');
        ref.read(authStateProvider.notifier).checkAuth();
      } else {
        ToastUtils.showError('Échec de la désactivation du 2FA');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(authStateProvider);
    final is2faEnabled = userAsync.value?.isTwoFactorEnabled ?? false;

    return Scaffold(
      appBar: AppBar(title: const Text('Sécurité')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _buildSectionHeader('Mot de passe'),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
              ),
            ),
            child: Column(
              children: [
                BaseTextField(
                  label: 'Mot de passe actuel',
                  controller: _currentPasswordController,
                  obscureText: true,
                ),
                const SizedBox(height: 16),
                BaseTextField(
                  label: 'Nouveau mot de passe',
                  controller: _newPasswordController,
                  obscureText: true,
                ),
                const SizedBox(height: 16),
                BaseTextField(
                  label: 'Confirmer le nouveau mot de passe',
                  controller: _confirmPasswordController,
                  obscureText: true,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'La logique de mise à jour du mot de passe n\'est pas encore implémentée',
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Mettre à jour le mot de passe'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          _buildSectionHeader('Paramètres de sécurité'),
          const SizedBox(height: 16),
          _buildCard([
            SwitchListTile(
              title: Text(
                'Activer l\'authentification à deux facteurs',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                is2faEnabled
                    ? 'Votre compte est protégé par 2FA'
                    : 'Ajoutez une couche de sécurité supplémentaire à votre compte',
                style: TextStyle(
                  color: Theme.of(context).textTheme.bodySmall?.color,
                  fontSize: 12,
                ),
              ),
              value: is2faEnabled,
              onChanged: _toggleTwoFactor,
              activeThumbColor: Theme.of(context).primaryColor,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
            ),
          ]),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.bold,
        color: Theme.of(context).textTheme.bodySmall?.color,
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _buildCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
        ),
      ),
      child: Column(children: children),
    );
  }
}
