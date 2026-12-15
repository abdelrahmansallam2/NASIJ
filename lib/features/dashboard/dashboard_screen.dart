import 'package:flutter/material.dart';
import 'package:nasij/features/auth/profile/current_user_store.dart';
import 'package:nasij/features/auth/session/auth_session.dart';
import 'package:nasij/features/onboarding/widgets/nasij_header_logo.dart';
import 'package:nasij/l10n/app_localizations.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.authSessionStore,
    required this.currentUserStore,
    required this.onSignOut,
    required this.onSessionUnavailable,
  });

  final AuthSessionStore authSessionStore;
  final CurrentUserStore currentUserStore;
  final VoidCallback onSignOut;
  final VoidCallback onSessionUnavailable;

  static const Key greetingKey = Key('dashboard-greeting');
  static const Key accountCardKey = Key('dashboard-account-card');
  static const Key emailKey = Key('dashboard-email');
  static const Key roleKey = Key('dashboard-role');
  static const Key signOutKey = Key('dashboard-sign-out');
  static const Key profileLoadingKey = Key('dashboard-profile-loading');
  static const Key profileRetryKey = Key('dashboard-profile-retry');

  // The authenticated area keeps the NASIJ light palette even when the
  // surrounding app is in dark mode, matching the registration screens.
  static const Color backgroundColor = Color(0xFFF7F5F0);
  static const Color titleColor = Color(0xFF202020);
  static const Color secondaryTextColor = Color(0xFF555555);
  static const Color greenColor = Color(0xFF164B3F);
  static const Color buttonForegroundColor = Color(0xFFF7F5F0);
  static const Color cardColor = Color(0xFFFFFFFF);
  static const Color cardBorderColor = Color(0xFF8A8A8A);
  static const Color logoDarkColor = Color(0xFF000000);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _redirecting = false;

  void _redirectIfSignedOut() {
    if (_redirecting || !mounted) return;
    _redirecting = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onSessionUnavailable();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: DashboardScreen.backgroundColor,
        body: SafeArea(
          child: AnimatedBuilder(
            animation: Listenable.merge([
              widget.authSessionStore,
              widget.currentUserStore,
            ]),
            builder: (context, _) {
              final l10n = AppLocalizations.of(context)!;
              final session = widget.authSessionStore.currentSession;
              if (session == null) {
                _redirectIfSignedOut();
                return const SizedBox.expand();
              }
              _redirecting = false;
              final profile = widget.currentUserStore.currentUser;
              final name = profile?.name ?? session.name;
              final email = profile?.email ?? session.email;
              final role = profile?.role ?? session.role;
              final profileStatus = widget.currentUserStore.status;
              final width = MediaQuery.sizeOf(context).width;

              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: SingleChildScrollView(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      width < 360 ? 20 : 28,
                      36,
                      width < 360 ? 20 : 28,
                      28,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: ExcludeSemantics(
                            child: NasijHeaderLogo(
                              width: width < 360 ? width - 80 : 160,
                              darkColor: DashboardScreen.logoDarkColor,
                              greenColor: DashboardScreen.greenColor,
                            ),
                          ),
                        ),
                        const SizedBox(height: 48),
                        Text(
                          key: DashboardScreen.greetingKey,
                          l10n.dashboardGreeting(name),
                          textAlign: TextAlign.start,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: DashboardScreen.titleColor,
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (profileStatus == CurrentUserLoadStatus.loading) ...[
                          const SizedBox(height: 16),
                          Row(
                            key: DashboardScreen.profileLoadingKey,
                            children: [
                              SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: const AlwaysStoppedAnimation(
                                    DashboardScreen.greenColor,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  l10n.dashboardProfileLoading,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: DashboardScreen.secondaryTextColor,
                                    fontFamily: 'Inter',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                        const SizedBox(height: 24),
                        Card(
                          key: DashboardScreen.accountCardKey,
                          color: DashboardScreen.cardColor.withValues(
                            alpha: 0.88,
                          ),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: BorderSide(
                              color: DashboardScreen.cardBorderColor.withValues(
                                alpha: 0.45,
                              ),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(22),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  l10n.dashboardAccount,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: DashboardScreen.titleColor,
                                    fontFamily: 'Inter',
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                _AccountDetail(
                                  label: l10n.emailAddress,
                                  value: email,
                                  valueKey: DashboardScreen.emailKey,
                                  textDirection: TextDirection.ltr,
                                ),
                                const SizedBox(height: 18),
                                _AccountDetail(
                                  label: l10n.dashboardRole,
                                  value: _roleName(l10n, role),
                                  valueKey: DashboardScreen.roleKey,
                                ),
                                if (profileStatus ==
                                    CurrentUserLoadStatus.failed) ...[
                                  const SizedBox(height: 12),
                                  Align(
                                    alignment: AlignmentDirectional.centerEnd,
                                    child: TextButton(
                                      key: DashboardScreen.profileRetryKey,
                                      onPressed: widget.currentUserStore.retry,
                                      style: TextButton.styleFrom(
                                        foregroundColor:
                                            DashboardScreen.greenColor,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 4,
                                          vertical: 4,
                                        ),
                                        visualDensity: VisualDensity.compact,
                                      ),
                                      child: Text(
                                        l10n.dashboardRefreshProfile,
                                        style: const TextStyle(
                                          fontFamily: 'Inter',
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),
                        SizedBox(
                          height: 54,
                          child: FilledButton(
                            key: DashboardScreen.signOutKey,
                            onPressed: widget.onSignOut,
                            style: FilledButton.styleFrom(
                              backgroundColor: DashboardScreen.greenColor,
                              foregroundColor:
                                  DashboardScreen.buttonForegroundColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: Text(
                              l10n.signOut,
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  String _roleName(AppLocalizations l10n, int role) => switch (role) {
    0 => l10n.roleAdmin,
    1 => l10n.roleCustomer,
    2 => l10n.roleDesigner,
    3 => l10n.roleCardFactoryTitle,
    _ => l10n.dashboardOtherRole,
  };
}

class _AccountDetail extends StatelessWidget {
  const _AccountDetail({
    required this.label,
    required this.value,
    required this.valueKey,
    this.textDirection,
  });

  final String label;
  final String value;
  final Key valueKey;
  final TextDirection? textDirection;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: DashboardScreen.secondaryTextColor,
            fontFamily: 'Inter',
          ),
        ),
        const SizedBox(height: 5),
        Text(
          key: valueKey,
          value,
          textDirection: textDirection,
          textAlign: TextAlign.start,
          softWrap: true,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: DashboardScreen.titleColor,
            fontFamily: 'Inter',
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
