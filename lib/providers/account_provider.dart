import 'package:flutter/material.dart';
import '../../models/account_model.dart';
import '../../models/transaction_model.dart';
import '../core/services/api_service.dart';
import 'package:dio/dio.dart';

class AccountProvider extends ChangeNotifier {
  final ApiService _api;
  AccountModel? _account;
  List<TransactionModel> _transactions = [];
  bool _isLoading = false;
  String? _error;
  String _filterType = 'all';
  String _filterStatus = 'all';

  AccountProvider(this._api);

  AccountModel? get account => _account;
  List<TransactionModel> get transactions => _filteredTransactions;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get filterType => _filterType;

  List<TransactionModel> get _filteredTransactions {
    var list = _transactions;
    if (_filterType != 'all') {
      list = list.where((t) => t.type.name == _filterType).toList();
    }
    if (_filterStatus != 'all') {
      list = list.where((t) => t.status.name == _filterStatus).toList();
    }
    return list;
  }

  Future<void> loadAccount() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _api.get('/auth/profile');
      if (response.statusCode == 200) {
        final userData = response.data['user'];
        if (userData['account'] != null) {
          _account = AccountModel.fromJson(userData['account']);
        }

        final txResponse = await _api.get('/transactions');
        if (txResponse.statusCode == 200) {
          final List data = txResponse.data;
          _transactions = data.map((t) => TransactionModel.fromJson(t)).toList();
        }
      }
    } catch (e) {
      _error = "Erreur lors du chargement du compte";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deposit({
    required double amount,
    required String paymentMethod,
    required String phoneNumber,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _api.post('/transactions/deposit', data: {
        'amount': amount,
        'paymentMethod': paymentMethod, // matches enum or string in backend
        'phoneNumber': phoneNumber,
      });

      if (response.statusCode == 201) {
        await loadAccount();
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } on DioException catch (e) {
      _error = e.response?.data['error'] ?? 'Dépôt échoué';
    } catch (e) {
      _error = 'Une erreur est survenue';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> withdraw({
    required double amount,
    required String paymentMethod,
    required String phoneNumber,
    required String pin,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // PIN verification is usually handled by backend or separate step
      final response = await _api.post('/transactions/withdraw', data: {
        'amount': amount,
        'paymentMethod': paymentMethod,
        'phoneNumber': phoneNumber,
        'pin': pin,
      });

      if (response.statusCode == 201) {
        await loadAccount();
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } on DioException catch (e) {
      _error = e.response?.data['error'] ?? 'Retrait échoué';
    } catch (e) {
      _error = 'Une erreur est survenue';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  void setFilterType(String type) {
    _filterType = type;
    notifyListeners();
  }

  void setFilterStatus(String status) {
    _filterStatus = status;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
