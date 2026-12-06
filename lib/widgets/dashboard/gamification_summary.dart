import 'package:flutter/material.dart';
import '../../providers/progress_provider.dart';
import '../../models/progress_models.dart';
import '../../theme/app_theme.dart';

class GamificationSummary extends StatelessWidget {
  final ProgressProvider progressProvider;

  const GamificationSummary({super.key, required this.progressProvider});

  @override
  Widget build(BuildContext context) {
    final activeChallenges = progressProvider.getActiveChallenges();
    final currentXp = progressProvider.currentXp;
    final weeklyXp = progressProvider.getWeeklyXpEarned();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          elevation: 4,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          color: AppTheme.cardColor,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Experiencia (XP)',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: AppTheme.primaryTextColor,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildXpStat('XP Total', '$currentXp', Icons.star),
                    _buildXpStat(
                        'XP Esta Semana', '$weeklyXp', Icons.trending_up),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          elevation: 4,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          color: AppTheme.cardColor,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Desafíos Activos',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: AppTheme.primaryTextColor,
                  ),
                ),
                const SizedBox(height: 8),
                if (activeChallenges.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text(
                      'No tienes desafíos activos en este momento.',
                      style: TextStyle(color: AppTheme.secondaryTextColor),
                      textAlign: TextAlign.center,
                    ),
                  )
                else
                  ...activeChallenges.map(_buildChallengeItem),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildXpStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: AppTheme.successColor, size: 32),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppTheme.primaryColor,
          ),
        ),
        Text(
          label,
          style:
              const TextStyle(fontSize: 12, color: AppTheme.secondaryTextColor),
        ),
      ],
    );
  }

  Widget _buildChallengeItem(UserChallengeDto challenge) {
    final info = challenge.challenge;
    if (info == null) return const SizedBox.shrink();

    final progress = progressProvider.getChallengeProgress(challenge);
    final percentage = (progress * 100).toInt();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            info.name,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          const SizedBox(height: 4),
          Text(
            '${challenge.progress} / ${info.goalValue} ${info.goalType}',
            style: const TextStyle(
                fontSize: 12, color: AppTheme.secondaryTextColor),
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.grey[300],
            valueColor:
                const AlwaysStoppedAnimation<Color>(AppTheme.successColor),
          ),
          const SizedBox(height: 4),
          Text(
            '$percentage% completado',
            style: const TextStyle(
                fontSize: 12, color: AppTheme.secondaryTextColor),
          ),
        ],
      ),
    );
  }
}
