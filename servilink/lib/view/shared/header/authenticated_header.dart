import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:servilink/core/model/profile_model.dart';
import 'package:servilink/core/theme/app_colors.dart';
import 'package:servilink/core/theme/app_typography.dart';

class AuthenticatedHeader extends StatelessWidget {
  const AuthenticatedHeader({
    super.key,
    this.profile,
    this.showBack = false,
    this.fallbackInitials = 'ML',
  });

  final ProfileModel? profile;
  final bool showBack;
  final String fallbackInitials;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.fromLTRB(20, 20, 20, 0),
    height: 56,
    padding: const EdgeInsets.symmetric(horizontal: 14),
    decoration: BoxDecoration(border: Border.all(color: AppColors.border)),
    child: Row(
      children: [
        if (showBack) ...[
          Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              color: AppColors.avatarBackground,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              tooltip: 'Volver',
              onPressed: () => context.pop(),
              icon: const Icon(Icons.arrow_back, color: AppColors.primary),
              padding: EdgeInsets.zero,
            ),
          ),
          const SizedBox(width: 10),
        ],
        if (!kIsWeb) ...[
          Image.asset(
            'assets/images/servilink-mark.png',
            width: 36,
            height: 36,
          ),
          const SizedBox(width: 14),
          const Text(
            'ServiLink',
            style: TextStyle(
              color: AppColors.primary,
              fontSize: AppTypography.titleSmall,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
        const Spacer(),
        const Icon(Icons.notifications_none, color: AppColors.textSecondary),
        const SizedBox(width: 18),
        CircleAvatar(
          radius: 21,
          backgroundColor: AppColors.avatarBackground,
          child: Text(
            profile == null
                ? fallbackInitials
                : '${_initial(profile!.firstName)}${_initial(profile!.lastName)}',
            style: const TextStyle(
              color: AppColors.brandBlue,
              fontSize: AppTypography.captionEmphasis,
            ),
          ),
        ),
      ],
    ),
  );
}

String _initial(String value) => value.isEmpty ? '' : value[0].toUpperCase();
