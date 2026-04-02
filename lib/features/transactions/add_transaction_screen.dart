import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:personal_finance/core/theme/app_theme.dart';
import 'package:personal_finance/models/transaction_enums.dart';
import 'package:personal_finance/models/transaction_model.dart';
import 'package:personal_finance/features/transactions/transaction_repository.dart';
import 'package:personal_finance/features/auth/auth_provider.dart';


class AddTransactionScreen extends ConsumerStatefulWidget {
  final Transaction? transaction;
  const AddTransactionScreen({super.key, this.transaction});

  @override
  ConsumerState<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  
  TransactionType _type = TransactionType.expense;
  TransactionCategory _category = TransactionCategory.food;
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.transaction != null) {
      _amountController.text = widget.transaction!.amount.toStringAsFixed(0);
      _noteController.text = widget.transaction!.note ?? '';
      _type = widget.transaction!.type;
      _category = widget.transaction!.category;
      _selectedDate = widget.transaction!.date;
    }
  }

  bool get _isOtherSelected => 
    _category == TransactionCategory.otherExpense || 
    _category == TransactionCategory.otherIncome;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider);
    final currencySymbol = user?.currencySymbol ?? '₹';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.transaction != null 
              ? 'Edit Transaction' 
              : (_type == TransactionType.expense ? 'New Expense' : 'New Income'),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
        actions: [
          if (widget.transaction != null)
            IconButton(
              onPressed: () => _showDeleteConfirmation(context),
              icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.accentColor),
            ),
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    _buildTypeSelector(),
                    SizedBox(height: 40.h),
                    _buildHeroAmount(currencySymbol),
                    SizedBox(height: 48.h),
                    Text(
                      'Select Category',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16.sp),
                    ),
                    SizedBox(height: 16.h),
                    _buildCategoryGrid(),
                    SizedBox(height: 32.h),
                    _buildDatePicker(),
                    SizedBox(height: 16.h),
                    _buildNoteInput(),
                    SizedBox(height: 32.h),
                  ],
                ),
              ),
            ),
          ),
          _buildSaveButton(),
        ],
      ),
    );
  }

  Widget _buildTypeSelector() {
    return Center(
      child: Container(
        padding: EdgeInsets.all(6.w),
        width: 240.w,
        decoration: BoxDecoration(
          color: AppTheme.primaryColor.withOpacity(0.05),
          borderRadius: BorderRadius.circular(30.r),
        ),
        child: Row(
          children: [
            _buildTypeToggleItem(TransactionType.expense, 'Expense', AppTheme.accentColor),
            _buildTypeToggleItem(TransactionType.income, 'Income', AppTheme.secondaryColor),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeToggleItem(TransactionType type, String label, Color color) {
    final isSelected = _type == type;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _type = type;
            _category = type == TransactionType.income 
                ? TransactionCategory.salary 
                : TransactionCategory.food;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(vertical: 10.h),
          decoration: BoxDecoration(
            color: isSelected ? color : Colors.transparent,
            borderRadius: BorderRadius.circular(24.r),
            boxShadow: isSelected ? [
              BoxShadow(color: color.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))
            ] : [],
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13.sp,
                color: isSelected ? Colors.white : AppTheme.getMutedColor(context),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroAmount(String symbol) {
    return Column(
      children: [
        Text(
          'How much?',
          style: TextStyle(color: AppTheme.getMutedColor(context), fontSize: 14, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              symbol,
              style: TextStyle(fontSize: 32.sp, fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
            ),
            SizedBox(width: 8.w),
            IntrinsicWidth(
              child: TextFormField(
                controller: _amountController,
                autofocus: true,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}'))],
                style: TextStyle(fontSize: 56.sp, fontWeight: FontWeight.bold, letterSpacing: -1),
                textAlign: TextAlign.center,
                decoration: InputDecoration(
                  hintText: '0',
                  hintStyle: TextStyle(color: AppTheme.getMutedColor(context).withOpacity(0.3)),
                  border: InputBorder.none,
                ),
                validator: (value) => (value == null || value.isEmpty || (double.tryParse(value) ?? 0) <= 0) ? '' : null,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCategoryGrid() {
    final categories = _type == TransactionType.income
        ? [TransactionCategory.salary, TransactionCategory.freelance, TransactionCategory.investment, TransactionCategory.otherIncome]
        : [TransactionCategory.food, TransactionCategory.transport, TransactionCategory.shopping, TransactionCategory.rent, TransactionCategory.bills, TransactionCategory.entertainment, TransactionCategory.health, TransactionCategory.education, TransactionCategory.otherExpense];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 0.85,
      ),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final cat = categories[index];
        final isSelected = _category == cat;
        return GestureDetector(
          onTap: () => setState(() => _category = cat),
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 56.w,
                height: 56.w,
                decoration: BoxDecoration(
                  color: isSelected ? AppTheme.primaryColor : AppTheme.primaryColor.withOpacity(0.05),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected ? AppTheme.primaryColor : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: Icon(
                  _getCategoryIcon(cat),
                  color: isSelected ? Colors.white : AppTheme.primaryColor,
                  size: 22.sp,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                cat.label,
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected ? AppTheme.primaryColor : AppTheme.getMutedColor(context),
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDatePicker() {
    return InkWell(
      onTap: () async {
        final date = await showDatePicker(
          context: context,
          initialDate: _selectedDate,
          firstDate: DateTime(2000),
          lastDate: DateTime.now(),
        );
        if (date != null) setState(() => _selectedDate = date);
      },
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: AppTheme.primaryColor.withOpacity(0.05),
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Row(
          children: [
            Icon(Icons.calendar_month_rounded, color: AppTheme.primaryColor, size: 20.sp),
            SizedBox(width: 12.w),
            Text(
              DateFormat('EEEE, MMM d, y').format(_selectedDate),
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15.sp, color: AppTheme.getBodyColor(context)),
            ),
            const Spacer(),
            Icon(Icons.edit_rounded, size: 16.sp, color: AppTheme.primaryColor),
          ],
        ),
      ),
    );
  }

  Widget _buildNoteInput() {
    final bool isOther = _isOtherSelected;
    final String label = isOther 
      ? (_type == TransactionType.expense ? 'Expense Name' : 'Income Name')
      : 'Notes';
    
    return TextFormField(
      controller: _noteController,
      style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w500),
      decoration: InputDecoration(
        labelText: label,
        hintText: isOther ? 'What was this for?' : 'Add a note (optional)',
        labelStyle: TextStyle(color: AppTheme.getMutedColor(context), fontSize: 14.sp),
        prefixIcon: Icon(isOther ? Icons.edit_note_rounded : Icons.sticky_note_2_outlined, size: 20.sp),
        filled: true,
        fillColor: AppTheme.primaryColor.withOpacity(0.05),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16.r),
          borderSide: const BorderSide(color: AppTheme.primaryColor, width: 1.5),
        ),
      ),
      validator: (value) {
        if (isOther && (value == null || value.isEmpty)) {
          return 'Please specify a name';
        }
        return null;
      },
    );
  }

  Widget _buildSaveButton() {
    return Container(
      padding: EdgeInsets.fromLTRB(24.w, 8.h, 24.w, 32.h),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -4))
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 56.h,
        child: ElevatedButton(
          onPressed: _isLoading ? null : _saveTransaction,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryColor,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
            elevation: 0,
          ),
          child: _isLoading 
              ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3))
              : Text(
                  widget.transaction != null ? 'Update Transaction' : 'Add Transaction',
                  style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
                ),
        ),
      ),
    );
  }

  IconData _getCategoryIcon(TransactionCategory category) {
    switch (category) {
      case TransactionCategory.food: return Icons.restaurant_rounded;
      case TransactionCategory.transport: return Icons.directions_bus_rounded;
      case TransactionCategory.shopping: return Icons.shopping_bag_rounded;
      case TransactionCategory.salary: return Icons.payments_rounded;
      case TransactionCategory.freelance: return Icons.work_outline_rounded;
      case TransactionCategory.entertainment: return Icons.movie_creation_outlined;
      case TransactionCategory.bills: return Icons.receipt_long_rounded;
      case TransactionCategory.rent: return Icons.home_rounded;
      case TransactionCategory.health: return Icons.medical_services_outlined;
      case TransactionCategory.education: return Icons.school_outlined;
      case TransactionCategory.investment: return Icons.trending_up_rounded;
      default: return Icons.category_rounded;
    }
  }

  Future<void> _saveTransaction() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final transaction = widget.transaction?.copyWith(
        amount: double.parse(_amountController.text),
        type: _type,
        category: _category,
        date: _selectedDate,
        note: _noteController.text,
      ) ?? Transaction(
        id: '', // Firestore sets this
        amount: double.parse(_amountController.text),
        type: _type,
        category: _category,
        date: _selectedDate,
        note: _noteController.text,
      );

      if (widget.transaction != null) {
        await ref.read(transactionRepositoryProvider).updateTransaction(transaction);
      } else {
        await ref.read(transactionRepositoryProvider).addTransaction(transaction);
      }
      
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save transaction: $e')),
        );
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Delete Transaction', style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text('Are you sure you want to delete this entry? This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              await ref.read(transactionRepositoryProvider).deleteTransaction(widget.transaction!.id);
              if (context.mounted) {
                Navigator.pop(context); // Close dialog
                Navigator.pop(context); // Close screen
              }
            },
            child: const Text('Delete', style: TextStyle(color: AppTheme.accentColor, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
