# Système d'Investissement par Allocation de Risque

## Vue d'ensemble

Le système implémenté ajoute une gestion sophistiquée des investissements en permettant aux utilisateurs de :

1. **Choisir une allocation de risque** : Répartir leur investissement entre 3 niveaux de risque
   - Faible risque (Low risk) - Plus sûr, rendements plus stables
   - Risque modéré (Moderate risk) - Équilibré
   - Risque élevé (High risk) - Plus volatil, potentiel de rendement plus élevé

2. **Convertir de la monnaie en unités** : Transformer leur montant d'argent (XOF) en unités d'investissement
   - 1 unité = 1000 XOF (configurable par l'administrateur)
   - Conversion automatique basée sur le taux défini

3. **Gérer les paramètres d'investissement** : Panel administrateur pour contrôler
   - Le taux de conversion monnaie → unités
   - Les montants minima d'investissement
   - Les statistiques globales de risque

## Composants créés

### 1. Modèles (Models)

#### `lib/models/risk_allocation_model.dart`
- **`RiskAllocation`** : Représente l'allocation de risque d'un utilisateur
  - `pourcentageFaible` : % pour faible risque
  - `pourcentageModere` : % pour risque modéré
  - `pourcentageFort` : % pour risque élevé
  - Validation : Les 3 pourcentages doivent totaliser 100%

- **`InvestmentSettings`** : Configuration globale du système
  - `tauxConversion` : 1 unité = X XOF
  - `uniteMinimum` : Nombre minimum d'unités
  - `montantMinimum` : Montant minimum en XOF
  - `actif` : Active/Inactive le système

#### `lib/models/investment_model.dart` (mis à jour)
Ajout des champs :
- `pourcentageFaible` : Allocation de risque faible
- `pourcentageModere` : Allocation de risque modéré
- `pourcentageFort` : Allocation de risque élevé
- `tauxConversion` : Taux utilisé lors de l'investissement

### 2. Écrans (Screens)

#### `lib/screens/investments/risk_allocation_screen.dart` (Optional - Standalone)
Écran pour choisir l'allocation de risque :
- Sliders interactifs pour chaque niveau de risque
- Affichage temps réel du montant par risque
- Validation automatique (totalité = 100%)
- Résumé récapitulatif

#### `lib/screens/investments/unit_conversion_screen.dart` (Optional - Standalone)
Écran pour convertir monnaie → unités :
- Saisie du montant
- Calcul automatique des unités
- Boutons raccourcis pour montants courants
- Affichage des gains estimés

#### `lib/screens/investments/buy_units_screen.dart` (Mis à jour)
Nouvelle intégration du flux complet en 4 étapes :
1. **Étape 1** : Allocation de risque (sliders)
2. **Étape 2** : Conversion en unités (montant → unités)
3. **Étape 3** : Confirmation PIN
4. **Étape 4** : Succès

#### `lib/screens/profile/admin_investment_settings_screen.dart`
Dashboard administrateur avec :
- Affichage du taux de conversion actuel
- Modification du taux de conversion
- Paramètres minima (unité, montant)
- Statistiques d'allocation de risque
- État du système

### 3. Provider (Service)

#### `lib/providers/investment_provider.dart` (Mis à jour)
Nouvelles propriétés et méthodes :
```dart
// Propriétés
InvestmentSettings? get investmentSettings;

// Méthodes
loadProjects() // Charge aussi les paramètres
invest({
  ...
  double? pourcentageFaible,
  double? pourcentageModere,
  double? pourcentageFort,
  double? tauxConversion,
})

updateConversionRate(double newRate) // Admin only
getRiskAllocationStats() // Statistiques par risque
```

## Flux d'investissement complet

```
Utilisateur accède à "Investir dans un projet"
            ↓
    [Étape 1] Choisir allocation de risque
    - Slider pour Faible risque (%)
    - Slider pour Risque modéré (%)
    - Slider pour Risque élevé (%)
    - Validation : Total = 100%
            ↓
    [Étape 2] Convertir en unités
    - Entrer montant (XOF)
    - Voir nombre d'unités reçues
    - Montants rapides (10k, 50k, 100k, 500k)
    - Voir gains estimés
            ↓
    [Étape 3] Confirmer avec PIN
    - Entrer PIN (4 chiffres)
    - Résumé final
            ↓
    [Étape 4] Succès
    - Confirmation du placement
    - Accès au portfolio
```

## Configuration administrateur

### Accéder au dashboard admin
```
Profile → Admin Settings (si l'utilisateur est admin)
```

### Paramètres modifiables

1. **Taux de conversion**
   - Par défaut : 1 unité = 1000 XOF
   - Peut être modifié par l'admin
   - S'applique à tous les nouveaux investissements

2. **Montants minima**
   - Voir et gérer les limites minima
   - Aide à mettre en place une stratégie de protection

3. **Statistiques**
   - Total investi
   - Répartition par niveau de risque
   - Montants alloués (faible, modéré, fort)

## Données stockées pour chaque investissement

Chaque investissement enregistre :
```dart
{
  "id": "inv-123456789",
  "userId": "user-001",
  "projetId": "proj-001",
  "nombreUnites": 50,
  "montantInvesti": 50000.0,
  "pourcentageFaible": 33.33,
  "pourcentageModere": 33.33,
  "pourcentageFort": 33.34,
  "tauxConversion": 1000.0,
  // ... autres champs standards
}
```

## Utilisation de l'API

### Pour les développeurs

#### Créer un investissement avec allocation de risque
```dart
final success = await investmentProvider.invest(
  project: project,
  units: 50,
  pin: '1234',
  pourcentageFaible: 30.0,
  pourcentageModere: 50.0,
  pourcentageFort: 20.0,
  tauxConversion: 1000.0,
);
```

#### Mettre à jour le taux de conversion
```dart
await investmentProvider.updateConversionRate(1500.0);
```

#### Obtenir les statistiques de risque
```dart
final stats = investmentProvider.getRiskAllocationStats();
// Returns:
// {
//   'faible': 100000.0,
//   'modere': 150000.0,
//   'fort': 50000.0,
//   'total': 300000.0,
// }
```

## Intégration avec les routes

Pour ajouter au routeur (app_router.dart) :

```dart
GoRoute(
  path: '/invest/admin-settings',
  builder: (_, __) => const AdminInvestmentSettingsScreen(),
),

// Les écrans de risque et conversion sont intégrés dans buy_units_screen
GoRoute(
  path: '/invest/:id/buy',
  builder: (_, state) => BuyUnitsScreen(
    projectId: state.pathParameters['id']!,
  ),
),
```

## Notes importantes

1. **Validation** : Les allocations de risque doivent toujours totaliser 100%

2. **Taux de conversion** : 
   - Par défaut : 1000 XOF = 1 unité
   - L'admin peut le modifier
   - Stocké avec chaque investissement

3. **Données mockées** :
   - Les paramètres sont chargés de MockDataService
   - À remplacer par des appels API réels

4. **Admin panel** :
   - Actuellement accessible à tous
   - À implémenter avec vérification de rôle admin

## Développements futurs possibles

1. Historique des changements de taux
2. Alertes d'allocation déséquilibrée
3. Rééquilibrage automatique
4. Objectifs de risque par profil d'investisseur
5. Rapports de performances par niveau de risque
6. Notifications sur les changements de taux
