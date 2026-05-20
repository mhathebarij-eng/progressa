import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:progressa/data/providers/auth_provider.dart';

class NotificationSettingsPage extends ConsumerStatefulWidget {
  const NotificationSettingsPage({super.key});

  @override
  ConsumerState<NotificationSettingsPage> createState() =>
      _NotificationSettingsPageState();
}

class _NotificationSettingsPageState
    extends ConsumerState<NotificationSettingsPage> {
  bool _pushEnabled = true;
  bool _emailEnabled = false;
  bool _quietHours = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    // Ideally, we fetch this from the API or checking the auth user state
    // For now, let's try to fetch if we have it in the user model
    final user = ref.read(authStateProvider).value;
    if (user != null && user.preferences != null) {
      final prefs = user.preferences!['notifications'];
      if (prefs != null) {
        setState(() {
          _pushEnabled = prefs['push'] ?? true;
          _emailEnabled = prefs['email'] ?? false;
          _quietHours = prefs['quiet_hours'] ?? false;
        });
      }
    }
  }

  Future<void> _updatePreferences() async {
    setState(() => _isLoading = true);
    try {
      final notifier = ref.read(authStateProvider.notifier);
      await notifier.authRepository.apiClient.dio.post(
        '/user/preferences',
        data: {
          'notifications': {
            'push': _pushEnabled,
            'email': _emailEnabled,
            'quiet_hours': _quietHours,
          },
        },
      );
      // Refresh user to get updated preferences
      await notifier.checkAuth();
    } catch (e) {
      // Error is handled by global interceptor
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _onSettingChanged(String key, bool value) {
    setState(() {
      if (key == 'push') _pushEnabled = value;
      if (key == 'email') _emailEnabled = value;
      if (key == 'quiet_hours') _quietHours = value;
    });
    _updatePreferences();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (_isLoading)
            const Padding(
              padding: EdgeInsetsDirectional.only(end: 16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _buildSectionHeader('alert_methods'),
          const SizedBox(height: 16),
          _buildCard([
            _buildSwitchTile(
              'Notifications push',
              'Recevoir des alertes sur votre appareil',
              _pushEnabled,
              (val) => _onSettingChanged('push', val),
            ),
            _buildDivider(),
            _buildSwitchTile(
              'Notifications par email',
              'Recevoir des résumés quotidiens',
              _emailEnabled,
              (val) => _onSettingChanged('email', val),
            ),
          ]),
          const SizedBox(height: 32),
          _buildSectionHeader('preferences'),
          const SizedBox(height: 16),
          _buildCard([
            _buildSwitchTile(
              'Heures calmes',
              'Mettre les notifications en sourdine la nuit',
              _quietHours,
              (val) => _onSettingChanged('quiet_hours', val),
            ),
          ]),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String key) {
    return Text(
      _getSectionHeaderTitle(key),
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

  Widget _buildSwitchTile(
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return SwitchListTile(
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          color: Theme.of(context).textTheme.bodySmall?.color,
          fontSize: 12,
        ),
      ),
      value: value,
      onChanged: onChanged,
      activeThumbColor: Theme.of(context).primaryColor,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    );
  }

  Widget _buildDivider() {
    return Divider(
      height: 1,
      indent: 16,
      endIndent: 16,
      color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
    );
  }

  String _getSectionHeaderTitle(String key) {
    final Map<String, String> headers = {
      'alert_methods': 'Méthodes d\'alerte',
      'preferences': 'Préférences',
    };
    return headers[key] ?? key;
  }
}
