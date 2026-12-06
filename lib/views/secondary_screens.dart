import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/progress_provider.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Logros')),
      body: Consumer<ProgressProvider>(
        builder: (context, progressProvider, _) {
          final achievements = progressProvider.achievements;
          if (progressProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (achievements.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.emoji_events, size: 60, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('No tienes logros aún.',
                      style: TextStyle(fontSize: 18, color: Colors.grey)),
                ],
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: achievements.length,
            separatorBuilder: (_, __) => const Divider(),
            itemBuilder: (context, i) {
              final a = achievements[i];
              return ListTile(
                leading: a.achievement?.badgeImage != null
                    ? Image.network(a.achievement!.badgeImage!, height: 40)
                    : const Icon(Icons.emoji_events,
                        color: Colors.amber, size: 36),
                title: Text(a.achievement?.name ?? 'Logro',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(a.achievement?.description ?? ''),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star, color: Colors.green, size: 20),
                    const SizedBox(width: 4),
                    Text('+${a.achievement?.xpReward ?? 0} XP',
                        style: const TextStyle(color: Colors.green)),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class ChallengesScreen extends StatelessWidget {
  const ChallengesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Desafíos')),
      body: Consumer<ProgressProvider>(
        builder: (context, progressProvider, _) {
          final challenges = progressProvider.myChallenges;
          if (progressProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (challenges.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.flag, size: 60, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('No tienes desafíos activos.',
                      style: TextStyle(fontSize: 18, color: Colors.grey)),
                ],
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: challenges.length,
            separatorBuilder: (_, __) => const Divider(),
            itemBuilder: (context, i) {
              final c = challenges[i];
              return ListTile(
                leading: const Icon(Icons.flag, color: Colors.blue, size: 32),
                title: Text(c.challenge?.name ?? 'Desafío',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(c.challenge?.description ?? ''),
                trailing: Text('${c.progress}/${c.challenge?.goalValue ?? 0}',
                    style: const TextStyle(color: Colors.blue)),
              );
            },
          );
        },
      ),
    );
  }
}

class RewardsScreen extends StatelessWidget {
  const RewardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recompensas')),
      body: Consumer<ProgressProvider>(
        builder: (context, progressProvider, _) {
          final rewards = progressProvider.myRewards;
          if (progressProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (rewards.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.card_giftcard, size: 60, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('No has canjeado recompensas.',
                      style: TextStyle(fontSize: 18, color: Colors.grey)),
                ],
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: rewards.length,
            separatorBuilder: (_, __) => const Divider(),
            itemBuilder: (context, i) {
              final r = rewards[i];
              return ListTile(
                leading: r.reward?.imageUrl != null
                    ? Image.network(r.reward!.imageUrl!, height: 40)
                    : const Icon(Icons.card_giftcard,
                        color: Colors.purple, size: 36),
                title: Text(r.reward?.name ?? 'Recompensa',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(r.reward?.description ?? ''),
                trailing: Text(r.status,
                    style: const TextStyle(color: Colors.purple)),
              );
            },
          );
        },
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Perfil')),
      body: Consumer<AuthProvider>(
        builder: (context, authProvider, _) {
          final user = authProvider.currentUser;
          if (user == null) {
            return const Center(child: Text('No hay datos de usuario.'));
          }
          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              if (user.avatarUrl != null)
                Center(
                  child: CircleAvatar(
                    backgroundImage: NetworkImage(user.avatarUrl!),
                    radius: 40,
                  ),
                ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.person, color: Colors.blue),
                title: const Text('Nombre'),
                subtitle:
                    Text('${user.firstName ?? ''} ${user.lastName ?? ''}'),
              ),
              ListTile(
                leading: const Icon(Icons.account_circle, color: Colors.blue),
                title: const Text('Apodo'),
                subtitle: Text(user.nickname ?? ''),
              ),
              ListTile(
                leading: const Icon(Icons.email, color: Colors.blue),
                title: const Text('Email'),
                subtitle: Text(user.email),
              ),
              ListTile(
                leading: const Icon(Icons.monitor_weight, color: Colors.blue),
                title: const Text('Peso'),
                subtitle: Text('${user.weight?.toStringAsFixed(1) ?? ''} kg'),
              ),
              ListTile(
                leading: const Icon(Icons.height, color: Colors.blue),
                title: const Text('Altura'),
                subtitle: Text('${user.height?.toStringAsFixed(1) ?? ''} cm'),
              ),
              ListTile(
                leading: const Icon(Icons.flag, color: Colors.blue),
                title: const Text('Objetivo'),
                subtitle: Text(user.fitnessGoal ?? ''),
              ),
              ListTile(
                leading: const Icon(Icons.emoji_events, color: Colors.amber),
                title: const Text('XP'),
                subtitle: Text('${user.currentXp}'),
              ),
              ListTile(
                leading:
                    const Icon(Icons.local_fire_department, color: Colors.red),
                title: const Text('Racha actual'),
                subtitle: Text('${user.currentStreak ?? 0}'),
              ),
            ],
          );
        },
      ),
    );
  }
}
