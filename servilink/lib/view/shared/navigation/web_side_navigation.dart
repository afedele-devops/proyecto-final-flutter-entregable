import 'package:flutter/material.dart';

import 'package:servilink/core/navigation/route_names.dart';
import 'package:servilink/core/theme/app_colors.dart';
import 'package:servilink/core/theme/app_typography.dart';

class WebSideNavigation extends StatelessWidget {
  const WebSideNavigation({
    required this.path,
    required this.isClient,
    required this.onNavigate,
    super.key,
  });

  final String path;
  final bool isClient;
  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context) {
    final items = isClient
        ? const [
            _SideItem(Icons.home_outlined, 'Inicio', RouteNames.clientHome),
            _SideItem(Icons.search, 'Buscar', RouteNames.clientProviders),
            _SideItem(
              Icons.list_alt_outlined,
              'Solicitudes',
              RouteNames.clientServiceOrders,
            ),
            _SideItem(Icons.person_outline, 'Perfil', RouteNames.clientProfile),
          ]
        : const [
            _SideItem(Icons.home_outlined, 'Inicio', RouteNames.providerHome),
            _SideItem(
              Icons.list_alt_outlined,
              'Solicitudes',
              RouteNames.providerServiceOrders,
            ),
            _SideItem(Icons.history, 'Historial', RouteNames.providerHistory),
            _SideItem(
              Icons.person_outline,
              'Perfil',
              RouteNames.providerProfile,
            ),
          ];

    return Container(
      width: 240,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(right: BorderSide(color: AppColors.border)),
      ),
      child: Material(
        color: AppColors.surface,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 20, 16, 22),
                child: Row(
                  children: [
                    Image.asset(
                      'assets/images/servilink-mark.png',
                      width: 36,
                      height: 36,
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'ServiLink',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: AppTypography.titleSmall,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Divider(height: 1, color: AppColors.border),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    for (final item in items)
                      _NavigationItem(
                        item: item,
                        selected: _matches(path, item.route),
                        onNavigate: onNavigate,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool _matches(String currentPath, String route) =>
      currentPath == route ||
      (route == RouteNames.providerProfile &&
          currentPath == RouteNames.providerRatings) ||
      (route != RouteNames.clientHome &&
          route != RouteNames.providerHome &&
          currentPath.startsWith('$route/'));
}

class _SideItem {
  const _SideItem(this.icon, this.label, this.route);

  final IconData icon;
  final String label;
  final String route;
}

class _NavigationItem extends StatelessWidget {
  const _NavigationItem({
    required this.item,
    required this.selected,
    required this.onNavigate,
  });

  final _SideItem item;
  final bool selected;
  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.brandBlue : AppColors.textSecondary;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: Material(
        color: selected
            ? AppColors.selectedNavigationBackground
            : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => onNavigate(item.route),
          child: SizedBox(
            height: 48,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: [
                  Icon(item.icon, size: 19, color: color),
                  const SizedBox(width: 14),
                  Text(
                    item.label,
                    style: TextStyle(
                      color: selected ? AppColors.brandBlue : AppColors.primary,
                      fontSize: AppTypography.body,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
