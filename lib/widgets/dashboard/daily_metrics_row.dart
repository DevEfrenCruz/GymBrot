import 'package:flutter/material.dart';
import '../../models/progress_models.dart';
import '../../theme/app_theme.dart';

class DailyMetricsRow extends StatelessWidget {
  final String userName;
  final DailyStatDto? todayStats;

  const DailyMetricsRow({
    super.key,
    required this.userName,
    required this.todayStats,
  });

  @override
  Widget build(BuildContext context) {
    final caloriesIn = todayStats?.caloriesIn ?? 0;
    final caloriesOut = todayStats?.caloriesOut ?? 0;
    final steps = todayStats?.steps ?? 0;
    final routinesCompleted = todayStats?.routinesCompleted ?? 0;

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
                Text(
                  '¡Bienvenido de nuevo, $userName!',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Aquí está tu resumen de progreso y los consejos de hoy.',
                  style: TextStyle(color: AppTheme.secondaryTextColor),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildCard(
                'Calorías Consumidas',
                '$caloriesIn kcal',
                'Meta: 2200 kcal',
                Icons.local_fire_department,
                Colors.orange,
              ),
              const SizedBox(width: 10),
              _buildCard(
                'Calorías Quemadas',
                '$caloriesOut kcal',
                'Meta: 500 kcal',
                Icons.fitness_center,
                Colors.green,
              ),
              const SizedBox(width: 10),
              _buildCard(
                'Pasos Hoy',
                '$steps',
                'Meta: 10000 pasos',
                Icons.directions_walk,
                Colors.blue,
              ),
              const SizedBox(width: 10),
              _buildCard(
                'Rutinas Completadas',
                '$routinesCompleted',
                'Meta: 1 rutina',
                Icons.check_circle,
                Colors.purple,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCard(String title, String value, String subtitle, IconData icon,
      Color iconColor) {
    return SizedBox(
      width: 170,
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        color: AppTheme.cardColor,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                    fontSize: 14, color: AppTheme.secondaryTextColor),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(icon, color: iconColor),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      value,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryTextColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                style: const TextStyle(
                    fontSize: 12, color: AppTheme.secondaryTextColor),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
