// ============================================================
// SEARCH SCREEN — Search & filter all transactions
// Fixed: keyboard overflow by wrapping empty state in scroll view
// ============================================================

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../app/routes.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../models/category_model.dart';
import '../../models/transaction_model.dart';
import '../../providers/transaction_provider.dart';
import '../../widgets/common/empty_state_widget.dart';
import '../../widgets/transaction/transaction_card.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    // Auto-open keyboard when entering search screen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Use viewInsets.bottom to detect keyboard height
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      // resizeToAvoidBottomInset shrinks the body when keyboard opens
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: const Text('Search'),
        leading: IconButton(
          onPressed: () {
            context.read<TransactionProvider>().clearFilters();
            context.pop();
          },
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: GestureDetector(
        // Dismiss keyboard when tapping outside the text field
        onTap: () => FocusScope.of(context).unfocus(),
        behavior: HitTestBehavior.translucent,
        child: Column(
          children: [
            // ── Search Bar ──────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.pagePadding,
                AppSizes.sm,
                AppSizes.pagePadding,
                AppSizes.sm,
              ),
              child: Consumer<TransactionProvider>(
                builder: (_, tx, __) => TextField(
                  controller: _searchController,
                  focusNode: _searchFocusNode,
                  onChanged: (q) {
                    tx.search(q);
                    // Rebuild to show/hide clear button
                    setState(() {});
                  },
                  style: const TextStyle(
                    fontSize: AppSizes.fontMd,
                    color: AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Search by description or category...',
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppColors.textSecondary,
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              tx.search('');
                              setState(() {});
                            },
                            icon: const Icon(
                              Icons.close_rounded,
                              color: AppColors.textSecondary,
                            ),
                          )
                        : null,
                  ),
                ),
              ),
            ),

            // ── Filter Chips (horizontal scroll) ────────────
            _buildFilterRow(),

            // ── Results count row ────────────────────────────
            Consumer<TransactionProvider>(
              builder: (_, tx, __) {
                final count = tx.filteredTransactions.length;
                return Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSizes.pagePadding,
                    AppSizes.xs,
                    AppSizes.pagePadding,
                    AppSizes.xs,
                  ),
                  child: Row(
                    children: [
                      Text(
                        '$count result${count != 1 ? 's' : ''} found',
                        style: const TextStyle(
                          fontSize: AppSizes.fontSm,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Spacer(),
                      if (tx.hasActiveFilter)
                        TextButton.icon(
                          onPressed: () {
                            _searchController.clear();
                            tx.clearFilters();
                            setState(() {});
                          },
                          icon:
                              const Icon(Icons.filter_alt_off_rounded, size: 16),
                          label: const Text('Clear'),
                          style: TextButton.styleFrom(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 8),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),

            const Divider(height: 1),

            // ── Transaction List / Empty State ───────────────
            // KEY FIX: Expanded wraps the list area.
            // When empty state is shown, it is wrapped in a SingleChildScrollView
            // so it can shrink properly when keyboard is open — preventing overflow.
            Expanded(
              child: Consumer<TransactionProvider>(
                builder: (_, tx, __) {
                  final results = tx.filteredTransactions;

                  if (results.isEmpty) {
                    // ✅ FIX: Wrap EmptyStateWidget in SingleChildScrollView
                    // so the fixed-height content doesn't overflow when keyboard opens
                    return SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.only(bottom: bottomInset),
                      child: EmptyStateWidget(
                        icon: _searchController.text.isNotEmpty
                            ? Icons.search_off_rounded
                            : Icons.receipt_long_rounded,
                        title: _searchController.text.isNotEmpty
                            ? 'No Results Found'
                            : 'Search Transactions',
                        subtitle: _searchController.text.isNotEmpty
                            ? 'Try different keywords or\nadjust your filters'
                            : 'Type to search by description\nor tap a filter chip above',
                        actionLabel: _searchController.text.isNotEmpty
                            ? 'Add Transaction'
                            : null,
                        onAction: _searchController.text.isNotEmpty
                            ? () => context.push(AppRoutes.addTransaction)
                            : null,
                      ),
                    );
                  }

                  return ListView.separated(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      AppSizes.pagePadding,
                      AppSizes.sm,
                      AppSizes.pagePadding,
                      // Extra bottom padding so last item isn't hidden by keyboard
                      bottomInset + AppSizes.md,
                    ),
                    itemCount: results.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: AppSizes.sm),
                    itemBuilder: (context, index) {
                      final transaction = results[index];
                      return TransactionCard(
                        transaction: transaction,
                        onTap: () => _onTransactionTap(transaction),
                        onDelete: () =>
                            _onDeleteTransaction(transaction.id),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Horizontal filter chips row ──────────────────────────
  Widget _buildFilterRow() {
    return Consumer<TransactionProvider>(
      builder: (_, tx, __) {
        return SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.pagePadding,
            ),
            children: [
              // Type filter chips
              _FilterChip(
                label: 'All',
                isSelected: tx.filterType.isEmpty,
                onTap: () => tx.setTypeFilter(''),
              ),
              const SizedBox(width: AppSizes.sm),
              _FilterChip(
                label: 'Income',
                isSelected: tx.filterType == 'income',
                color: AppColors.income,
                onTap: () => tx.setTypeFilter(
                  tx.filterType == 'income' ? '' : 'income',
                ),
              ),
              const SizedBox(width: AppSizes.sm),
              _FilterChip(
                label: 'Expense',
                isSelected: tx.filterType == 'expense',
                color: AppColors.expense,
                onTap: () => tx.setTypeFilter(
                  tx.filterType == 'expense' ? '' : 'expense',
                ),
              ),
              const SizedBox(width: AppSizes.sm),

              // Divider
              Center(
                child: Container(
                  width: 1,
                  height: 22,
                  color: AppColors.border,
                  margin: const EdgeInsets.symmetric(horizontal: AppSizes.xs),
                ),
              ),
              const SizedBox(width: AppSizes.xs),

              // Category filter chips
              ...AppCategories.all.map((cat) {
                final isSelected = tx.filterCategory == cat.id;
                return Padding(
                  padding: const EdgeInsets.only(right: AppSizes.sm),
                  child: _FilterChip(
                    label: cat.name.split(' ').first,
                    isSelected: isSelected,
                    color: cat.color,
                    onTap: () => tx.setCategoryFilter(
                      isSelected ? '' : cat.id,
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  void _onTransactionTap(TransactionModel tx) async {
    FocusScope.of(context).unfocus();
    await context.push(AppRoutes.editTransaction, extra: tx);
  }

  void _onDeleteTransaction(String id) async {
    await context.read<TransactionProvider>().deleteTransaction(id);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Transaction deleted')),
      );
    }
  }
}

// ── Animated Filter Chip ─────────────────────────────────
class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Color? color;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final chipColor = color ?? AppColors.primary;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeInOut,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.md,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          color: isSelected ? chipColor.withAlpha(25) : AppColors.surface,
          borderRadius: BorderRadius.circular(AppSizes.radiusFull),
          border: Border.all(
            color: isSelected ? chipColor : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: AppSizes.fontSm,
            fontWeight: FontWeight.w600,
            color: isSelected ? chipColor : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
