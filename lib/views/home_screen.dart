import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/progress_provider.dart';
import '../widgets/meal_scanner_sheet.dart';
import '../theme/app_theme.dart';
import '../widgets/dashboard/daily_metrics_row.dart';
import '../widgets/dashboard/weekly_calories_chart.dart';
import '../widgets/dashboard/weekly_steps_chart.dart';
import '../widgets/dashboard/gamification_summary.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  Future<void> _loadData() async {
    await context.read<ProgressProvider>().syncFromBackend();
  }

  Future<void> _confirmUndoMeal(int mealId, String dishName) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Anular registro'),
        content: Text(
          '¿Eliminar "$dishName"? Se restarán sus calorías y los XP ganados por esta comida.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final progress = context.read<ProgressProvider>();
    final auth = context.read<AuthProvider>();
    final ok = await progress.undoMeal(mealId);
    if (ok && mounted) {
      await auth.refreshUser();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Comida anulada y XP ajustado')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          Container(
            color: AppTheme.primaryColor,
            child: const TabBar(
              indicatorColor: AppTheme.successColor,
              indicatorWeight: 3,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white70,
              tabs: [
                Tab(text: 'Hoy'),
                Tab(text: 'Semana'),
                Tab(text: 'Progreso'),
              ],
            ),
          ),
          Expanded(
            child: Consumer2<AuthProvider, ProgressProvider>(
              builder: (context, auth, progress, _) {
                if (progress.isLoading && progress.todayStats == null) {
                  return const Center(child: CircularProgressIndicator());
                }

                final userName = auth.currentUser?.nickname?.isNotEmpty == true
                    ? auth.currentUser!.nickname!
                    : auth.currentUser?.email ?? 'Usuario';

                final consumed = progress.todayStats?.caloriesIn ?? 0;
                final target = progress.targetCaloriesIn;
                final ratio =
                    target > 0 ? (consumed / target).clamp(0.0, 1.0) : 0.0;

                return TabBarView(
                  children: [
                    // 1. Vista Hoy
                    RefreshIndicator(
                      onRefresh: _loadData,
                      child: ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          DailyMetricsRow(
                            userName: userName,
                            todayStats: progress.todayStats,
                          ),
                          const SizedBox(height: 14),

                          // Meta calórica diaria
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text(
                                        'Meta calórica diaria',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold),
                                      ),
                                      Text(
                                        '$consumed / $target kcal',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          color: AppTheme.primaryColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  LinearProgressIndicator(
                                    value: ratio,
                                    minHeight: 8,
                                    borderRadius: BorderRadius.circular(6),
                                    color: consumed > target
                                        ? Colors.orange
                                        : AppTheme.successColor,
                                    backgroundColor: Colors.grey.shade200,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    progress.scansLimit != null
                                        ? 'Escaneos IA hoy: ${progress.scansUsedToday} de ${progress.scansLimit} (Plan Free)'
                                        : 'Escaneos IA hoy: ${progress.scansUsedToday} (Plan Pro ilimitado)',
                                    style: const TextStyle(
                                        fontSize: 12, color: Colors.grey),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),

                          ElevatedButton.icon(
                            onPressed: () {
                              showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                shape: const RoundedRectangleBorder(
                                  borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(20)),
                                ),
                                builder: (_) => const MealScannerSheet(),
                              );
                            },
                            icon: const Icon(Icons.camera_alt),
                            label: const Text(
                                'Escanear plato y calcular calorías'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.successColor,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                          ),
                          const SizedBox(height: 20),

                          const Text(
                            'Comidas registradas hoy',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          if (progress.backendTodayMeals.isEmpty)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              child: Text(
                                'Aún no has registrado comidas hoy. Usa el escáner IA para empezar.',
                                style: TextStyle(color: Colors.grey),
                              ),
                            )
                          else
                            ...progress.backendTodayMeals.map((meal) {
                              final mealId = (meal['id'] as num).toInt();
                              final name =
                                  (meal['dish_name'] as String?) ?? 'Comida';
                              final cal =
                                  (meal['calories'] as num?)?.toInt() ?? 0;
                              final prot =
                                  (meal['protein_g'] as num?)?.toDouble() ?? 0;
                              final carbs =
                                  (meal['carbs_g'] as num?)?.toDouble() ?? 0;
                              final fat =
                                  (meal['fat_g'] as num?)?.toDouble() ?? 0;

                              return Card(
                                margin: const EdgeInsets.only(bottom: 8),
                                child: ListTile(
                                  leading: const CircleAvatar(
                                    backgroundColor: AppTheme.primaryColor,
                                    child: Icon(Icons.restaurant,
                                        color: Colors.white, size: 20),
                                  ),
                                  title: Text(
                                    name,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600),
                                  ),
                                  subtitle: Text(
                                    '$cal kcal • P: ${prot.toStringAsFixed(0)}g | C: ${carbs.toStringAsFixed(0)}g | G: ${fat.toStringAsFixed(0)}g',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  trailing: IconButton(
                                    icon: const Icon(Icons.delete_outline,
                                        color: Colors.redAccent),
                                    tooltip: 'Anular comida',
                                    onPressed: () =>
                                        _confirmUndoMeal(mealId, name),
                                  ),
                                ),
                              );
                            }),
                        ],
                      ),
                    ),

                    // 2. Vista Semana
                    ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        WeeklyCaloriesChart(weeklyStats: progress.weeklyStats),
                        const SizedBox(height: 16),
                        WeeklyStepsChart(weeklyStats: progress.weeklyStats),
                      ],
                    ),

                    // 3. Vista Progreso
                    ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        GamificationSummary(progressProvider: progress),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}