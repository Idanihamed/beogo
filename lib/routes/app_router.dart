import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import '../screens/auth/splash_screen.dart';
import '../screens/auth/onboarding_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/auth/verify_otp_screen.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/auth/setup_pin_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/home/account_details_screen.dart';
import '../screens/savings/savings_goals_screen.dart';
import '../screens/savings/create_goal_screen.dart';
import '../screens/savings/goal_detail_screen.dart';
import '../screens/savings/auto_save_screen.dart';
import '../screens/safelock/safelock_list_screen.dart';
import '../screens/safelock/create_safelock_screen.dart';
import '../screens/safelock/safelock_detail_screen.dart';
import '../screens/investments/projects_list_screen.dart';
import '../screens/investments/project_detail_screen.dart';
import '../screens/investments/buy_units_screen.dart';
import '../screens/investments/portfolio_screen.dart';
import '../screens/tontines/tontine_list_screen.dart';
import '../screens/tontines/create_tontine_screen.dart';
import '../screens/tontines/join_tontine_screen.dart';
import '../screens/tontines/tontine_detail_screen.dart';
import '../screens/transactions/transaction_history_screen.dart';
import '../screens/transactions/deposit_screen.dart';
import '../screens/transactions/withdraw_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/profile/edit_profile_screen.dart';
import '../screens/profile/security_screen.dart';
import '../screens/profile/kyc_screen.dart';
import '../screens/profile/referral_screen.dart';
import '../screens/profile/settings_screen.dart';
import '../screens/profile/help_screen.dart';
import '../screens/notifications/notifications_screen.dart';
import '../screens/shell/main_shell.dart';
import '../screens/cards/cards_screen.dart';
import '../screens/cards/card_detail_screen.dart';
import '../screens/cards/add_card_screen.dart';
import '../screens/bank/bank_accounts_screen.dart';
import '../screens/bank/add_bank_account_screen.dart';
import '../screens/bank/bank_transfer_screen.dart';

class AppRouter {
  AppRouter._();

