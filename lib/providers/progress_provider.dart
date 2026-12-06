import 'package:flutter/foundation.dart';
import '../models/progress_models.dart';
import '../models/meal_analysis_model.dart';
import '../services/api_service_gymbrot.dart';

class ProgressProvider with ChangeNotifier {
  final List<XpTransactionDto> _xpHistory = [];
  int _currentXp = 0;
  int _currentLevel = 1;
  int _targetCaloriesIn = 2000;
  int _scansUsedToday = 0;
  int? _scansLimit = 2;
  String _planTier = 'free';

  List<JsonMap> _backendTodayMeals = [];
  final List<UserAchievementDto> _achievements = [];
  final List<AchievementDto> _availableAchievements = [];
  final List<ChallengeDto> _challenges = [];
  final List<UserChallengeDto> _myChallenges = [];
  final List<RewardDto> _rewards = [];
  final List<UserRewardDto> _myRewards = [];
  DailyStatDto? _todayStats;
  final List<DailyStatDto> _weeklyStats = [];
  final List<MealAnalysis> _todayMeals = [];

  bool _isLoading = false;
  String? _errorMessage;

  List<XpTransactionDto> get xpHistory => _xpHistory;
  int get currentXp => _currentXp;
  int get currentLevel => _currentLevel;
  int get targetCaloriesIn => _targetCaloriesIn;
  int get scansUsedToday => _scansUsedToday;
  int? get scansLimit => _scansLimit;
  String get planTier => _planTier;
  List<JsonMap> get backendTodayMeals => _backendTodayMeals;

  List<UserAchievementDto> get achievements => _achievements;
  List<AchievementDto> get availableAchievements => _availableAchievements;
  List<ChallengeDto> get challenges => _challenges;
  List<UserChallengeDto> get myChallenges => _myChallenges;
  List<RewardDto> get rewards => _rewards;
  List<UserRewardDto> get myRewards => _myRewards;
  DailyStatDto? get todayStats => _todayStats;
  List<DailyStatDto> get weeklyStats => _weeklyStats;
  List<MealAnalysis> get todayMeals => _todayMeals;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _errorMessage = error;
    notifyListeners();
  }

  Future<void> syncFromBackend() async {
    _setLoading(true);
    _setError(null);

    try {
      final dash = await ApiServiceGymbrot.getTodayDashboard();

      final userMap = dash['user'] as JsonMap? ?? {};
      final goalsMap = dash['goals'] as JsonMap? ?? {};
      final todayMap = dash['today'] as JsonMap? ?? {};
      final rawMeals = dash['meals'] as List<dynamic>? ?? [];

      _currentXp = (userMap['total_xp'] as num?)?.toInt() ?? 0;
      _currentLevel = (userMap['current_level'] as num?)?.toInt() ?? 1;
      _planTier = (userMap['plan_tier'] as String?) ?? 'free';

      _targetCaloriesIn =
          (goalsMap['target_calories_in'] as num?)?.toInt() ?? 2000;

      final caloriesIn = (todayMap['calories_in'] as num?)?.toInt() ?? 0;
      final caloriesOut = (todayMap['calories_out'] as num?)?.toInt() ?? 0;
      final steps = (todayMap['steps'] as num?)?.toInt() ?? 0;
      final xpEarnedToday = (todayMap['xp_earned'] as num?)?.toInt() ?? 0;

      _scansUsedToday = (todayMap['scans_used'] as num?)?.toInt() ?? 0;
      _scansLimit = (todayMap['scans_limit'] as num?)?.toInt();

      _backendTodayMeals =
          rawMeals.map((e) => JsonMap.from(e as Map)).toList();

      _todayStats = DailyStatDto(
        statId: 1,
        userId: 1,
        statDate: DateTime.now(),
        caloriesIn: caloriesIn,
        caloriesOut: caloriesOut,
        steps: steps,
        routinesCompleted: 0,
        xpEarned: xpEarnedToday,
      );

      final today = DateTime.now();
      final idx = _weeklyStats.indexWhere((s) =>
          s.statDate.year == today.year &&
          s.statDate.month == today.month &&
          s.statDate.day == today.day);

      if (idx != -1) {
        _weeklyStats[idx] = _todayStats!;
      } else {
        _weeklyStats.add(_todayStats!);
      }
    } catch (e) {
      _setError(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> undoMeal(int mealId) async {
    try {
      await ApiServiceGymbrot.undoMeal(mealId);
      await syncFromBackend();
      return true;
    } catch (e) {
      _setError(e.toString().replaceFirst('Exception: ', ''));
      return false;
    }
  }

  Future<void> loadTodayStats() async => syncFromBackend();
  Future<void> loadCurrentXp() async => syncFromBackend();
  Future<void> loadWeeklyStats() async {}
  Future<void> loadXpHistory() async {}
  Future<void> loadAchievements() async {}
  Future<void> loadAvailableAchievements() async {}
  Future<void> loadChallenges() async {}
  Future<void> loadMyChallenges() async {}
  Future<void> loadRewards() async {}
  Future<void> loadMyRewards() async {}

  Future<bool> unlockAchievement(int achievementId) async => false;
  Future<bool> joinChallenge(int challengeId) async => false;
  Future<bool> updateChallengeProgress(int challengeId, int progress) async =>
      false;
  Future<bool> redeemReward(int rewardId) async => false;
  Future<bool> updateDailyStats(DailyStatDto stats) async {
    _todayStats = stats;
    notifyListeners();
    return true;
  }

  void registerScannedMeal(MealAnalysis meal, {int xpReward = 30}) {
    _todayMeals.insert(0, meal);
    notifyListeners();
  }

  void clearError() => _setError(null);

  List<UserChallengeDto> getActiveChallenges() =>
      _myChallenges.where((c) => c.completedAt == null).toList();

  List<UserChallengeDto> getCompletedChallenges() =>
      _myChallenges.where((c) => c.completedAt != null).toList();

  List<UserRewardDto> getRedeemedRewards() =>
      _myRewards.where((r) => r.status == 'redeemed').toList();

  List<UserRewardDto> getPendingRewards() =>
      _myRewards.where((r) => r.status == 'pending').toList();

  double getChallengeProgress(UserChallengeDto challenge) {
    if (challenge.challenge == null) return 0.0;
    return (challenge.progress / challenge.challenge!.goalValue)
        .clamp(0.0, 1.0);
  }

  int getWeeklyCaloriesBurned() =>
      _weeklyStats.fold(0, (sum, stat) => sum + stat.caloriesOut);

  int getWeeklyCaloriesConsumed() =>
      _weeklyStats.fold(0, (sum, stat) => sum + stat.caloriesIn);

  int getWeeklySteps() =>
      _weeklyStats.fold(0, (sum, stat) => sum + stat.steps);

  int getWeeklyXpEarned() =>
      _weeklyStats.fold(0, (sum, stat) => sum + (stat.xpEarned ?? 0));
}

extension UserChallengeDtoExtension on UserChallengeDto {
  UserChallengeDto copyWith({
    int? userId,
    int? challengeId,
    int? progress,
    DateTime? completedAt,
    ChallengeDto? challenge,
  }) {
    return UserChallengeDto(
      userId: userId ?? this.userId,
      challengeId: challengeId ?? this.challengeId,
      progress: progress ?? this.progress,
      completedAt: completedAt ?? this.completedAt,
      challenge: challenge ?? this.challenge,
    );
  }
}