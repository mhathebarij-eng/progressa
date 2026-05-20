import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:progressa/data/providers/auth_provider.dart';
import 'package:progressa/pages/home/home_page.dart';
import 'package:progressa/pages/message/message_inbox_page.dart';
import 'package:progressa/pages/notification/notification_list_page.dart';
import 'package:progressa/pages/management/management_page.dart';

import 'package:progressa/pages/profile/profile_page.dart';

class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authStateProvider).value;
    final role = user?.role ?? 'student';

    final navItems = _getNavItems(role);
    final pages = _getPages(role);

    return Scaffold(
      body: pages[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          border: Border(
            top: BorderSide(color: Theme.of(context).dividerColor, width: 1),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex >= navItems.length ? 0 : _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          backgroundColor: Theme.of(context).cardColor,
          selectedItemColor: Theme.of(context).colorScheme.primary,
          unselectedItemColor: Theme.of(
            context,
          ).colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          items: navItems,
        ),
      ),
    );
  }

  List<BottomNavigationBarItem> _getNavItems(String role) {
    List<BottomNavigationBarItem> items = [
      BottomNavigationBarItem(
        icon: const Icon(Icons.dashboard_outlined),
        activeIcon: const Icon(Icons.dashboard),
        label: 'Accueil',
      ),
    ];

    if (role == 'admin') {
      items.add(
        BottomNavigationBarItem(
          icon: const Icon(Icons.admin_panel_settings_outlined),
          activeIcon: const Icon(Icons.admin_panel_settings),
          label: 'Administration',
        ),
      );
    }

    if (role != 'student') {
      items.add(
        BottomNavigationBarItem(
          icon: const Icon(Icons.message_outlined),
          activeIcon: const Icon(Icons.message),
          label: 'Messages',
        ),
      );
    }

    items.addAll([
      BottomNavigationBarItem(
        icon: const Icon(Icons.notifications_outlined),
        activeIcon: const Icon(Icons.notifications),
        label: 'Alertes',
      ),
      BottomNavigationBarItem(
        icon: const Icon(Icons.person_outline),
        activeIcon: const Icon(Icons.person),
        label: 'Profil',
      ),
    ]);

    return items;
  }

  List<Widget> _getPages(String role) {
    List<Widget> pages = [const HomePage()];

    if (role == 'admin') {
      pages.add(const ManagementPage());
    }

    if (role != 'student') {
      pages.add(const MessageInboxPage());
    }

    pages.addAll([const NotificationListPage(), const ProfilePage()]);

    return pages;
  }
}