  static GoRouter router(AuthProvider authProvider) {
    return GoRouter(
      initialLocation: '/splash',
      refreshListenable: authProvider,
      redirect: (context, state) {
        final isAuth = authProvider.isAuthenticated;
        final isLoading = authProvider.state == AuthState.unknown;
        final path = state.uri.path;

        if (isLoading) return '/splash';

        final authRoutes = ['/splash', '/onboarding', '/auth/login',
            '/auth/register', '/auth/verify-otp', '/auth/forgot-password'];
        final isAuthRoute = authRoutes.any((r) => path.startsWith(r));

        if (!isAuth && !isAuthRoute && path != '/auth/setup-pin') {
          return '/auth/login';
        }
        if (isAuth && isAuthRoute) {
          return '/home';
        }
        return null;
      },
      routes: [
        // ── Auth ──────────────────────────────────────────
        GoRoute(
          path: '/splash',
          builder: (_, __) => const SplashScreen(),
        ),
        GoRoute(
          path: '/onboarding',
          pageBuilder: (context, state) => CustomTransitionPage(
            child: const OnboardingScreen(),
            transitionsBuilder: _fade,
          ),
        ),
        GoRoute(
          path: '/auth/login',
          pageBuilder: (context, state) => CustomTransitionPage(
            child: const LoginScreen(),
            transitionsBuilder: _slideUp,
          ),
        ),
        GoRoute(
          path: '/auth/register',
          pageBuilder: (context, state) => CustomTransitionPage(
            child: const RegisterScreen(),
            transitionsBuilder: _slideLeft,
          ),
        ),
        GoRoute(
          path: '/auth/verify-otp',
          builder: (_, state) => VerifyOtpScreen(
            phone: state.extra as String? ?? '',
          ),
        ),
        GoRoute(
          path: '/auth/forgot-password',
          builder: (_, __) => const ForgotPasswordScreen(),
        ),
        GoRoute(
          path: '/auth/setup-pin',
          builder: (_, state) => SetupPinScreen(
            isFirstTime: state.extra as bool? ?? true,
          ),
        ),

        // ── Shell (Authenticated) ──────────────────────────
        ShellRoute(
          builder: (context, state, child) => MainShell(child: child),
          routes: [
            GoRoute(
              path: '/home',
              builder: (_, __) => const HomeScreen(),
            ),
            GoRoute(
              path: '/savings',
              builder: (_, __) => const SavingsGoalsScreen(),
            ),
            GoRoute(
              path: '/invest',
              builder: (_, __) => const ProjectsListScreen(),
            ),
            GoRoute(
              path: '/profile',
              builder: (_, __) => const ProfileScreen(),
            ),
          ],
        ),

        // ── Account ───────────────────────────────────────
        GoRoute(
          path: '/account',
          builder: (_, __) => const AccountDetailsScreen(),
        ),

        // ── Savings ───────────────────────────────────────
        GoRoute(
          path: '/savings/create',
          builder: (_, __) => const CreateGoalScreen(),
        ),
        GoRoute(
          path: '/savings/goal/:id',
          builder: (_, state) => GoalDetailScreen(
            goalId: state.pathParameters['id']!,
          ),
        ),
        GoRoute(
          path: '/savings/auto-save',
          builder: (_, __) => const AutoSaveScreen(),
        ),

        // ── SafeLock ──────────────────────────────────────
        GoRoute(
          path: '/safelock',
          builder: (_, __) => const SafeLockListScreen(),
        ),
        GoRoute(
          path: '/safelock/create',
          builder: (_, __) => const CreateSafeLockScreen(),
        ),
        GoRoute(
          path: '/safelock/:id',
          builder: (_, state) => SafeLockDetailScreen(
            safeLockId: state.pathParameters['id']!,
          ),
        ),

        // ── Investments ───────────────────────────────────
        GoRoute(
          path: '/invest/project/:id',
          builder: (_, state) => ProjectDetailScreen(
            projectId: state.pathParameters['id']!,
          ),
        ),
        GoRoute(
          path: '/invest/buy/:id',
          builder: (_, state) => BuyUnitsScreen(
            projectId: state.pathParameters['id']!,
          ),
        ),
        GoRoute(
          path: '/invest/portfolio',
          builder: (_, __) => const PortfolioScreen(),
        ),

        // ── Tontines ──────────────────────────────────────
        GoRoute(
          path: '/tontines',
          builder: (_, __) => const TontineListScreen(),
        ),
        GoRoute(
          path: '/tontines/create',
          builder: (_, __) => const CreateTontineScreen(),
        ),
        GoRoute(
          path: '/tontines/join',
          builder: (_, __) => const JoinTontineScreen(),
        ),
        GoRoute(
          path: '/tontines/:id',
          builder: (_, state) => TontineDetailScreen(
            tontineId: state.pathParameters['id']!,
          ),
        ),

        // ── Transactions ──────────────────────────────────
        GoRoute(
          path: '/transactions',
          builder: (_, __) => const TransactionHistoryScreen(),
        ),
        GoRoute(
          path: '/deposit',
          builder: (_, __) => const DepositScreen(),
        ),
        GoRoute(
          path: '/withdraw',
          builder: (_, __) => const WithdrawScreen(),
        ),

        // ── Bank ──────────────────────────────────────────
        GoRoute(
          path: '/bank-accounts',
          builder: (_, __) => const BankAccountsScreen(),
        ),
        GoRoute(
          path: '/bank-accounts/add',
          builder: (_, __) => const AddBankAccountScreen(),
        ),
        GoRoute(
          path: '/bank-transfer',
          builder: (_, __) => const BankTransferScreen(),
        ),

        // ── Cards ─────────────────────────────────────────
        GoRoute(
          path: '/cards',
          builder: (_, __) => const CardsScreen(),
        ),
        GoRoute(
          path: '/cards/add',
          builder: (_, __) => const AddCardScreen(),
        ),
        GoRoute(
          path: '/cards/:id',
          builder: (_, state) => CardDetailScreen(
            cardId: state.pathParameters['id']!,
          ),
        ),

        // ── Profile Sub-screens ────────────────────────────
        GoRoute(
          path: '/profile/edit',
          builder: (_, __) => const EditProfileScreen(),
        ),
        GoRoute(
          path: '/profile/security',
          builder: (_, __) => const SecurityScreen(),
        ),
        GoRoute(
          path: '/profile/kyc',
          builder: (_, __) => const KycScreen(),
        ),
        GoRoute(
          path: '/profile/referral',
          builder: (_, __) => const ReferralScreen(),
        ),
        GoRoute(
          path: '/settings',
          builder: (_, __) => const SettingsScreen(),
        ),
        GoRoute(
          path: '/help',
          builder: (_, __) => const HelpScreen(),
        ),
        GoRoute(
          path: '/notifications',
          builder: (_, __) => const NotificationsScreen(),
        ),
        GoRoute(
          path: '/setup-pin',
          builder: (_, state) => SetupPinScreen(
            isFirstTime: state.extra as bool? ?? false,
          ),
        ),
        GoRoute(
          path: '/profile/settings',
          builder: (_, __) => const SettingsScreen(),
        ),
        GoRoute(
          path: '/profile/help',
          builder: (_, __) => const HelpScreen(),
        ),
      ],
    );
  }

  static Widget _fade(BuildContext context, Animation<double> a, Animation<double> __, Widget child) =>
      FadeTransition(opacity: a, child: child);

  static Widget _slideUp(
      BuildContext context, Animation<double> a, Animation<double> __, Widget child) =>
      SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 0.05), end: Offset.zero)
            .animate(CurvedAnimation(parent: a, curve: Curves.easeOut)),
        child: FadeTransition(opacity: a, child: child),
      );

  static Widget _slideLeft(
      BuildContext context, Animation<double> a, Animation<double> __, Widget child) =>
      SlideTransition(
        position: Tween<Offset>(begin: const Offset(0.05, 0), end: Offset.zero)
            .animate(CurvedAnimation(parent: a, curve: Curves.easeOut)),
        child: FadeTransition(opacity: a, child: child),
      );
}
