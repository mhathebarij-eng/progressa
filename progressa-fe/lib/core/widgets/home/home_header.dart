import 'package:flutter/material.dart';
import 'package:progressa/data/models/user_model.dart';

class HomeHeader extends StatelessWidget {
  final UserModel? user;
  final bool isParent;

  const HomeHeader({super.key, required this.user, required this.isParent});

  @override
  Widget build(BuildContext context) {
    final userName = user?.name;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Bonjour, ${userName is Map ? (userName['fr'] ?? userName.values.firstOrNull ?? '') : (userName ?? 'Utilisateur').toString().split(" ").first}!',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              Text(
                isParent
                    ? 'Tableau de bord de vos enfants'
                    : 'Bienvenue sur votre tableau de bord',
                style: TextStyle(
                  color: Theme.of(context).textTheme.bodyMedium?.color,
                ),
              ),
            ],
          ),
        ),
        CircleAvatar(
          backgroundColor: Theme.of(context).primaryColor,
          child: const Icon(Icons.person, color: Colors.white),
        ),
      ],
    );
  }
}
