enum TransactionType { income, expense }

enum TransactionCategory {
  salary,
  freelance,
  investment,
  otherIncome,
  food,
  transport,
  shopping,
  rent,
  bills,
  entertainment,
  health,
  education,
  otherExpense,
}

extension TransactionCategoryExtension on TransactionCategory {
  String get label => name[0].toUpperCase() + name.substring(1);

  bool get isIncome => [
        TransactionCategory.salary,
        TransactionCategory.freelance,
        TransactionCategory.investment,
        TransactionCategory.otherIncome
      ].contains(this);
}
