import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import 'package:servilink/core/model/profile_model.dart';
import 'package:servilink/core/navigation/route_names.dart';
import 'package:servilink/core/theme/app_colors.dart';
import 'package:servilink/core/theme/app_typography.dart';

class ClientBottomNavigationBar extends StatelessWidget {
  const ClientBottomNavigationBar({
    super.key,
    this.profile,
    this.selectedRoute,
  });

  final ProfileModel? profile;
  final String? selectedRoute;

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
          _item(context, Icons.home_outlined, 'Inicio', RouteNames.clientHome),
          _item(context, Icons.search, 'Buscar', RouteNames.clientProviders),
          _item(
            context,
            Icons.list_alt_outlined,
            'Solicitudes',
            RouteNames.clientServiceOrders,
          ),
          _item(
            context,
            Icons.person_outline,
            'Perfil',
            RouteNames.clientProfile,
          ),
        ],
      ),
    );
  }

  Widget _item(
    BuildContext context,
    IconData icon,
    String label,
    String route,
  ) {
    final selected = route == selectedRoute;
    final color = selected ? AppColors.brandBlue : AppColors.textSecondary;
    final useLargeMobileText = MediaQuery.sizeOf(context).width >= 600;
    return Expanded(
      child: InkWell(
        onTap: () => context.go(route, extra: profile),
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
