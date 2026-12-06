import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../models/progress_models.dart';
import '../../theme/app_theme.dart';

class WeeklyCaloriesChart extends StatelessWidget {
  final List<DailyStatDto> weeklyStats;

  const WeeklyCaloriesChart({super.key, required this.weeklyStats});

  @override
  Widget build(BuildContext context) {
    final consumed = <FlSpot>[];
    final burned = <FlSpot>[];

    for (int i = 0; i < weeklyStats.length; i++) {
      consumed.add(FlSpot(i.toDouble(), weeklyStats[i].caloriesIn.toDouble()));
      burned.add(FlSpot(i.toDouble(), weeklyStats[i].caloriesOut.toDouble()));
    }

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      color: AppTheme.cardColor,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Resumen Semanal de Calorías',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: AppTheme.primaryTextColor,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Calorías consumidas vs. quemadas esta semana.',
              style: TextStyle(color: AppTheme.secondaryTextColor),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: true),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          const days = [
                            'Lun',
                            'Mar',
                            'Mié',
                            'Jue',
                            'Vie',
                            'Sáb',
                            'Dom'
                          ];
                          final idx = value.toInt();
                          if (idx >= 0 && idx < days.length) {
                            return Text(days[idx]);
                          }
                          return const Text('');
                        },
                      ),
                    ),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: consumed,
                      isCurved: true,
                      color: Colors.blue,
                      barWidth: 3,
                      belowBarData: BarAreaData(show: false),
                    ),
                    LineChartBarData(
                      spots: burned,
                      isCurved: true,
                      color: Colors.green,
                      barWidth: 3,
                      belowBarData: BarAreaData(show: false),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildLegend(Colors.blue, 'Consumidas'),
                const SizedBox(width: 16),
                _buildLegend(Colors.green, 'Quemadas'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegend(Color color, String text) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(text, style: const TextStyle(color: AppTheme.primaryTextColor)),
      ],
    );
  }
}
