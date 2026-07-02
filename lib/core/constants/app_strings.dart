// ============================================================
// APP STRINGS — All text constants in one place
// ============================================================

class AppStrings {
  AppStrings._();

  // ── App Info ─────────────────────────────────────────────
  static const String appName = 'Expense Tracker';
  static const String appTagline = 'Smart money management';

  // ── Auth ─────────────────────────────────────────────────
  static const String login = 'Login';
  static const String register = 'Register';
  static const String logout = 'Logout';
  static const String email = 'Email';
  static const String password = 'Password';
  static const String confirmPassword = 'Confirm Password';
  static const String fullName = 'Full Name';
  static const String welcomeBack = 'Welcome Back!';
  static const String loginSubtitle = 'Sign in to continue tracking';
  static const String createAccount = 'Create Account';
  static const String registerSubtitle = 'Start your financial journey';
  static const String dontHaveAccount = "Don't have an account? ";
  static const String alreadyHaveAccount = 'Already have an account? ';
  static const String signUp = 'Sign Up';
  static const String signIn = 'Sign In';

  // ── Home ─────────────────────────────────────────────────
  static const String hello = 'Hello, ';
  static const String totalBalance = 'Total Balance';
  static const String totalIncome = 'Income';
  static const String totalExpense = 'Expense';
  static const String recentTransactions = 'Recent Transactions';
  static const String viewAll = 'View All';

  // ── Transactions ─────────────────────────────────────────
  static const String addTransaction = 'Add Transaction';
  static const String editTransaction = 'Edit Transaction';
  static const String deleteTransaction = 'Delete Transaction';
  static const String income = 'Income';
  static const String expense = 'Expense';
  static const String amount = 'Amount';
  static const String description = 'Description';
  static const String category = 'Category';
  static const String date = 'Date';
  static const String note = 'Note (Optional)';
  static const String selectCategory = 'Select Category';
  static const String selectDate = 'Select Date';
  static const String save = 'Save';
  static const String cancel = 'Cancel';
  static const String delete = 'Delete';
  static const String edit = 'Edit';
  static const String transactionAdded = 'Transaction added successfully!';
  static const String transactionUpdated = 'Transaction updated!';
  static const String transactionDeleted = 'Transaction deleted';

  // ── Summary ───────────────────────────────────────────────
  static const String summary = 'Summary';
  static const String monthlySummary = 'Monthly Summary';
  static const String thisMonth = 'This Month';
  static const String lastMonth = 'Last Month';
  static const String netBalance = 'Net Balance';

  // ── Search ───────────────────────────────────────────────
  static const String search = 'Search';
  static const String searchHint = 'Search transactions...';
  static const String filter = 'Filter';
  static const String allTypes = 'All Types';
  static const String allCategories = 'All Categories';
  static const String noResults = 'No transactions found';

  // ── Profile ───────────────────────────────────────────────
  static const String profile = 'Profile';
  static const String settings = 'Settings';
  static const String currency = 'Currency';

  // ── Navigation ───────────────────────────────────────────
  static const String home = 'Home';
  static const String transactions = 'Transactions';
  static const String navSearch = 'Search';
  static const String navProfile = 'Profile';

  // ── Error / Validation ───────────────────────────────────
  static const String required = 'This field is required';
  static const String invalidEmail = 'Enter a valid email';
  static const String shortPassword = 'Password must be at least 6 characters';
  static const String passwordMismatch = 'Passwords do not match';
  static const String invalidAmount = 'Enter a valid amount';

  // ── Dialogs ──────────────────────────────────────────────
  static const String deleteConfirm = 'Delete Transaction?';
  static const String deleteMessage =
      'This action cannot be undone. Are you sure?';
  static const String confirm = 'Confirm';
}
