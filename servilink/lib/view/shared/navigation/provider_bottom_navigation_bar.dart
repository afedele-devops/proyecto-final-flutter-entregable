import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import 'package:servilink/core/model/profile_model.dart';
import 'package:servilink/core/navigation/route_names.dart';
import 'package:servilink/core/theme/app_colors.dart';
import 'package:servilink/core/theme/app_typography.dart';

class ProviderBottomNavigationBar extends StatelessWidget {
  const ProviderBottomNavigationBar({
    required this.profile,
    required this.selected,
    super.key,
  });

  final ProfileModel? profile;
  final String selected;

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 17),
      height: 52,
      decoration: BoxDecoration(border: Border.all(color: AppColors.border)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Item(
            icon: Icons.home_outlined,
            label: 'Inicio',
            route: RouteNames.providerHome,
            profile: profile,
            selected: selected,
          ),
          _Item(
            icon: Icons.list_alt_outlined,
            label: 'Solicitudes',
            route: RouteNames.providerServiceOrders,
            profile: profile,
            selected: selected,
          ),
          _Item(
            icon: Icons.history,
            label: 'Historial',
            route: RouteNames.providerHistory,
            profile: profile,
            selected: selected,
          ),
          _Item(
            icon: Icons.person_outline,
            label: 'Perfil',
            route: RouteNames.providerProfile,
            profile: profile,
            selected: selected,
          ),
        ],
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({
    required this.icon,
    required this.label,
    required this.route,
    required this.profile,
    required this.selected,
  });
  final IconData icon;
  final String label;
  final String route;
  final ProfileModel? profile;
  final String selected;

  @override
  Widget build(BuildContext context) {
    final active = selected == route;
    final color = active ? AppColors.brandBlue : AppColors.textSecondary;
    final useLargeMobileText = MediaQuery.sizeOf(context).width >= 600;
    return Expanded(
      child: InkWell(
        onTap: active ? null : () => context.go(route, extra: profile),
        child: SizedBox.expand(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: useLargeMobileText ? 18 : 16, color: color),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontSize: useLargeMobileText
                      ? AppTypography.captionEmphasis
                      : AppTypography.navigationLabel,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
