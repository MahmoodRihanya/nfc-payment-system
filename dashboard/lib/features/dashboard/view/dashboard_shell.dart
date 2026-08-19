import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../../auth/cubit/auth_cubit.dart';
import '../../auth/cubit/auth_state.dart';
import '../../branches/view/branches_screen.dart';
import '../../cards/view/cards_screen.dart';
import '../../cashiers/view/cashiers_screen.dart';
import '../../settings/view/settings_screen.dart';
import '../../super_admin/view/super_admin_screen.dart';
import '../../transactions/view/transactions_screen.dart';

enum DashboardSection {
  branches,
  cards,
  cashiers,
  transactions,
  settings,
  superAdmin,
}

class DashboardShell extends StatefulWidget {
  const DashboardShell({super.key});

  @override
  State<DashboardShell> createState() => _DashboardShellState();
}

class _DashboardShellState extends State<DashboardShell> {
  DashboardSection _selected = DashboardSection.cards;

  static const _baseItems = [
    (DashboardSection.cards, Icons.credit_card_outlined, 'البطاقات'),
    (DashboardSection.transactions, Icons.receipt_long_outlined, 'العمليات'),
    (DashboardSection.settings, Icons.settings_outlined, 'الإعدادات'),
  ];

  /// "الفروع" و"إدارة المدراء" خاصتين بـ Super Admin بس — مدير الفرع
  /// العادي مرتبط بفرع واحد أصلاً (مُحدَّد وقت إنشاء حسابه)، فما له داعي
  /// يشوف قائمة كل الفروع أو ينشئ فروع جديدة.
  /// "إدارة الكاشير" بالعكس تماماً — خاصة بمدير الفرع بس (كل كاشير مرتبط
  /// بفرع واحد محدد، وSuper Admin مش مرتبط بأي فرع أصلاً فما ينفعه هالقسم).
  List<(DashboardSection, IconData, String)> _navItems(bool isSuperAdmin) {
    if (isSuperAdmin) {
      return [
        (DashboardSection.branches, Icons.store_outlined, 'الفروع'),
        ..._baseItems,
        (
          DashboardSection.superAdmin,
          Icons.admin_panel_settings_outlined,
          'إدارة المدراء',
        ),
      ];
    }
    return [
      (DashboardSection.cashiers, Icons.groups_outlined, 'إدارة الكاشير'),
      ..._baseItems,
    ];
  }

  Widget _buildContent() {
    switch (_selected) {
      case DashboardSection.branches:
        return const BranchesScreen();
      case DashboardSection.cards:
        return const CardsScreen();
      case DashboardSection.cashiers:
        return const CashiersScreen();
      case DashboardSection.transactions:
        return const TransactionsScreen();
      case DashboardSection.settings:
        return const SettingsScreen();
      case DashboardSection.superAdmin:
        return const SuperAdminScreen();
    }
  }

  Widget _placeholder() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.construction_rounded,
            size: 56,
            color: AppColors.grey.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 12),
          const Text(
            'هذا القسم قيد الإنشاء',
            style: TextStyle(color: AppColors.grey, fontSize: 15),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;
    final email = authState is AuthAuthenticated ? authState.email : '';
    final isSuperAdmin =
        authState is AuthAuthenticated && authState.role == DashboardRole.superAdmin;

    return Scaffold(
      body: Row(
        children: [
          // --- Sidebar ---
          Container(
            width: 250,
            color: AppColors.sidebarBg,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 28),
                  child: Column(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.08),
                          border: Border.all(color: AppColors.eagleGold, width: 1.5),
                        ),
                        child: const Icon(
                          Icons.dashboard_rounded,
                          color: AppColors.eagleGold,
                          size: 26,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'لوحة التحكم',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      if (isSuperAdmin)
                        Container(
                          margin: const EdgeInsets.only(top: 6),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.eagleGold.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'مدير النظام',
                            style: TextStyle(
                              color: AppColors.eagleGold,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const Divider(color: Colors.white12, height: 1),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    children: _navItems(isSuperAdmin).map((item) {
                      final (section, icon, label) = item;
                      final isActive = _selected == section;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Material(
                          color: isActive
                              ? AppColors.eagleGold.withValues(alpha: 0.15)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () => setState(() => _selected = section),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    icon,
                                    size: 20,
                                    color: isActive
                                        ? AppColors.eagleGold
                                        : Colors.white70,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    label,
                                    style: TextStyle(
                                      color: isActive
                                          ? AppColors.eagleGold
                                          : Colors.white70,
                                      fontWeight: isActive
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const Divider(color: Colors.white12, height: 1),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          email,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.logout,
                          color: Colors.white70,
                          size: 20,
                        ),
                        tooltip: 'تسجيل خروج',
                        onPressed: () => context.read<AuthCubit>().logout(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // --- Content ---
          Expanded(
            child: Container(
              color: AppColors.offWhite,
              padding: const EdgeInsets.all(32),
              child: _buildContent(),
            ),
          ),
        ],
      ),
    );
  }
}
