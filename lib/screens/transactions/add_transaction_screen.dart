// ============================================================
// ADD TRANSACTION SCREEN — Form to add income or expense
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/validators.dart';
import '../../models/category_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/custom_text_field.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _noteController = TextEditingController();

  late TabController _tabController;
  String _selectedType = 'expense';   // Default to expense
  CategoryModel? _selectedCategory;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(_onTabChanged);

    // Pre-select based on extra param if passed
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final extra = GoRouterState.of(context).extra;
      if (extra == 'income') {
        setState(() {
          _selectedType = 'income';
          _tabController.index = 0;
        });
      } else {
        setState(() {
          _selectedType = 'expense';
          _tabController.index = 1;
        });
      }
    });
  }

  void _onTabChanged() {
    if (!_tabController.indexIsChanging) return;
    setState(() {
      _selectedType = _tabController.index == 0 ? 'income' : 'expense';
      _selectedCategory = null; // reset category on type switch
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    _noteController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  // ── Pick date ─────────────────────────────────────────────
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: AppColors.surface,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  // ── Save transaction ──────────────────────────────────────
  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a category')),
      );
      return;
    }

    final userId = context.read<AuthProvider>().currentUser!.id;
    final txProvider = context.read<TransactionProvider>();

    final success = await txProvider.addTransaction(
      userId: userId,
      amount: double.parse(_amountController.text),
      type: _selectedType,
      category: _selectedCategory!.id,
      description: _descriptionController.text,
      note: _noteController.text.isEmpty ? null : _noteController.text,
      date: _selectedDate,
    );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Transaction added successfully!')),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = _selectedType == 'income'
        ? AppCategories.income
        : AppCategories.expense;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Transaction'),
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.close_rounded),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(AppSizes.pagePadding),
          children: [
            // ── Type Selector (Tabs) ────────────────────────
            Container(
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              ),
              child: TabBar(
                controller: _tabController,
                indicator: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(AppSizes.radiusMd - 2),
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                labelColor: Colors.white,
                unselectedLabelColor: AppColors.textSecondary,
                labelStyle: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: AppSizes.fontMd,
                ),
                tabs: const [
                  Tab(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.arrow_downward_rounded, size: 16),
                        SizedBox(width: 6),
                        Text('Income'),
                      ],
                    ),
                  ),
                  Tab(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.arrow_upward_rounded, size: 16),
                        SizedBox(width: 6),
                        Text('Expense'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSizes.lg),

            // ── Amount Field ────────────────────────────────
            CustomTextField(
              label: 'Amount (PKR)',
              hint: '0.00',
              controller: _amountController,
              prefixIcon: Icons.payments_outlined,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
              ],
              validator: Validators.validateAmount,
            ),
            const SizedBox(height: AppSizes.md),

            // ── Description Field ───────────────────────────
            CustomTextField(
              label: 'Description',
              hint: 'What was this for?',
              controller: _descriptionController,
              prefixIcon: Icons.description_outlined,
              validator: Validators.validateDescription,
            ),
            const SizedBox(height: AppSizes.md),

            // ── Date Picker ─────────────────────────────────
            CustomTextField(
              label: 'Date',
              controller: TextEditingController(
                text: DateFormatter.formatFull(_selectedDate),
              ),
              prefixIcon: Icons.calendar_today_outlined,
              readOnly: true,
              onTap: _pickDate,
              suffix: const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSizes.md),

            // ── Note Field ──────────────────────────────────
            CustomTextField(
              label: 'Note (Optional)',
              hint: 'Add any additional notes...',
              controller: _noteController,
              prefixIcon: Icons.sticky_note_2_outlined,
              maxLines: 2,
            ),
            const SizedBox(height: AppSizes.lg),

            // ── Category Selector ───────────────────────────
            const Text(
              'Category',
              style: TextStyle(
                fontSize: AppSizes.fontMd,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSizes.sm),
            _buildCategoryGrid(categories),
            const SizedBox(height: AppSizes.xl),

            // ── Save Button ─────────────────────────────────
            Consumer<TransactionProvider>(
              builder: (_, tx, __) => CustomButton(
                label: 'Save Transaction',
                isLoading: tx.isLoading,
                onPressed: _handleSave,
                icon: Icons.check_rounded,
              ),
            ),
            const SizedBox(height: AppSizes.xl),
          ],
        ),
      ),
    );
  }

  // ── Category Grid ─────────────────────────────────────────
  Widget _buildCategoryGrid(List<CategoryModel> categories) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: AppSizes.sm,
        mainAxisSpacing: AppSizes.sm,
        childAspectRatio: 0.85,
      ),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final cat = categories[index];
        final isSelected = _selectedCategory?.id == cat.id;

        return GestureDetector(
          onTap: () => setState(() => _selectedCategory = cat),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: isSelected
                  ? cat.color.withAlpha(30)
                  : AppColors.surface,
              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              border: Border.all(
                color: isSelected ? cat.color : AppColors.border,
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  cat.icon,
                  color: isSelected ? cat.color : AppColors.textSecondary,
                  size: AppSizes.iconMd,
                ),
                const SizedBox(height: 4),
                Text(
                  cat.name.split(' ').first, // Show first word for compact view
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? cat.color : AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
