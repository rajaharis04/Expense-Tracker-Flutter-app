// ============================================================
// SUMMARY SCREEN — Monthly financial summary with chart
// ============================================================

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/category_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/transaction_provider.dart';

class SummaryScreen extends StatefulWidget {
  const SummaryScreen({super.key});

  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen> {
  List<Map<String, dynamic>> _monthlySummary = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSummary();
  }

  Future<void> _loadSummary() async {
    final userId = context.read<AuthProvider>().currentUser?.id;
    if (userId != null) {
      final txProvider = context.read<TransactionProvider>();
      final data = await txProvider.getMonthlySummary(userId);
      if (mounted) {
        setState(() {
          _monthlySummary = data;
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Monthly Summary'),
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            )
          : RefreshIndicator(
              color: AppColors.primary,
              onRefresh: _loadSummary,
              child: ListView(
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                padding: const EdgeInsets.all(AppSizes.pagePadding),
                children: [
                  // ── This Month Overview Card ──────────────
                  _buildThisMonthCard(),
                  const SizedBox(height: AppSizes.lg),

                  // ── Bar Chart ─────────────────────────────
                  if (_monthlySummary.isNotEmpty) ...[
                    const Text(
                      'Last 6 Months',
                      style: TextStyle(
                        fontSize: AppSizes.fontLg,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSizes.md),
                    _buildBarChart(),
                    const SizedBox(height: AppSizes.lg),
                  ],

                  // ── Category Breakdown ────────────────────
                  _buildCategoryBreakdown(),
                  const SizedBox(height: AppSizes.lg),

                  // ── Monthly History ───────────────────────
                  if (_monthlySummary.isNotEmpty) ...[
                    const Text(
                      'Monthly History',
                      style: TextStyle(
                        fontSize: AppSizes.fontLg,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSizes.md),
                    ..._monthlySummary.map(_buildMonthRow),
                  ],

                  const SizedBox(height: AppSizes.xxl),
                ],
              ),
            ),
    );
  }

  // ── This Month Card ───────────────────────────────────────
  Widget _buildThisMonthCard() {
    return Consumer<TransactionProvider>(
      builder: (_, tx, __) {
        final balance = tx.netBalance;
        final income = tx.thisMonthIncome;
        final expense = tx.thisMonthExpense;

        return Container(
          padding: const EdgeInsets.all(AppSizes.lg),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF5DB8FF), Color(0xFF3A9FE8)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(AppSizes.radiusXl),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withAlpha(60),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Net Balance',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 4),
              Text(
                CurrencyFormatter.format(balance),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: AppSizes.fontDisplay,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: AppSizes.md),
              Row(
                children: [
                  Expanded(
                    child: _SummaryStatChip(
                      label: 'Income',
                      value: CurrencyFormatter.formatCompact(income),
                      icon: Icons.arrow_downward_rounded,
                      color: const Color(0xFF81C784),
                    ),
                  ),
                  const SizedBox(width: AppSizes.md),
                  Expanded(
                    child: _SummaryStatChip(
                      label: 'Expense',
                      value: CurrencyFormatter.formatCompact(expense),
                      icon: Icons.arrow_upward_rounded,
                      color: const Color(0xFFEF9A9A),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  // ── Bar Chart ─────────────────────────────────────────────
  Widget _buildBarChart() {
    // Take last 6 months, reversed to show oldest → newest
    final data = _monthlySummary.take(6).toList().reversed.toList();

    return Container(
      height: 220,
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(color: AppColors.border),
      ),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: data.fold<double>(
                0,
                (max, m) {
                  final income = (m['total_income'] as num?)?.toDouble() ?? 0;
                  final expense = (m['total_expense'] as num?)?.toDouble() ?? 0;
                  return [max, income, expense].reduce(
                    (a, b) => a > b ? a : b,
                  );
                },
              ) *
              1.2,
          barTouchData: BarTouchData(enabled: false),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, _) {
                  final index = value.toInt();
                  if (index < 0 || index >= data.length) {
                    return const SizedBox.shrink();
                  }
                  final monthStr = data[index]['month'] as String;
                  final date = DateTime.parse('$monthStr-01');
                  return Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      DateFormat('MMM').format(date),
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                },
              ),
            ),
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (_) => FlLine(
              color: AppColors.border,
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          barGroups: List.generate(data.length, (index) {
            final income =
                (data[index]['total_income'] as num?)?.toDouble() ?? 0;
            final expense =
                (data[index]['total_expense'] as num?)?.toDouble() ?? 0;

            return BarChartGroupData(
              x: index,
              barsSpace: 4,
              barRods: [
                BarChartRodData(
                  toY: income,
                  color: AppColors.income,
                  width: 10,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(4),
                  ),
                ),
                BarChartRodData(
                  toY: expense,
                  color: AppColors.expense,
                  width: 10,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(4),
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  // ── Category Breakdown (this month) ──────────────────────
  Widget _buildCategoryBreakdown() {
    return Consumer<TransactionProvider>(
      builder: (_, tx, __) {
        final thisMonthExpenses =
            tx.thisMonthTransactions.where((t) => t.isExpense).toList();

        if (thisMonthExpenses.isEmpty) {
          return const SizedBox.shrink();
        }

        // Group by category
        final Map<String, double> catTotals = {};
        for (final t in thisMonthExpenses) {
          catTotals[t.category] = (catTotals[t.category] ?? 0) + t.amount;
        }

        final sorted = catTotals.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));

        final totalExpense = sorted.fold<double>(0, (s, e) => s + e.value);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Expense by Category',
              style: TextStyle(
                fontSize: AppSizes.fontLg,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSizes.md),
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                border: Border.all(color: AppColors.border),
              ),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: sorted.length,
                separatorBuilder: (_, __) => const Divider(
                  height: 1,
                  indent: AppSizes.md,
                  endIndent: AppSizes.md,
                ),
                itemBuilder: (context, index) {
                  final entry = sorted[index];
                  final cat = AppCategories.findById(entry.key);
                  final percentage = totalExpense > 0
                      ? (entry.value / totalExpense * 100)
                      : 0.0;

                  return Padding(
                    padding: const EdgeInsets.all(AppSizes.md),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: cat.color.withAlpha(25),
                            borderRadius:
                                BorderRadius.circular(AppSizes.radiusSm),
                          ),
                          child: Icon(cat.icon, color: cat.color, size: 18),
                        ),
                        const SizedBox(width: AppSizes.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    cat.name,
                                    style: const TextStyle(
                                      fontSize: AppSizes.fontSm,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    CurrencyFormatter.format(entry.value),
                                    style: const TextStyle(
                                      fontSize: AppSizes.fontSm,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.expense,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(100),
                                child: LinearProgressIndicator(
                                  value: percentage / 100,
                                  backgroundColor: AppColors.border,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    cat.color,
                                  ),
                                  minHeight: 4,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${percentage.toStringAsFixed(1)}%',
                                style: const TextStyle(
                                  fontSize: AppSizes.fontXs,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  // ── Monthly History Row ───────────────────────────────────
  Widget _buildMonthRow(Map<String, dynamic> data) {
    final monthStr = data['month'] as String;
    final income = (data['total_income'] as num?)?.toDouble() ?? 0;
    final expense = (data['total_expense'] as num?)?.toDouble() ?? 0;
    final net = income - expense;

    final date = DateTime.parse('$monthStr-01');

    return Container(
      margin: const EdgeInsets.only(bottom: AppSizes.sm),
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primaryContainer,
              borderRadius: BorderRadius.circular(AppSizes.radiusSm),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  DateFormat('MMM').format(date),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                Text(
                  DateFormat('yy').format(date),
                  style: const TextStyle(
                    fontSize: 9,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSizes.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormatter.formatMonthYear(date),
                  style: const TextStyle(
                    fontSize: AppSizes.fontMd,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Income: ${CurrencyFormatter.formatCompact(income)} · Exp: ${CurrencyFormatter.formatCompact(expense)}',
                  style: const TextStyle(
                    fontSize: AppSizes.fontXs,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${net >= 0 ? '+' : ''}${CurrencyFormatter.formatCompact(net)}',
            style: TextStyle(
              fontSize: AppSizes.fontMd,
              fontWeight: FontWeight.w700,
              color: net >= 0 ? AppColors.income : AppColors.expense,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Summary Stat Chip ─────────────────────────────────────
class _SummaryStatChip extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryStatChip({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.md,
        vertical: AppSizes.sm,
      ),
      decoration: BoxDecoration(
        color: Colors.white24,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: AppSizes.sm),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white60,
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: AppSizes.fontMd,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
