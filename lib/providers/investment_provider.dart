import 'package:flutter/material.dart';
import '../../models/investment_project_model.dart';
import '../../models/investment_model.dart';
import '../../models/risk_allocation_model.dart';
import '../core/services/api_service.dart';
import 'package:dio/dio.dart';

class InvestmentProvider extends ChangeNotifier {
  final ApiService _api;
  List<InvestmentProjectModel> _projects = [];
  List<InvestmentModel> _myInvestments = [];
  bool _isLoading = false;
  String? _error;
  String _filterSector = 'all';
  String _filterRisk = 'all';
  InvestmentSettings? _investmentSettings;

  InvestmentProvider(this._api);

  List<InvestmentProjectModel> get projects => _filteredProjects;
  List<InvestmentModel> get myInvestments => _myInvestments;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get currentSectorFilter => _filterSector;
  String get currentRiskFilter => _filterRisk;
  InvestmentSettings? get investmentSettings => _investmentSettings;

  List<InvestmentProjectModel> get _filteredProjects {
    var list = _projects;
    if (_filterSector != 'all') {
      list = list.where((p) => p.secteur.name == _filterSector).toList();
    }
    if (_filterRisk != 'all') {
      list = list.where((p) => p.niveauRisque.name == _filterRisk).toList();
    }
    return list;
  }

  double get totalInvested =>
      _myInvestments.fold(0, (s, i) => s + i.montantInvesti);
  double get totalCurrentValue =>
      _myInvestments.fold(0, (s, i) => s + i.valeurActuelle);
  double get totalGains => totalCurrentValue - totalInvested;
  double get totalReturnPercent =>
      totalInvested > 0 ? (totalGains / totalInvested * 100) : 0;

  Map<String, double> get sectorAllocation {
    final map = <String, double>{};
    for (final inv in _myInvestments) {
      map[inv.projetSecteur] = (map[inv.projetSecteur] ?? 0) + inv.montantInvesti;
    }
    return map;
  }

  Future<void> loadProjects() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      // Load public projects
      final projectsResponse = await _api.get('/investments/projects');
      if (projectsResponse.statusCode == 200) {
        final List data = projectsResponse.data;
        _projects = data.map((item) => InvestmentProjectModel.fromJson(item)).toList();
      }

      // Load user investments (requires auth)
      try {
        final myInvResponse = await _api.get('/investments');
        if (myInvResponse.statusCode == 200) {
          final List data = myInvResponse.data;
          _myInvestments = data.map((item) => InvestmentModel.fromJson(item)).toList();
        }
      } catch (e) {
        // User might not be logged in or other error, handled gracefully
        _myInvestments = [];
      }
      
      // Default settings (could also be fetched from backend)
      _investmentSettings = InvestmentSettings(
        id: 'settings-001',
        tauxConversion: 1000,
        uniteMinimum: 1,
        montantMinimum: 1000,
        actif: true,
        updatedAt: DateTime.now(),
      );
      
    } catch (e) {
      _error = "Erreur lors du chargement des investissements";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> invest({
    required InvestmentProjectModel project,
    required int units,
    required String pin,
    double? pourcentageFaible,
    double? pourcentageModere,
    double? pourcentageFort,
    double? tauxConversion,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final montant = units * project.prixUnite;
      final response = await _api.post('/investments', data: {
        'projectId': project.id,
        'amount': montant,
        // Optional logic for custom risk allocation could be added here
      });

      if (response.statusCode == 201) {
        // Refresh investments after successful purchase
        await loadProjects();
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } on DioException catch (e) {
      _error = e.response?.data['error'] ?? 'L\'investissement a échoué';
    } catch (e) {
      _error = 'Une erreur inattendue est survenue';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  void setFilterSector(String sector) {
    _filterSector = sector;
    notifyListeners();
  }

  void setFilterRisk(String risk) {
    _filterRisk = risk;
    notifyListeners();
  }

  InvestmentProjectModel? getProjectById(String id) {
    try {
      return _projects.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<bool> updateConversionRate(double newRate) async {
    // Admin only - requires separate logic
    return false;
  }

  Map<String, double> getRiskAllocationStats() {
    double faible = 0, modere = 0, fort = 0;
    double totalMontant = 0;

    for (final inv in _myInvestments) {
      if (inv.pourcentageFaible != null) {
        faible += (inv.montantInvesti * inv.pourcentageFaible!) / 100;
      }
      if (inv.pourcentageModere != null) {
        modere += (inv.montantInvesti * inv.pourcentageModere!) / 100;
      }
      if (inv.pourcentageFort != null) {
        fort += (inv.montantInvesti * inv.pourcentageFort!) / 100;
      }
      totalMontant += inv.montantInvesti;
    }

    return {
      'faible': faible,
      'modere': modere,
      'fort': fort,
      'total': totalMontant,
    };
  }
}
