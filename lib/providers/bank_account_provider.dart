import 'package:flutter/material.dart';
import '../models/bank_account_model.dart';
import '../core/services/api_service.dart';
import 'package:dio/dio.dart';

class BankAccountProvider extends ChangeNotifier {
  final ApiService _api;
  List<BankAccountModel> _accounts = [];
  bool _isLoading = false;
  String? _error;

  BankAccountProvider(this._api);

  List<BankAccountModel> get accounts => _accounts;
  List<BankAccountModel> get verifiedAccounts =>
      _accounts.where((a) => a.isVerified && a.isActive).toList();
  bool get isLoading => _isLoading;
  String? get error => _error;

  BankAccountModel? get defaultAccount {
    try {
      return _accounts.firstWhere((a) => a.isDefault && a.isActive);
    } catch (_) {
      return _accounts.isNotEmpty ? _accounts.first : null;
    }
  }

  Future<void> loadBankAccounts() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _api.get('/bank-accounts');
      if (response.statusCode == 200) {
        final List data = response.data['bankAccounts'];
        _accounts = data.map((json) => BankAccountModel.fromJson(json)).toList();
      }
    } catch (e) {
      _error = "Erreur lors du chargement des comptes bancaires";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addBankAccount({
    required String bankId,
    required String bankName,
    required String bankLogo,
    required String bankColor,
    required String accountNumber,
    required String accountHolderName,
    String? rib,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _api.post('/bank-accounts', data: {
        'bankName': bankName,
        'accountName': accountHolderName,
        'accountNumber': accountNumber,
        'maskedAccountNumber': '•••• ${accountNumber.substring(accountNumber.length - 4)}',
        'bankLogo': bankLogo,
        'isDefault': _accounts.isEmpty,
      });

      if (response.statusCode == 201) {
        await loadBankAccounts();
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } on DioException catch (e) {
      _error = e.response?.data['error'] ?? 'Échec lors de l\'ajout';
    } catch (e) {
      _error = 'Une erreur est survenue';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> removeBankAccount(String accountId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _api.delete('/bank-accounts/$accountId');
      if (response.statusCode == 200) {
        _accounts.removeWhere((a) => a.id == accountId);
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      _error = "Impossible de supprimer ce compte";
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  void setDefaultBankAccount(String accountId) {
    // Backend doesn't support setting default yet in simplified schema
    _accounts = _accounts.map((a) {
      return a.copyWith(isDefault: a.id == accountId);
    }).toList();
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
