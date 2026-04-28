import 'package:flutter/material.dart';
import '../../models/savings_goal_model.dart';
import '../../models/safelock_model.dart';
import '../core/services/api_service.dart';
import 'package:dio/dio.dart';

class SavingsProvider extends ChangeNotifier {
  final ApiService _api;
  List<SavingsGoalModel> _goals = [];
  List<SafeLockModel> _safeLocks = [];
  bool _isLoading = false;
  String? _error;

  SavingsProvider(this._api);

  List<SavingsGoalModel> get goals => _goals;
  List<SavingsGoalModel> get activeGoals =>
      _goals.where((g) => g.status == GoalStatus.active).toList();
  List<SavingsGoalModel> get completedGoals =>
      _goals.where((g) => g.status == GoalStatus.completed).toList();
  List<SafeLockModel> get safeLocks => _safeLocks;
  List<SafeLockModel> get activeSafeLocks =>
      _safeLocks.where((s) => s.status == SafeLockStatus.active).toList();
  List<SafeLockModel> get maturedSafeLocks =>
      _safeLocks.where((s) => s.isMatured && s.status != SafeLockStatus.unlocked).toList();
  bool get isLoading => _isLoading;
  String? get error => _error;

  double get totalGoalTarget =>
      _goals.fold(0, (sum, g) => sum + g.targetAmount);
  double get totalGoalSaved =>
      _goals.fold(0, (sum, g) => sum + g.currentAmount);
  double get totalLocked =>
      _safeLocks.where((s) => s.status == SafeLockStatus.active)
          .fold(0, (sum, s) => sum + s.principalAmount);
  double get totalLockedAmount => totalLocked;
  double get totalInterestEarned =>
      _safeLocks.fold(0, (sum, s) => sum + s.interestEarned);

  Future<void> loadSavingsData() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Load Goals
      final goalsResponse = await _api.get('/savings');
      if (goalsResponse.statusCode == 200) {
        final List data = goalsResponse.data['savingsGoals'];
        _goals = data.map((json) => SavingsGoalModel.fromJson(json)).toList();
      }

      // Load Safelocks
      final slResponse = await _api.get('/safelocks');
      if (slResponse.statusCode == 200) {
        final List data = slResponse.data['safelocks'];
        _safeLocks = data.map((json) => SafeLockModel.fromJson(json)).toList();
      }
    } catch (e) {
      _error = "Erreur lors du chargement des données d'épargne";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createGoal({
    required String name,
    required String description,
    required GoalCategory category,
    required double targetAmount,
    DateTime? targetDate,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _api.post('/savings', data: {
        'title': name,
        'description': description,
        'category': category.name,
        'targetAmount': targetAmount,
        'deadline': targetDate?.toIso8601String(),
      });

      if (response.statusCode == 201) {
        await loadSavingsData();
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } on DioException catch (e) {
      _error = e.response?.data['error'] ?? 'Création échouée';
    } catch (e) {
      _error = 'Une erreur est survenue';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> contributeToGoal({
    required String goalId,
    required double amount,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final index = _goals.indexWhere((g) => g.id == goalId);
      if (index == -1) return false;

      final goal = _goals[index];
      final newAmount = goal.currentAmount + amount;

      final response = await _api.patch('/savings/$goalId', data: {
        'currentAmount': newAmount,
        'status': newAmount >= goal.targetAmount ? 'completed' : 'active',
      });

      if (response.statusCode == 200) {
        await loadSavingsData();
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } on DioException catch (e) {
      _error = e.response?.data['error'] ?? 'Contribution échouée';
    } catch (e) {
      _error = 'Une erreur est survenue';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> createSafeLock({
    required String name,
    required double amount,
    required int duration,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _api.post('/safelocks', data: {
        'title': name,
        'amount': amount,
        'durationDays': duration,
      });

      if (response.statusCode == 201) {
        await loadSavingsData();
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } on DioException catch (e) {
      _error = e.response?.data['error'] ?? 'SafeLock échoué';
    } catch (e) {
      _error = 'Une erreur est survenue';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> unlockSafeLock(String safeLockId, {bool earlyPenalty = false, bool earlyUnlock = false}) async {
    // Backend unlock logic not fully implemented in controllers yet, but we'd call PATCH /safelocks/:id
    return false;
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
