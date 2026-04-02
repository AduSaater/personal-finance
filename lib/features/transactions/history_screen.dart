import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:personal_finance/core/theme/app_theme.dart';
import 'package:personal_finance/models/transaction_enums.dart';
import 'package:personal_finance/models/transaction_model.dart';
import 'package:personal_finance/features/transactions/transaction_repository.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:personal_finance/features/transactions/add_transaction_screen.dart';
import 'package:personal_finance/features/auth/auth_provider.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  String _searchQuery = '';
  TransactionType? _filterType;

  @override
  Widget build(BuildContext context) {
    final transactionsAsync = ref.watch(transactionsStreamProvider);
    final user = ref.watch(authProvider);
    final currencySymbol = user?.currencySymbol ?? '₹';

    return Scaffold(
      appBar: AppBar(
        title: Text('All Activity', style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          _buildSearchAndFilters(context),
          Expanded(
            child: transactionsAsync.when(
              data: (transactions) => _buildList(transactions, currencySymbol),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(child: Text('Error: $err')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilters(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      child: Column(
        children: [
          TextField(
            onChanged: (value) => setState(() => _searchQuery = value.toLowerCase()),
            style: TextStyle(fontSize: 15.sp),
            decoration: InputDecoration(
              hintText: 'Search transactions...',
              hintStyle: TextStyle(fontSize: 14.sp),
              prefixIcon: Icon(Icons.search_rounded, size: 20.sp),
              filled: true,
              fillColor: AppTheme.primaryColor.withOpacity(0.05),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide.none),
            ),
          ),
          SizedBox(height: 12.h),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                FilterChip(
                  label: Text('All', style: TextStyle(fontSize: 13.sp)),
                  selected: _filterType == null,
                  onSelected: (_) => setState(() => _filterType = null),
                ),
                SizedBox(width: 8.w),
                FilterChip(
                  label: Text('Income', style: TextStyle(fontSize: 13.sp)),
                  selected: _filterType == TransactionType.income,
                  selectedColor: AppTheme.secondaryColor.withOpacity(0.2),
                  onSelected: (_) => setState(() => _filterType = TransactionType.income),
                ),
                SizedBox(width: 8.w),
                FilterChip(
                  label: Text('Expense', style: TextStyle(fontSize: 13.sp)),
                  selected: _filterType == TransactionType.expense,
                  selectedColor: AppTheme.accentColor.withOpacity(0.2),
                  onSelected: (_) => setState(() => _filterType = TransactionType.expense),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList(List<Transaction> transactions, String currencySymbol) {
    var filtered = transactions.where((tx) {
      final note = tx.note?.toLowerCase() ?? '';
      final category = tx.category.label.toLowerCase();
      final matchesSearch = note.contains(_searchQuery) || category.contains(_searchQuery);
      final matchesFilter = _filterType == null || tx.type == _filterType;
      return matchesSearch && matchesFilter;
    }).toList();

    if (filtered.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off_rounded, size: 64.sp, color: AppTheme.getMutedColor(context).withOpacity(0.3)),
            SizedBox(height: 16.h),
            Text('No transactions found', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16.sp, color: AppTheme.getBodyColor(context))),
          ],
        ),
      );
    }

    return _buildGroupedList(filtered, currencySymbol);
  }

  Widget _buildGroupedList(List<Transaction> transactions, String currencySymbol) {
    final groups = <String, List<Transaction>>{};
    for (var tx in transactions) {
      final dateKey = _getDateKey(tx.date);
      groups.putIfAbsent(dateKey, () => []).add(tx);
    }
    final sortedKeys = groups.keys.toList();

    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
      itemCount: sortedKeys.length,
      itemBuilder: (context, index) {
        final key = sortedKeys[index];
        final items = groups[key]!;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 4.w),
              child: Text(
                key,
                style: TextStyle(
                  color: AppTheme.getMutedColor(context),
                  fontWeight: FontWeight.bold,
                  fontSize: 13.sp,
                  letterSpacing: 1,
                ),
              ),
            ),
            ...items.map((tx) => _buildTransactionCard(tx, currencySymbol, context)),
          ],
        );
      },
    );
  }

  String _getDateKey(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final txDate = DateTime(date.year, date.month, date.day);
    if (txDate == today) return 'TODAY';
    if (txDate == yesterday) return 'YESTERDAY';
    return DateFormat('MMMM d, y').format(date).toUpperCase();
  }

  Widget _buildTransactionCard(Transaction tx, String currencySymbol, BuildContext context) {
    final bool isExpense = tx.type == TransactionType.expense;
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: Colors.black.withOpacity(0.03)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24.r),
        child: Dismissible(
          key: Key('history_tx_${tx.id}'),
          direction: DismissDirection.endToStart,
          confirmDismiss: (direction) => _showDeleteConfirmation(context),
          background: Container(
            alignment: Alignment.centerRight,
            padding: EdgeInsets.only(right: 24.w),
            color: AppTheme.accentColor.withOpacity(0.1),
            child: Icon(Icons.delete_outline, color: AppTheme.accentColor, size: 22.sp),
          ),
          onDismissed: (_) {
            ref.read(transactionRepositoryProvider).deleteTransaction(tx.id);
          },
          child: InkWell(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AddTransactionScreen(transaction: tx))),
            child: Padding(
              padding: EdgeInsets.all(16.w),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: (isExpense ? AppTheme.accentColor : AppTheme.secondaryColor).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(18.r),
                    ),
                    child: Icon(
                      _getCategoryIcon(tx.category),
                      color: isExpense ? AppTheme.accentColor : AppTheme.secondaryColor,
                      size: 22.sp,
                    ),
                  ),
                  SizedBox(width: 16.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tx.category.label,
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16.sp, color: AppTheme.getBodyColor(context)),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          tx.note != null && tx.note!.isNotEmpty ? tx.note! : (isExpense ? 'Paid' : 'Received'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: AppTheme.getMutedColor(context), fontSize: 13.sp),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${isExpense ? '-' : '+'}$currencySymbol${tx.amount.toStringAsFixed(0)}',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17.sp, color: isExpense ? AppTheme.accentColor : AppTheme.secondaryColor),
                      ),
                      Text(
                        DateFormat('h:mm a').format(tx.date),
                        style: TextStyle(color: AppTheme.getMutedColor(context), fontSize: 11.sp),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ).animate().fadeIn().slideY(begin: 0.1);
  }

  Future<bool?> _showDeleteConfirmation(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
        title: Text('Delete Transaction', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18.sp)),
        content: Text('Are you sure you want to delete this entry? This action cannot be undone.', style: TextStyle(fontSize: 14.sp)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Delete', style: TextStyle(color: AppTheme.accentColor, fontWeight: FontWeight.bold, fontSize: 14.sp)),
          ),
        ],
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
      default: return Icons.category_outlined;
    }
  }
}
