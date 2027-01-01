import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'wallet_badge.dart';

class NavTabItem {
  final String label;
  final IconData icon;

  const NavTabItem({required this.label, required this.icon});
}

const List<NavTabItem> appNavItems = [
  NavTabItem(label: 'Beranda', icon: Icons.home_outlined),
  NavTabItem(label: 'Riwayat', icon: Icons.receipt_long_outlined),
  NavTabItem(label: 'Target', icon: Icons.track_changes_outlined),
  NavTabItem(label: 'Tambah', icon: Icons.add_circle_outline),
  NavTabItem(label: 'Profil', icon: Icons.person_outline),
];

class ResponsiveShell extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTabSelected;
  final Widget child;
  final bool isOnlineApi;
  final int transactionCount;

  const ResponsiveShell({
    super.key,
    required this.currentIndex,
    required this.onTabSelected,
    required this.child,
    this.isOnlineApi = true,
    this.transactionCount = 0,
  });

  static const double desktopBreakpoint = 768.0;

  @override
  Widget build(BuildContext context) {
    final c = context.sakuColors;
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= desktopBreakpoint;

    if (isDesktop) {
      return Scaffold(
        backgroundColor: c.bg,
        body: Row(
          children: [
            _DesktopSidebarRail(
              currentIndex: currentIndex,
              onTabSelected: onTabSelected,
              isOnlineApi: isOnlineApi,
              transactionCount: transactionCount,
            ),
            Expanded(
              child: SafeArea(
                left: false,
                child: child,
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        bottom: false,
        child: child,
      ),
      bottomNavigationBar: _MobileBottomNav(
        currentIndex: currentIndex,
        onTabSelected: onTabSelected,
      ),
    );
  }
}

class _DesktopSidebarRail extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTabSelected;
  final bool isOnlineApi;
  final int transactionCount;

  const _DesktopSidebarRail({
    required this.currentIndex,
    required this.onTabSelected,
    required this.isOnlineApi,
    required this.transactionCount,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.sakuColors;

    return Container(
      width: 230,
      decoration: BoxDecoration(
        color: c.sidebar,
        border: Border(right: BorderSide(color: c.border)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const WalletBadge(size: 36),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ini Saku',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: c.text,
                    ),
                  ),
                  Text(
                    'Desktop App',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: c.sub,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 28),
          Expanded(
            child: ListView.separated(
              itemCount: appNavItems.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final item = appNavItems[index];
                final active = index == currentIndex;
                return InkWell(
                  onTap: () => onTabSelected(index),
                  borderRadius: BorderRadius.circular(AppRadius.control),
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: active ? AppColors.dollarLime : Colors.transparent,
                      borderRadius: BorderRadius.circular(AppRadius.control),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          item.icon,
                          size: 18,
                          color: active ? AppColors.darkBg : c.sub,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          item.label,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight:
                                active ? FontWeight.w700 : FontWeight.w600,
                            color: active ? AppColors.darkBg : c.sub,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: c.inner,
              borderRadius: BorderRadius.circular(AppRadius.control),
              border: Border.all(color: c.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  currentIndex == 1
                      ? 'Total Tercatat'
                      : 'Status Sinkronisasi',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: c.sub,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  currentIndex == 1
                      ? '$transactionCount Transaksi'
                      : (isOnlineApi
                          ? 'Online • Lokal & API'
                          : 'Offline • Cache Lokal'),
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: currentIndex == 1
                        ? c.text
                        : (isOnlineApi ? c.income : c.gold),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MobileBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTabSelected;

  const _MobileBottomNav({
    required this.currentIndex,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.sakuColors;

    return Container(
      decoration: BoxDecoration(
        color: c.card,
        border: Border(top: BorderSide(color: c.border)),
      ),
      padding: EdgeInsets.fromLTRB(
        10,
        8,
        10,
        MediaQuery.paddingOf(context).bottom + 10,
      ),
      child: Row(
        children: List.generate(appNavItems.length, (index) {
          final item = appNavItems[index];
          final active = index == currentIndex;
          return Expanded(
            child: InkWell(
              onTap: () => onTabSelected(index),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 2),
                decoration: BoxDecoration(
                  color: active ? AppColors.dollarLime : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      item.icon,
                      size: 18,
                      color: active ? AppColors.darkBg : c.sub,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                        color: active ? AppColors.darkBg : c.sub,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
