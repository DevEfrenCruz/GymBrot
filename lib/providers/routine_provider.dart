import 'package:flutter/foundation.dart';
import '../models/routine_models.dart';

class RoutineProvider with ChangeNotifier {
  final List<RoutineDto> _routines = [];
  final List<ExerciseDto> _exercises = [];
  final List<UserRoutineDto> _myRoutines = [];
  RoutineDto? _selectedRoutine;
  UserRoutineDto? _currentUserRoutine;
  bool _isLoading = false;
  String? _errorMessage;

  List<RoutineDto> get routines => _routines;
  List<ExerciseDto> get exercises => _exercises;
  List<UserRoutineDto> get myRoutines => _myRoutines;
  RoutineDto? get selectedRoutine => _selectedRoutine;
  UserRoutineDto? get currentUserRoutine => _currentUserRoutine;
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

  Future<void> loadRoutines({RoutineLevel? level}) async {
    _setLoading(true);
    _setError(null);
    _setLoading(false);
  }

  Future<void> loadRoutine(int id) async {
    _setLoading(true);
    _setError(null);
    final match = _routines.where((r) => r.routineId == id).toList();
    if (match.isNotEmpty) {
      _selectedRoutine = match.first;
    }
    _setLoading(false);
  }

  Future<void> loadExercises({MuscleGroup? muscleGroup}) async {
    _setLoading(true);
    _setError(null);
    _setLoading(false);
  }

  Future<void> loadMyRoutines() async {
    notifyListeners();
  }

  Future<void> loadMyRoutine(int userRoutineId) async {
    final match =
        _myRoutines.where((r) => r.userRoutineId == userRoutineId).toList();
    if (match.isNotEmpty) {
      _currentUserRoutine = match.first;
      notifyListeners();
    }
  }

  Future<UserRoutineDto?> startRoutine(int routineId, int userId) async {
    final match = _routines.where((r) => r.routineId == routineId).toList();
    if (match.isEmpty) return null;

    final routine = match.first;
    final userRoutine = UserRoutineDto(
      userRoutineId: DateTime.now().millisecondsSinceEpoch,
      userId: userId,
      routineId: routine.routineId,
      routineTitle: routine.title,
      routineDescription: routine.description,
      startedAt: DateTime.now(),
      xpEarned: 50,
      caloriesBurned: 250,
      durationMinutes: 30,
      steps: const [],
      exercises: routine.exercises,
    );

    _currentUserRoutine = userRoutine;
    _myRoutines.add(userRoutine);
    notifyListeners();
    return userRoutine;
  }

  Future<bool> completeRoutine(int userRoutineId) async {
    final index =
        _myRoutines.indexWhere((r) => r.userRoutineId == userRoutineId);
    if (index != -1) {
      _myRoutines[index] = _myRoutines[index].copyWith(
        completedAt: DateTime.now(),
      );
    }
    if (_currentUserRoutine?.userRoutineId == userRoutineId) {
      _currentUserRoutine = _currentUserRoutine!.copyWith(
        completedAt: DateTime.now(),
      );
    }
    notifyListeners();
    return true;
  }

  Future<bool> completeStep(CompleteStepRequest request) async {
    if (_currentUserRoutine != null) {
      final stepIndex = _currentUserRoutine!.steps.indexWhere(
        (s) => s.stepId == request.stepId,
      );
      if (stepIndex != -1) {
        final updatedSteps =
            List<UserRoutineStepDto>.from(_currentUserRoutine!.steps);
        updatedSteps[stepIndex] = updatedSteps[stepIndex].copyWith(
          isDone: true,
          completedAt: DateTime.now(),
          actualSets: request.actualSets,
          actualReps: request.actualReps,
          actualDurationSeconds: request.actualDurationSeconds,
          notes: request.notes,
        );
        _currentUserRoutine =
            _currentUserRoutine!.copyWith(steps: updatedSteps);
        notifyListeners();
      }
    }
    return true;
  }

  void selectRoutine(RoutineDto routine) {
    _selectedRoutine = routine;
    notifyListeners();
  }

  void clearSelectedRoutine() {
    _selectedRoutine = null;
    notifyListeners();
  }

  void clearCurrentUserRoutine() {
    _currentUserRoutine = null;
    notifyListeners();
  }

  void clearError() => _setError(null);

  List<RoutineDto> getRoutinesByLevel(RoutineLevel level) =>
      _routines.where((routine) => routine.level == level).toList();

  List<ExerciseDto> getExercisesByMuscleGroup(MuscleGroup muscleGroup) =>
      _exercises
          .where((exercise) => exercise.primaryMuscle == muscleGroup)
          .toList();

  List<UserRoutineDto> getActiveRoutines() =>
      _myRoutines.where((routine) => routine.completedAt == null).toList();

  List<UserRoutineDto> getCompletedRoutines() =>
      _myRoutines.where((routine) => routine.completedAt != null).toList();
}

extension UserRoutineDtoExtension on UserRoutineDto {
  UserRoutineDto copyWith({
    int? userRoutineId,
    int? userId,
    int? routineId,
    String? routineTitle,
    String? routineDescription,
    DateTime? startedAt,
    DateTime? completedAt,
    int? xpEarned,
    int? caloriesBurned,
    int? durationMinutes,
    String? notes,
    List<UserRoutineStepDto>? steps,
    List<RoutineExerciseDto>? exercises,
  }) {
    return UserRoutineDto(
      userRoutineId: userRoutineId ?? this.userRoutineId,
      userId: userId ?? this.userId,
      routineId: routineId ?? this.routineId,
      routineTitle: routineTitle ?? this.routineTitle,
      routineDescription: routineDescription ?? this.routineDescription,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      xpEarned: xpEarned ?? this.xpEarned,
      caloriesBurned: caloriesBurned ?? this.caloriesBurned,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      notes: notes ?? this.notes,
      steps: steps ?? this.steps,
      exercises: exercises ?? this.exercises,
    );
  }
}

extension UserRoutineStepDtoExtension on UserRoutineStepDto {
  UserRoutineStepDto copyWith({
    int? stepId,
    int? exerciseId,
    String? exerciseName,
    String? exerciseDescription,
    MuscleGroup? primaryMuscle,
    String? mediaUrl,
    bool? isDone,
    DateTime? completedAt,
    int? actualSets,
    int? actualReps,
    int? actualDurationSeconds,
    String? notes,
  }) {
    return UserRoutineStepDto(
      stepId: stepId ?? this.stepId,
      exerciseId: exerciseId ?? this.exerciseId,
      exerciseName: exerciseName ?? this.exerciseName,
      exerciseDescription: exerciseDescription ?? this.exerciseDescription,
      primaryMuscle: primaryMuscle ?? this.primaryMuscle,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      isDone: isDone ?? this.isDone,
      completedAt: completedAt ?? this.completedAt,
      actualSets: actualSets ?? this.actualSets,
      actualReps: actualReps ?? this.actualReps,
      actualDurationSeconds:
          actualDurationSeconds ?? this.actualDurationSeconds,
      notes: notes ?? this.notes,
    );
  }
}