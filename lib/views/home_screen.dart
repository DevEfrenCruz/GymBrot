import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/progress_provider.dart';
import '../providers/routine_provider.dart';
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
    final progress = context.read<ProgressProvider>();
    final routines = context.read<RoutineProvider>();
    await Future.wait([
      progress.loadTodayStats(),
      progress.loadWeeklyStats(),
      progress.loadCurrentXp(),
      progress.loadMyChallenges(),
      routines.loadMyRoutines(),
    ]);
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
                if (progress.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                final userName = auth.currentUser?.nickname?.isNotEmpty == true
                    ? auth.currentUser!.nickname!
                    : auth.currentUser?.email ?? 'Usuario';

                return TabBarView(
                  children: [
                    // 1. Vista Hoy (Métricas + Acceso a Gemini Vision)
                    RefreshIndicator(
                      onRefresh: _loadData,
                      child: ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          DailyMetricsRow(
                            userName: userName,
                            todayStats: progress.todayStats,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: () {
                              // TODO: Abrir modal/pantalla de escáner de comida con Gemini
                            },
                            icon: const Icon(Icons.camera_alt),
                            label: const Text('Escanear plato y calcular calorías'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.successColor,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // 2. Vista Semana (Gráficas fl_chart)
                    ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        WeeklyCaloriesChart(weeklyStats: progress.weeklyStats),
                        const SizedBox(height: 16),
                        WeeklyStepsChart(weeklyStats: progress.weeklyStats),
                      ],
                    ),

                    // 3. Vista Progreso (XP + Desafíos)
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