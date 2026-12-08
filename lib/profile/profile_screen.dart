import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'profile_models.dart';
import 'profile_theme.dart';
import 'widgets/measurement_widgets.dart';
import 'widgets/mood_widgets.dart';
import 'widgets/profile_header_widgets.dart';
import 'widgets/settings_widgets.dart';
import 'widgets/shared_widgets.dart';

/// The whole "Your profile" page as one scrolling screen.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({this.data = ProfileData.sample, super.key});

  final ProfileData data;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const _navigationLabels = [
    'Home',
    'Profile',
    'Create',
    'Designs',
    'Messages',
  ];

  void _showUnavailableAction(String action) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$action is not available yet.')));
  }

  void _handleNavigation(int index) {
    if (index != 1) {
      _showUnavailableAction('${_navigationLabels[index]} screen');
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: NasijColors.background,
        body: Stack(
          children: [
            SafeArea(
              bottom: false,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsetsDirectional.only(
                  bottom: NasijBottomNav.height + 40 + bottomInset,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ProfileTopBar(
                      onMenuPressed: () => _showUnavailableAction('Menu'),
                      onNotificationsPressed: () =>
                          _showUnavailableAction('Notifications'),
                      onSettingsPressed: () =>
                          _showUnavailableAction('Settings'),
                    ),
                    Padding(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: NasijSpacing.pageHorizontal,
                      ),
                      child: _ProfileBody(
                        data: widget.data,
                        onAction: _showUnavailableAction,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: SafeArea(
                top: false,
                minimum: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: NasijSpacing.pageHorizontal,
                  ),
                  child: NasijBottomNav(
                    selectedIndex: 1,
                    onItemSelected: _handleNavigation,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileBody extends StatelessWidget {
  const _ProfileBody({required this.data, required this.onAction});

  final ProfileData data;
  final ValueChanged<String> onAction;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        const ProfileHeading(),
        const SizedBox(height: 16),
        ProfileIdentityCard(
          name: data.fullName,
          subtitle: data.customerSinceLabel,
          initials: data.initials,
          avatar: data.avatar,
          onEditPressed: () => onAction('Edit profile'),
        ),
        const SizedBox(height: 14),
        ProfileStatsCard(
          designs: data.designsLabel,
          requests: data.requestsLabel,
          saved: data.savedLabel,
        ),
        NasijSection(
          title: 'Personal information',
          action: SectionAction(
            label: 'Edit',
            onPressed: () => onAction('Edit personal information'),
          ),
          child: PersonalInfoCard(
            fullName: data.fullName,
            email: data.email,
            phone: data.phone,
            location: data.location,
          ),
        ),
        NasijSection(
          title: 'My measurements',
          action: SectionAction(
            label: 'Edit',
            onPressed: () => onAction('Edit measurements'),
          ),
          child: FitProfileCard(fitProfile: data.fitProfile),
        ),
        NasijSection(
          title: 'Saved inspiration',
          subtitle: 'A little collection of looks you love.',
          action: SectionAction(
            label: 'View all',
            onPressed: () => onAction('Saved inspiration'),
          ),
          child: MoodCardsRow(moods: data.moods),
        ),
        NasijSection(
          title: 'Delivery & payments',
          action: SectionAction(
            label: 'Manage',
            onPressed: () => onAction('Delivery and payments'),
          ),
          child: DeliveryPaymentsGroup(
            defaultAddress: data.defaultAddress,
            onAction: onAction,
          ),
        ),
        NasijSection(
          title: 'Account settings',
          action: SectionAction(
            label: 'Manage',
            onPressed: () => onAction('Account settings'),
          ),
          child: AccountSettingsGroup(
            languageName: data.languageName,
            appearanceName: data.appearanceName,
            onAction: onAction,
          ),
        ),
        NasijSection(
          title: 'Help & support',
          child: HelpSupportGroup(onAction: onAction),
        ),
        const SizedBox(height: 16),
        Center(
          child: TextButton(
            onPressed: () => onAction('Sign out'),
            style: TextButton.styleFrom(
              foregroundColor: NasijColors.textMuted,
              textStyle: NasijText.signOut,
              minimumSize: const Size(88, 44),
            ),
            child: const Text('Sign out'),
          ),
        ),
      ],
    );
  }
}
