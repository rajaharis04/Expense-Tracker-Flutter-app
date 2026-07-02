// ============================================================
// HOME SCREEN — Main dashboard with balance & recent transactions
// Bottom navigation hosts: Home, Summary, Search, Profile
// ============================================================

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../app/routes.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/transaction_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../widgets/common/empty_state_widget.dart';
import '../../widgets/summary/balance_card.dart';
import '../../widgets/transaction/transaction_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() {
    final userId = context.read<AuthProvider>().currentUser?.id;
    if (userId != null) {
      context.read<TransactionProvider>().loadTransactions(userId);
    }
  }

  void _onNavTap(int index) {
    setState(() => _currentIndex = index);
    switch (index) {
      case 0:
        break; // already on home
      case 1:
        context.push(AppRoutes.summary);
        setState(() => _currentIndex = 0);
        break;
      case 2:
        context.push(AppRoutes.search);
        setState(() => _currentIndex = 0);
        break;
      case 3:
        context.push(AppRoutes.profile);
        setState(() => _currentIndex = 0);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async => _loadData(),
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            slivers: [
              // ── Header ──────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSizes.pagePadding,
                    AppSizes.md,
                    AppSizes.pagePadding,
                    0,
                  ),
                  child: _buildHeader(),
                ),
              ),

              // ── Balance Card ─────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSizes.pagePadding,
                    AppSizes.lg,
                    AppSizes.pagePadding,
                    0,
                  ),
                  child: Consumer<TransactionProvider>(
                    builder: (_, tx, __) => BalanceCard(
                      totalBalance: tx.netBalance,
                      totalIncome: tx.thisMonthIncome,
                      totalExpense: tx.thisMonthExpense,
                      period: 'This Month',
                    ),
                  ),
                ),
              ),

              // ── Quick Action Buttons ─────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSizes.pagePadding,
                    AppSizes.lg,
                    AppSizes.pagePadding,
                    0,
                  ),
                  child: _buildQuickActions(),
                ),
              ),

              // ── Recent Transactions heading ───────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSizes.pagePadding,
                    AppSizes.lg,
                    AppSizes.pagePadding,
                    AppSizes.sm,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Recent Transactions',
                        style: TextStyle(
                          fontSize: AppSizes.fontLg,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.push(AppRoutes.search),
                        child: const Text('View All'),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Transactions List ─────────────────────────
              Consumer<TransactionProvider>(
                builder: (_, txProvider, __) {
                  if (txProvider.isLoading) {
                    return const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(AppSizes.xl),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    );
                  }

                  final transactions = txProvider.transactions;

                  if (transactions.isEmpty) {
                    return SliverToBoxAdapter(
                      child: EmptyStateWidget(
                        icon: Icons.receipt_long_rounded,
                        title: 'No Transactions Yet',
                        subtitle: 'Add your first income or expense\nto get started!',
                        actionLabel: 'Add Transaction',
                        onAction: () => context.push(AppRoutes.addTransaction),
                      ),
                    );
                  }

                  // Show max 10 recent transactions on home
                  final recent = transactions.take(10).toList();
                  return SliverList.separated(
                    itemCount: recent.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: AppSizes.sm),

                    itemBuilder: (context, index) {
                      final tx = recent[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.pagePadding,
                        ),
                        child: TransactionCard(
                          transaction: tx,
                          onTap: () => _onTransactionTap(tx),
                          onDelete: () => _onDeleteTransaction(tx.id),
                        ),
                      );
                    },
                  );
                },
              ),

              const SliverToBoxAdapter(
                child: SizedBox(height: AppSizes.xxl),
              ),
            ],
          ),
        ),
      ),

      // ── FAB ─────────────────────────────────────────────
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await context.push(AppRoutes.addTransaction);
          _loadData();
        },
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.add_rounded, size: 28),
      ),

      // ── Bottom Navigation ─────────────────────────────
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  // ── Header with greeting ─────────────────────────────────
  Widget _buildHeader() {
    return Consumer<AuthProvider>(
      builder: (_, auth, __) {
        final name = auth.currentUser?.name ?? 'User';
        final firstName = name.split(' ').first;
        final now = DateTime.now();

        return Row(
          children: [
            // Avatar
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryDark],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              ),
              child: Center(
                child: Text(
                  firstName[0].toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: AppSizes.fontLg,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSizes.md),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hello, $firstName 👋',
                    style: const TextStyle(
                      fontSize: AppSizes.fontLg,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    DateFormatter.formatFull(now),
                    style: const TextStyle(
                      fontSize: AppSizes.fontSm,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            // Notification bell (decorative)
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                border: Border.all(color: AppColors.border),
              ),
              child: const Icon(
                Icons.notifications_outlined,
                color: AppColors.textSecondary,
                size: AppSizes.iconMd,
              ),
            ),
          ],
        );
      },
    );
  }

  // ── Quick action buttons ──────────────────────────────────
  Widget _buildQuickActions() {
    return Row(
      children: [
        Expanded(
          child: _QuickActionButton(
            label: 'Add Income',
            icon: Icons.arrow_downward_rounded,
            color: AppColors.income,
            bgColor: AppColors.incomeLight,
            onTap: () async {
              await context.push(AppRoutes.addTransaction, extra: 'income');
              _loadData();
            },
          ),
        ),
        const SizedBox(width: AppSizes.md),
        Expanded(
          child: _QuickActionButton(
            label: 'Add Expense',
            icon: Icons.arrow_upward_rounded,
            color: AppColors.expense,
            bgColor: AppColors.expenseLight,
            onTap: () async {
              await context.push(AppRoutes.addTransaction, extra: 'expense');
              _loadData();
            },
          ),
        ),
        const SizedBox(width: AppSizes.md),
        Expanded(
          child: _QuickActionButton(
            label: 'Summary',
            icon: Icons.bar_chart_rounded,
            color: AppColors.primary,
            bgColor: AppColors.primaryContainer,
            onTap: () => context.push(AppRoutes.summary),
          ),
        ),
      ],
    );
  }

  // ── Bottom Navigation Bar ─────────────────────────────────
  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onNavTap,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart_outlined),
            activeIcon: Icon(Icons.bar_chart_rounded),
            label: 'Summary',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search_outlined),
            activeIcon: Icon(Icons.search_rounded),
            label: 'Search',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline_rounded),
            activeIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  void _onTransactionTap(TransactionModel tx) async {
    await context.push(AppRoutes.editTransaction, extra: tx);
    _loadData();
  }

  void _onDeleteTransaction(String id) async {
    final txProvider = context.read<TransactionProvider>();
    await txProvider.deleteTransaction(id);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Transaction deleted')),
      );
    }
  }
}

// ── Quick Action Button ───────────────────────────────────
class _QuickActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final Color bgColor;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.bgColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: AppSizes.md,
          horizontal: AppSizes.sm,
        ),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          border: Border.all(color: color.withAlpha(40)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: AppSizes.iconMd),
            const SizedBox(height: AppSizes.xs),
            Text(
              label,
              style: TextStyle(
                fontSize: AppSizes.fontXs,
                color: color,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
