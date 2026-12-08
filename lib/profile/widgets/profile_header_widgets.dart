import 'package:flutter/material.dart';

import '../profile_theme.dart';
import 'shared_widgets.dart';

class NasijLogo extends StatelessWidget {
  const NasijLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return const Text('NASIJ', style: NasijText.logo);
  }
}

class NotificationDot extends StatelessWidget {
  const NotificationDot({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox.square(
      dimension: 8,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: NasijColors.notificationDot,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

class TopBarIconButton extends StatelessWidget {
  const TopBarIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.showBadge = false,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final bool showBadge;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      iconSize: 22,
      color: NasijColors.primary,
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          Icon(icon),
          if (showBadge)
            const PositionedDirectional(
              top: -1,
              end: -1,
              child: NotificationDot(),
            ),
        ],
      ),
    );
  }
}

/// Menu icon on the start side, logo in the middle, bell + settings at the end.
class ProfileTopBar extends StatelessWidget {
  const ProfileTopBar({
    required this.onMenuPressed,
    required this.onNotificationsPressed,
    required this.onSettingsPressed,
    this.hasUnreadNotifications = true,
    super.key,
  });

  final VoidCallback onMenuPressed;
  final VoidCallback onNotificationsPressed;
  final VoidCallback onSettingsPressed;
  final bool hasUnreadNotifications;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
      child: Row(
        children: [
          SizedBox(
            width: 96,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: TopBarIconButton(
                icon: Icons.menu,
                tooltip: 'Menu',
                onPressed: onMenuPressed,
              ),
            ),
          ),
          const Expanded(child: Center(child: NasijLogo())),
          SizedBox(
            width: 96,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TopBarIconButton(
                  icon: Icons.notifications_none_outlined,
                  tooltip: hasUnreadNotifications
                      ? 'Notifications, new'
                      : 'Notifications',
                  showBadge: hasUnreadNotifications,
                  onPressed: onNotificationsPressed,
                ),
                TopBarIconButton(
                  icon: Icons.settings_outlined,
                  tooltip: 'Settings',
                  onPressed: onSettingsPressed,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "YOUR ACCOUNT / Your profile / subtitle" block under the top bar.
class ProfileHeading extends StatelessWidget {
  const ProfileHeading({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('YOUR ACCOUNT', style: NasijText.eyebrow),
        const SizedBox(height: 4),
        Semantics(
          header: true,
          child: const Text('Your profile', style: NasijText.pageTitle),
        ),
        const SizedBox(height: 4),
        const Text(
          'Your details, fit and preferences — all in one place.',
          style: NasijText.caption,
        ),
      ],
    );
  }
}

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    required this.initials,
    this.image,
    this.size = 52,
    super.key,
  });

  final String initials;
  final ImageProvider? image;
  final double size;

  @override
  Widget build(BuildContext context) {
    final provider = image;
    return SizedBox.square(
      dimension: size,
      child: ClipOval(
        child: provider == null
            ? AvatarInitials(initials: initials)
            : Image(
                image: provider,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
                errorBuilder: (context, error, stackTrace) =>
                    AvatarInitials(initials: initials),
              ),
      ),
    );
  }
}

class AvatarInitials extends StatelessWidget {
  const AvatarInitials({required this.initials, super.key});

  final String initials;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: NasijColors.primaryTint,
      child: Center(
        child: Text(
          initials,
          style: NasijText.cardTitle.copyWith(color: NasijColors.primary),
        ),
      ),
    );
  }
}

/// Small tinted pill button ("Edit").
class EditPillButton extends StatelessWidget {
  const EditPillButton({
    required this.onPressed,
    this.label = 'Edit',
    super.key,
  });

  final VoidCallback onPressed;
  final String label;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        backgroundColor: NasijColors.primaryTint,
        foregroundColor: NasijColors.primary,
        textStyle: NasijText.action,
        shape: const StadiumBorder(),
        minimumSize: const Size(64, 34),
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 18),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(label),
    );
  }
}

/// Avatar, name, "Customer since…" and the Edit pill.
class ProfileIdentityCard extends StatelessWidget {
  const ProfileIdentityCard({
    required this.name,
    required this.subtitle,
    required this.initials,
    required this.onEditPressed,
    this.avatar,
    super.key,
  });

  final String name;
  final String subtitle;
  final String initials;
  final ImageProvider? avatar;
  final VoidCallback onEditPressed;

  @override
  Widget build(BuildContext context) {
    return NasijCard(
      padding: const EdgeInsetsDirectional.all(14),
      child: Row(
        children: [
          ProfileAvatar(initials: initials, image: avatar),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: NasijText.cardTitle),
                const SizedBox(height: 2),
                Text(subtitle, style: NasijText.captionSmall),
              ],
            ),
          ),
          const SizedBox(width: 8),
          EditPillButton(onPressed: onEditPressed),
        ],
      ),
    );
  }
}

class StatDivider extends StatelessWidget {
  const StatDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 1,
      height: 34,
      child: ColoredBox(color: NasijColors.divider),
    );
  }
}

class StatItem extends StatelessWidget {
  const StatItem({required this.value, required this.label, super.key});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value, style: NasijText.statValue),
          const SizedBox(height: 2),
          Text(label, style: NasijText.microLabel),
        ],
      ),
    );
  }
}

/// "04 DESIGNS | 02 REQUESTS | 08 SAVED".
class ProfileStatsCard extends StatelessWidget {
  const ProfileStatsCard({
    required this.designs,
    required this.requests,
    required this.saved,
    super.key,
  });

  final String designs;
  final String requests;
  final String saved;

  @override
  Widget build(BuildContext context) {
    return NasijCard(
      padding: const EdgeInsetsDirectional.symmetric(vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: StatItem(value: designs, label: 'DESIGNS'),
          ),
          const StatDivider(),
          Expanded(
            child: StatItem(value: requests, label: 'REQUESTS'),
          ),
          const StatDivider(),
          Expanded(
            child: StatItem(value: saved, label: 'SAVED'),
          ),
        ],
      ),
    );
  }
}

class InfoField extends StatelessWidget {
  const InfoField({required this.label, required this.value, super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: NasijText.microLabel),
        const SizedBox(height: 4),
        Text(value, style: NasijText.fieldValue),
      ],
    );
  }
}

/// 2x2 grid: full name, email, phone, location.
class PersonalInfoCard extends StatelessWidget {
  const PersonalInfoCard({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.location,
    super.key,
  });

  final String fullName;
  final String email;
  final String phone;
  final String location;

  @override
  Widget build(BuildContext context) {
    return NasijCard(
      padding: const EdgeInsetsDirectional.all(18),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: InfoField(label: 'FULL NAME', value: fullName),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: InfoField(label: 'EMAIL ADDRESS', value: email),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: InfoField(label: 'PHONE NUMBER', value: phone),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: InfoField(label: 'LOCATION', value: location),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
