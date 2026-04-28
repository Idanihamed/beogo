import 'package:flutter/material.dart';
import '../../models/tontine_model.dart';
import '../core/services/mock_data_service.dart';

class TontineProvider extends ChangeNotifier {
  List<TontineModel> _tontines = [];
  List<TontineMemberModel> _currentMembers = [];
  bool _isLoading = false;
  String? _error;

  List<TontineModel> get tontines => _tontines;
  List<TontineModel> get myTontines => _tontines
      .where((t) =>
          t.adminUserId == 'user-001' ||
          _currentMembers.any(
              (m) => m.tontineId == t.id && m.userId == 'user-001'))
      .toList();
  List<TontineMemberModel> get currentMembers => _currentMembers;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadTontines() async {
    _isLoading = true;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 600));
    _tontines = List.from(MockDataService.tontines);
    _currentMembers = List.from(MockDataService.tontineMembers);
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> createTontine({
    required String name,
    required String description,
    required double contributionAmount,
    required TontineFrequency frequency,
    required int maxMembers,
    required bool isPrivate,
    bool requireKyc = false,
  }) async {
    _isLoading = true;
    notifyListeners();
    await Future.delayed(const Duration(seconds: 1));

    final invite = 'BEOGO${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';
    final newTontine = TontineModel(
      id: 'ton-${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      description: description.isEmpty ? null : description,
      adminUserId: 'user-001',
      contributionAmount: contributionAmount,
      contributionFrequency: frequency,
      maxMembers: maxMembers,
      currentMembers: 1,
      currentRound: 1,
      status: TontineStatus.pending,
      isPrivate: isPrivate,
      inviteCode: invite,
      createdAt: DateTime.now(),
    );

    _tontines.insert(0, newTontine);
    _isLoading = false;
    notifyListeners();
    return true;
  }

  /// Join by invite code string (used by join screen search)
  Future<bool> joinTontineByCode(String inviteCode) async {
    _isLoading = true;
    notifyListeners();
    await Future.delayed(const Duration(seconds: 1));

    final index = _tontines.indexWhere(
        (t) => t.inviteCode.toUpperCase() == inviteCode.toUpperCase());
    if (index == -1) {
      _error = 'Code d\'invitation invalide';
      _isLoading = false;
      notifyListeners();
      return false;
    }

    _isLoading = false;
    notifyListeners();
    return true;
  }

  /// Join by tontine id (used by tontine detail / join screen)
  Future<bool> joinTontine({required String tontineId}) async {
    _isLoading = true;
    notifyListeners();
    await Future.delayed(const Duration(seconds: 1));
    _isLoading = false;
    notifyListeners();
    return true;
  }

  /// Contribute to a tontine
  Future<bool> contribute({
    required String tontineId,
    required double amount,
  }) async {
    _isLoading = true;
    notifyListeners();
    await Future.delayed(const Duration(seconds: 1));
    _isLoading = false;
    notifyListeners();
    return true;
  }

  /// Find tontine by invite code
  TontineModel? findByCode(String code) {
    try {
      return _tontines.firstWhere(
          (t) => t.inviteCode.toUpperCase() == code.toUpperCase());
    } catch (_) {
      return null;
    }
  }

  List<TontineMemberModel> getMembersForTontine(String tontineId) {
    return _currentMembers.where((m) => m.tontineId == tontineId).toList();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
