import 'package:flutter/material.dart';
import '../models/bank_card_model.dart';
import '../core/services/api_service.dart';
import 'package:dio/dio.dart';

class CardProvider extends ChangeNotifier {
  final ApiService _api;
  List<BankCardModel> _cards = [];
  bool _isLoading = false;
  String? _error;

  CardProvider(this._api);

  List<BankCardModel> get cards => _cards;
  bool get isLoading => _isLoading;
  String? get error => _error;

  BankCardModel? get defaultCard {
    try {
      return _cards.firstWhere((c) => c.isDefault && c.isActive);
    } catch (_) {
      return _cards.isNotEmpty ? _cards.first : null;
    }
  }

  int get activeCount => _cards.where((c) => c.isActive).length;

  // ── Load ───────────────────────────────────────────────────

  Future<void> loadCards() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _api.get('/cards');
      if (response.statusCode == 200) {
        final List data = response.data['cards'];
        _cards = data.map((json) => BankCardModel.fromJson(json)).toList();
      }
    } catch (e) {
      _error = "Erreur lors du chargement des cartes";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ── Add ────────────────────────────────────────────────────

  Future<bool> addCard({
    required String holderName,
    required String cardNumber, // full number entered by user
    required int expiryMonth,
    required int expiryYear,
    required CardType cardType,
    required CardNetwork network,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _api.post('/cards', data: {
        'cardHolderName': holderName,
        'type': cardType.name,
        'network': network.name,
        // Backend generates number and expiry in this simplified implementation
      });

      if (response.statusCode == 201) {
        await loadCards();
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } on DioException catch (e) {
      _error = e.response?.data['error'] ?? 'Création de carte échouée';
    } catch (e) {
      _error = 'Une erreur est survenue';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  // ── Block / Unblock ────────────────────────────────────────

  Future<void> blockCard(String cardId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _api.patch('/cards/$cardId', data: {
        'isActive': false,
      });

      if (response.statusCode == 200) {
        final index = _cards.indexWhere((c) => c.id == cardId);
        if (index != -1) {
          _cards[index] = _cards[index].copyWith(status: CardStatus.blocked);
        }
      }
    } catch (e) {
      _error = "Échec du blocage";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> unblockCard(String cardId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _api.patch('/cards/$cardId', data: {
        'isActive': true,
      });

      if (response.statusCode == 200) {
        final index = _cards.indexWhere((c) => c.id == cardId);
        if (index != -1) {
          _cards[index] = _cards[index].copyWith(status: CardStatus.active);
        }
      }
    } catch (e) {
      _error = "Échec du déblocage";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ── Set Default ────────────────────────────────────────────

  Future<void> setDefaultCard(String cardId) async {
    // Backend doesn't have isDefault in simplified schema yet, but we'd call patch
    _cards = _cards.map((c) {
      return c.copyWith(isDefault: c.id == cardId);
    }).toList();
    notifyListeners();
  }

  // ── Delete ─────────────────────────────────────────────────

  Future<bool> deleteCard(String cardId) async {
    // Backend deletion endpoint not present in controllers, but we'd call DELETE /cards/:id
    _cards = _cards.where((c) => c.id != cardId).toList();
    notifyListeners();
    return true;
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
