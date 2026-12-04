// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get commonSave => 'Save';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonNote => 'Note';

  @override
  String get commonDateNotChosen => 'Not chosen';

  @override
  String get commonPreviousPeriod => 'Previous period';

  @override
  String get commonNextPeriod => 'Next period';

  @override
  String get amountInputHintDefault => 'Type 30 = 30,000 ₫';

  @override
  String get amountSuffixThousand => 'thousand ₫';

  @override
  String get periodDay => 'Day';

  @override
  String get periodWeek => 'Week';

  @override
  String get periodMonth => 'Month';

  @override
  String get periodQuarter => 'Quarter';

  @override
  String get periodYear => 'Year';

  @override
  String get txnTypeIncome => 'Income';

  @override
  String get txnTypeExpense => 'Expense';

  @override
  String get txnTypeTransfer => 'Transfer';

  @override
  String get txnTypeAdjust => 'Adjust';

  @override
  String get dateLabel => 'Date';

  @override
  String get walletLabel => 'Wallet';

  @override
  String bulletLine(String text) {
    return '•  $text';
  }

  @override
  String get addTransactionTooltip => 'Add transaction';

  @override
  String get navOverview => 'Overview';

  @override
  String get navTransactions => 'Transactions';

  @override
  String get navDebt => 'Debt';

  @override
  String get navAssets => 'Assets';

  @override
  String get navPlan => 'Plan';

  @override
  String get navAnalysis => 'Analysis';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsWalletTitle => 'Wallets';

  @override
  String get settingsWalletSubtitle =>
      'Cash, bank accounts, credit cards, e-wallets';

  @override
  String get settingsCategoryTitle => 'Income & expense categories';

  @override
  String get settingsFamilyPlanTitle => 'Load family plan';

  @override
  String get settingsFamilyPlanSubtitle =>
      'Salary, bonus, bills, Hấu and ILA tuition, and 3 debts (per idea2.md)';

  @override
  String get settingsHelpTitle => 'Author and user guide';

  @override
  String get settingsHelpSubtitle => 'Help';

  @override
  String get settingsAboutTitle => 'About';

  @override
  String get settingsLanguageTitle => 'Language';

  @override
  String get settingsLanguageVi => 'Vietnamese';

  @override
  String get settingsLanguageEn => 'English';

  @override
  String aboutAuthorLine(String author) {
    return 'Author: $author';
  }

  @override
  String get aboutDataLocalOnly =>
      'Data stays on this device only (SQLite); nothing is sent anywhere.';

  @override
  String get familyPlanConfirmBody =>
      'Add to the app:\n• Salary 40 million/month, March bonus about 80 million\n• Electricity, water, Internet, trash, support for grandparents, bank bill (monthly)\n• Hấu\'s tuition every month, 8 ILA terms (every 9 months)\n• Debts: paternal grandparents 400 million, maternal grandparents 130 million, bank 1.47 billion\n\nItems with a matching name already added will be skipped. Continue?';

  @override
  String get familyPlanConfirmButton => 'Load';

  @override
  String get familyPlanNothingAdded => 'Already have it all, nothing added';

  @override
  String familyPlanAddedResult(String plans, String debts) {
    return 'Added $plans plan items and $debts debts';
  }

  @override
  String get categoryAddTooltip => 'Add category';

  @override
  String get categoryTitle => 'Categories';

  @override
  String get categoryAddTitleExpense => 'Add expense category';

  @override
  String get categoryAddTitleIncome => 'Add income category';

  @override
  String get categoryEditTitle => 'Edit category';

  @override
  String get fieldName => 'Name';

  @override
  String get categoryInUse => 'This category is in use and cannot be deleted';

  @override
  String get helpTitle => 'Author and guide';

  @override
  String get helpGuideHeader => 'User guide';

  @override
  String get helpDataLocalOnly =>
      'Data stays on this device only (SQLite); nothing is sent anywhere. Uninstalling the app deletes the data.';

  @override
  String get txnFormTitleAdd => 'Add transaction';

  @override
  String get txnFormTitleEdit => 'Edit transaction';

  @override
  String get txnDeleteConfirm => 'Delete this transaction?';

  @override
  String get errChooseWallet => 'Choose a wallet';

  @override
  String get errEnterActualBalance => 'Enter the actual balance';

  @override
  String get errBalanceAlreadyMatches =>
      'Balance already matches, no adjustment needed';

  @override
  String get errEnterAmount => 'Enter an amount';

  @override
  String get errChooseDestWallet => 'Choose a destination wallet';

  @override
  String get errSameWallet =>
      'Source and destination wallets must be different';

  @override
  String get errChooseCategory => 'Choose a category';

  @override
  String get debtRoleFallback => 'Debt';

  @override
  String get debtRoleDisbursement => 'Disbursement (loan received / lent out)';

  @override
  String get debtRoleMore => 'Borrow more / lend more';

  @override
  String get debtRoleRepay => 'Repay / collect debt';

  @override
  String txnForEvent(String ten) {
    return 'For event: $ten';
  }

  @override
  String get unlinkEventTooltip => 'Unlink event';

  @override
  String get walletToAdjust => 'Wallet to adjust';

  @override
  String balanceInAppLabel(String value) {
    return 'Balance in app: $value';
  }

  @override
  String debtBalanceValue(String amount) {
    return 'debt $amount';
  }

  @override
  String get actualDebtLabel => 'Actual debt';

  @override
  String get actualBalanceLabel => 'Actual balance';

  @override
  String diffWillRecord(String amount) {
    return 'Difference to be recorded: $amount';
  }

  @override
  String get amountLabel => 'Amount';

  @override
  String get fromWallet => 'From wallet';

  @override
  String get toWallet => 'To wallet';

  @override
  String get quickAtm => 'ATM withdrawal';

  @override
  String get quickPayCard => 'Pay credit card';

  @override
  String get transferFee => 'Transfer fee (if any)';

  @override
  String get incomeToWallet => 'Into wallet';

  @override
  String get expenseFromWallet => 'Spend from wallet';

  @override
  String get categoryLabel => 'Category';

  @override
  String get outOfPlanTitle => 'Out of plan';

  @override
  String get outOfPlanSubtitle => 'An unplanned, unexpected item';

  @override
  String walletDebtSuffix(String amount) {
    return 'debt $amount';
  }

  @override
  String get txnScreenTitle => 'Transactions';

  @override
  String get filterAll => 'All';

  @override
  String get filterTransferAdjust => 'Transfer / adjust';

  @override
  String get filterOutOfPlan => 'Out of plan';

  @override
  String get filterDebt => 'Borrow / repay';

  @override
  String get txnEmptyState => 'No transactions yet.\nTap + to add one.';

  @override
  String get txnTitleReceiveLoan => 'Loan received';

  @override
  String get txnTitleLend => 'Lend';

  @override
  String get txnTitleBorrowMore => 'Borrow more';

  @override
  String get txnTitleLendMore => 'Lend more';

  @override
  String get txnTitleCollectDebt => 'Collect debt';

  @override
  String get txnTitleRepayDebt => 'Repay debt';

  @override
  String get txnTitleAdjustBalance => 'Balance adjustment';

  @override
  String txnFeeSuffix(String amount) {
    return 'fee $amount';
  }

  @override
  String get txnOutOfPlanTag => 'out of plan';

  @override
  String get txnDoneTooltip => 'Completed';

  @override
  String get txnNotDoneTooltip => 'Not completed';

  @override
  String get planScreenTitle => 'Plan';

  @override
  String get planTabBudget => 'Budget';

  @override
  String get planTabExpected => 'Expected income/expense';

  @override
  String get planTabEvents => 'Events';

  @override
  String get colExpected => 'Expected';

  @override
  String get colActual => 'Actual';

  @override
  String get rowRemaining => 'Remaining';

  @override
  String dailyBudgetLeft(String amount) {
    return 'Daily budget left ≈ $amount';
  }

  @override
  String overspent(String amount) {
    return 'Overspent by $amount';
  }

  @override
  String daysLeftInPeriod(String days, String amount) {
    return '$days days left in period · $amount left to spend';
  }

  @override
  String get byCategoryTitle => 'Expenses by category';

  @override
  String get budgetEmptyState =>
      'No expected expenses yet.\nAdd them in the \"Expected income/expense\" or \"Events\" tab.';

  @override
  String get categoryUncategorizedFee => 'Uncategorized / fee';

  @override
  String get addExpectedTooltip => 'Add expected item';

  @override
  String get monthlyAverageTitle =>
      'Monthly average (next 12 months, incl. events)';

  @override
  String monthlyAverageSubtitle(String income, String expense, String net) {
    return 'Income $income\nExpense $expense\nNet $net';
  }

  @override
  String get expectedIncomeTitle =>
      'Expected income (salary, bonus, lucky money...)';

  @override
  String get expectedExpenseTitle => 'Expected expense';

  @override
  String fromDate(String date) {
    return 'from $date';
  }

  @override
  String toDate(String date) {
    return 'to $date';
  }

  @override
  String get expectedIncomeExample =>
      'e.g.: Salary 15,000 thousand, monthly on day 5';

  @override
  String get expectedExpenseExample => 'e.g.: Food 100 thousand, daily';

  @override
  String get planFormTitleAdd => 'Add expected item';

  @override
  String get planFormTitleEdit => 'Edit expected item';

  @override
  String get errEnterAmountAndCategory =>
      'Enter an amount and choose a category';

  @override
  String get planDefaultName => 'Expected item';

  @override
  String confirmDeletePlan(String name) {
    return 'Delete item \"$name\"?';
  }

  @override
  String get nameOptionalHint => 'Name (blank = category name)';

  @override
  String get nameExampleSalary => 'e.g.: Company salary, year-end bonus';

  @override
  String get amountPerOccurrence => 'Amount per occurrence';

  @override
  String get walletToUse => 'Wallet to use';

  @override
  String get cycleLabel => 'Cycle';

  @override
  String get startFromLabel => 'Starting from (first occurrence)';

  @override
  String get endOptionalLabel => 'End date (optional)';

  @override
  String get cycleDaily => 'Daily';

  @override
  String get cycleWeekly => 'Weekly';

  @override
  String get cycleMonthly => 'Monthly';

  @override
  String get cycleQuarterly => 'Quarterly';

  @override
  String get cycleYearly => 'Yearly';

  @override
  String get cycleOnce => 'Once';

  @override
  String get debtScreenTitle => 'Debt';

  @override
  String get debtTabOwe => 'I owe';

  @override
  String get debtTabOwed => 'Owed to me';

  @override
  String get addDebtTooltip => 'Add debt';

  @override
  String get debtEmptyOwe => 'No loans yet.\nTap + to add one.';

  @override
  String get debtEmptyOwed => 'No one owes you yet.\nTap + to add one.';

  @override
  String get debtTotalOwe => 'Total still owed';

  @override
  String get debtTotalOwed => 'Total still to collect';

  @override
  String get debtSettled => 'Settled';

  @override
  String get debtOverdue => 'Overdue';

  @override
  String debtPaidProgressOwe(String paid, String total) {
    return 'Paid $paid / $total';
  }

  @override
  String debtPaidProgressOwed(String paid, String total) {
    return 'Collected $paid / $total';
  }

  @override
  String get debtRemainingLabel => 'Remaining';

  @override
  String debtDueDate(String date) {
    return 'Due $date';
  }

  @override
  String debtInterestRate(String rate) {
    return 'Interest $rate%/yr';
  }

  @override
  String debtMinPayment(String amount) {
    return 'Pay $amount/month';
  }

  @override
  String get debtFormTitleAdd => 'Add debt';

  @override
  String get debtFormTitleEdit => 'Edit debt';

  @override
  String get errEnterNameAndPrincipal =>
      'Enter the debt name and principal amount';

  @override
  String get debtTypeOwe => 'I borrow';

  @override
  String get debtTypeOwed => 'I lend';

  @override
  String get debtNameLabel => 'Debt name';

  @override
  String get debtNameHintOwe => 'e.g.: Home loan';

  @override
  String get debtNameHintOwed => 'e.g.: Lent to Nam';

  @override
  String get debtPartnerOwe => 'Lender / bank';

  @override
  String get debtPartnerOwed => 'Borrower';

  @override
  String get principalAmount => 'Principal amount';

  @override
  String get loanDate => 'Loan date';

  @override
  String get lendDate => 'Lending date';

  @override
  String get dueDateLabel => 'Due date';

  @override
  String get interestRateLabel => 'Interest rate (blank if interest-free)';

  @override
  String get perYearSuffix => '%/yr';

  @override
  String get minMonthlyPayment => 'Minimum monthly payment (for forecasting)';

  @override
  String get loanAlreadyInWallet => 'Loan already received into wallet';

  @override
  String get lendFromWallet => 'Lending taken from wallet';

  @override
  String get autoRecordTxnSubtitle =>
      'Automatically records a transaction to keep the wallet balance correct';

  @override
  String confirmDeleteDebt(String name, String count) {
    return 'Delete debt \"$name\" and $count related transactions?';
  }

  @override
  String get debtDetailRemainingOwe => 'Still owed';

  @override
  String get debtDetailRemainingOwed => 'Still to collect';

  @override
  String debtPrincipalPaidOwe(String principal, String paid) {
    return 'Principal $principal · paid $paid';
  }

  @override
  String debtPrincipalPaidOwed(String principal, String paid) {
    return 'Principal $principal · collected $paid';
  }

  @override
  String debtLenderLine(String name) {
    return 'Borrowed from: $name';
  }

  @override
  String debtBorrowerLine(String name) {
    return 'Borrower: $name';
  }

  @override
  String debtDueLine(String date) {
    return 'Due date: $date';
  }

  @override
  String debtInterestLine(String rate) {
    return 'Interest rate: $rate%/yr';
  }

  @override
  String get recordRepay => 'Record repayment';

  @override
  String get recordCollect => 'Record collection';

  @override
  String get historyTitle => 'History';

  @override
  String get debtNoPaymentYet => 'No payments yet';

  @override
  String amountSuggestionRemaining(String amount) {
    return 'Remaining debt $amount';
  }

  @override
  String get principalLabel => 'Principal';

  @override
  String get interestLabelOptional => 'Interest (if any)';

  @override
  String get payFromWallet => 'Pay from wallet';

  @override
  String get receiveIntoWallet => 'Receive into wallet';

  @override
  String interestNote(String name) {
    return 'Interest $name';
  }

  @override
  String get assetScreenTitle => 'Accumulated assets';

  @override
  String get addAssetTooltip => 'Add asset';

  @override
  String get assetEmptyState =>
      'No accumulated assets yet.\nTap + to add gold, USD, land, or stocks.';

  @override
  String get assetTotalValueTitle => 'Total converted value';

  @override
  String get assetTotalValueSubtitle =>
      'Calculated using the price/rate you entered';

  @override
  String get assetTypeGold => 'Gold';

  @override
  String get assetTypeUsd => 'USD';

  @override
  String get assetTypeLand => 'Land';

  @override
  String get assetTypeStock => 'Stocks';

  @override
  String get assetTypeCash => 'Cash';

  @override
  String get cashAmountLabel => 'Amount';

  @override
  String get assetFormTitleAdd => 'Add asset';

  @override
  String get assetFormTitleEdit => 'Edit asset';

  @override
  String get assetDeleteTooltip => 'Delete asset';

  @override
  String confirmDeleteAsset(String name) {
    return 'Delete asset \"$name\"?';
  }

  @override
  String get errAssetFields =>
      'Enter the name, quantity, and a price per unit greater than 0';

  @override
  String get assetTypeLabel => 'Asset type';

  @override
  String get assetNameLabel => 'Asset name';

  @override
  String get assetNameHint => 'e.g.: Wedding gold, Land in hometown';

  @override
  String get quantityLabel => 'Quantity';

  @override
  String get unitLabel => 'Unit';

  @override
  String get exchangeRateLabel => 'Exchange rate (₫/USD)';

  @override
  String get pricePerUnitLabel => 'Price per unit (₫)';

  @override
  String get convertedValueTitle => 'Value converted to VND';

  @override
  String get goalSectionTitle => 'Goals';

  @override
  String get addGoalButton => 'Add goal';

  @override
  String get goalEmptyState =>
      'Add a goal such as paying off debt, settling down, buying a home, or buying a car.';

  @override
  String get editGoalTooltip => 'Edit goal';

  @override
  String get deleteGoalTooltip => 'Delete goal';

  @override
  String confirmDeleteGoal(String name) {
    return 'Delete goal \"$name\"?';
  }

  @override
  String get goalFormTitleAdd => 'Add goal';

  @override
  String get goalFormTitleEdit => 'Edit goal';

  @override
  String get errEnterGoalName => 'Enter the goal name';

  @override
  String get chooseImageButton => 'Choose image';

  @override
  String get goalNameLabel => 'Goal name';

  @override
  String get goalNameHint =>
      'e.g.: Pay off debt, settle down, buy a home, buy a car';

  @override
  String get walletScreenTitle => 'Wallets';

  @override
  String get addWalletTooltip => 'Add wallet';

  @override
  String get walletArchivedSuffix => ' (archived)';

  @override
  String get errEnterWalletName => 'Enter the wallet name';

  @override
  String get walletHasTxnCannotDelete =>
      'This wallet already has transactions and cannot be deleted. Turn on \"Archive\" to hide it instead.';

  @override
  String confirmDeleteWallet(String name) {
    return 'Delete wallet \"$name\"?';
  }

  @override
  String dayOrdinal(String n) {
    return 'Day $n';
  }

  @override
  String get walletFormTitleAdd => 'Add wallet';

  @override
  String get walletFormTitleEdit => 'Edit wallet';

  @override
  String get walletTypeLabel => 'Type';

  @override
  String get walletNameLabel => 'Wallet name';

  @override
  String get walletNameHintCard => 'e.g.: VCB card';

  @override
  String get walletNameHintAccount => 'e.g.: Salary account';

  @override
  String get currentDebtLabel =>
      'Current debt (when you started using the app)';

  @override
  String get currentBalanceLabel =>
      'Current balance (when you started using the app)';

  @override
  String get creditLimitLabel => 'Credit limit';

  @override
  String get statementDateLabel => 'Statement date';

  @override
  String get paymentDueDateLabel => 'Payment due date';

  @override
  String get cardInterestRateLabel => 'Card interest rate';

  @override
  String get archiveTitle => 'Archive (hide wallet)';

  @override
  String get archiveSubtitle => 'No longer used; history is kept';

  @override
  String get walletEditTooltip => 'Edit wallet';

  @override
  String get cardDebtLabel => 'Card debt';

  @override
  String get balanceLabel => 'Balance';

  @override
  String creditLimitLine(String limit, String available) {
    return 'Limit $limit · $available available';
  }

  @override
  String statementDay(String day) {
    return 'Statement day $day';
  }

  @override
  String paymentDueDay(String day) {
    return 'payment due day $day';
  }

  @override
  String interestPerYear(String rate) {
    return 'interest $rate%/yr';
  }

  @override
  String get payCardButton => 'Pay card';

  @override
  String get transferMoneyButton => 'Transfer money';

  @override
  String get adjustBalanceButton => 'Adjust balance';

  @override
  String get walletHistoryEmpty => 'No transactions yet';

  @override
  String get overviewTitle => 'Overview';

  @override
  String get incomeExpenseChartTitle => 'Income and expense';

  @override
  String get totalExpenseLabel => 'Total expense';

  @override
  String get otherCategory => 'Other';

  @override
  String get transferFeeCategory => 'Transfer fee';

  @override
  String vsPreviousPeriod(String arrow, String percent) {
    return '$arrow $percent vs previous period';
  }

  @override
  String get upcoming30DaysTitle => 'Upcoming (30 days)';

  @override
  String eventsApprox(String amount) {
    return 'Events ≈ $amount';
  }

  @override
  String dueRepayment(String name) {
    return 'Due: $name';
  }

  @override
  String get overdueTag => ' — OVERDUE';

  @override
  String cardPaymentDue(String wallet) {
    return 'Card payment due: $wallet';
  }

  @override
  String occurrenceIndex(String n) {
    return ' — occurrence $n';
  }

  @override
  String get chartNoIncomeExpense => 'No income or expense in this period';

  @override
  String get chartNoExpense => 'No expenses yet';

  @override
  String get chartNotEnoughData => 'Not enough data to chart';

  @override
  String get analysisScreenTitle => 'Analysis';

  @override
  String get analysisTabUnplanned => 'Unplanned';

  @override
  String get analysisTabDebtScenario => 'Debt payoff & scenarios';

  @override
  String get strategyInterestFirst => 'Highest interest first';

  @override
  String get strategySmallDebtFirst => 'Smallest debt first';

  @override
  String todayDateHeader(String date, String lunar) {
    return 'Today $date — lunar $lunar';
  }

  @override
  String get addEventTooltip => 'Add event';

  @override
  String get addSampleTetButton => 'Add sample Tết holidays';

  @override
  String get sampleTetAlreadyAdded => 'Sample Tết holidays already added';

  @override
  String sampleTetAdded(String n) {
    return 'Added $n sample events';
  }

  @override
  String get pastUnrecordedTitle => 'Past, not recorded yet';

  @override
  String get eventEmptyState =>
      'No events yet.\nAdd birthdays, memorial days...';

  @override
  String monthHeader(String month, String year) {
    return 'Month $month/$year';
  }

  @override
  String expectedAmount(String amount) {
    return 'Expected $amount';
  }

  @override
  String get disabledEventsTitle => 'Disabled';

  @override
  String get todayTag => 'TODAY';

  @override
  String daysLeft(String n) {
    return '$n days left';
  }

  @override
  String get recordIncomeButton => 'Record income';

  @override
  String get recordExpenseButton => 'Record expense';

  @override
  String get eventFormTitleAdd => 'Add event';

  @override
  String get eventFormTitleEdit => 'Edit event';

  @override
  String get errEnterEventName => 'Enter the event name';

  @override
  String confirmDeleteEvent(String name) {
    return 'Delete event \"$name\"?';
  }

  @override
  String get eventTypeLabel => 'Type';

  @override
  String get eventNameHint => 'e.g.: Grandfather\'s memorial, Mom\'s birthday';

  @override
  String get relatedPersonLabel => 'Related person / relationship';

  @override
  String get lunarDecember => '12 (lunar Dec.)';

  @override
  String get repeatYearlyTitle => 'Repeats yearly';

  @override
  String get birthYearOptional => 'Birth year (to calculate age, optional)';

  @override
  String get deathYearLunar =>
      'Year of death (lunar, to calculate the memorial number)';

  @override
  String get startYearOptional => 'Start year (optional)';

  @override
  String get originYearOptional => 'Reference year (optional)';

  @override
  String get mustPayLabel => 'Must pay';

  @override
  String get willReceiveLabel => 'Will receive';

  @override
  String get expectedAmountLabel => 'Expected amount';

  @override
  String get enabledTitle => 'Enabled';

  @override
  String get enabledSubtitle => 'When off, it is not counted in the budget';

  @override
  String lastYearSpent(String year, String amount) {
    return 'In $year, spent $amount';
  }

  @override
  String lastYearReceived(String year, String amount) {
    return 'In $year, received $amount';
  }

  @override
  String lunarFallsOn(String year, String weekday, String date) {
    return 'Lunar year $year falls on $weekday, $date (solar)';
  }

  @override
  String get eventTypeBirthday => 'Birthday';

  @override
  String get eventTypeMemorial => 'Memorial day';

  @override
  String get eventTypeWedding => 'Wedding / family occasion';

  @override
  String get eventTypeHoliday => 'Holiday';

  @override
  String get eventTypeAnniversary => 'Anniversary';

  @override
  String get calendarSolar => 'Solar calendar';

  @override
  String get calendarLunar => 'Lunar calendar';

  @override
  String get walletTypeCash => 'Cash';

  @override
  String get walletTypeAccount => 'Bank account';

  @override
  String get walletTypeCard => 'Credit card';

  @override
  String get walletTypeEwallet => 'E-wallet';

  @override
  String get debtTypeOweFull => 'I owe (borrowed)';

  @override
  String get debtTypeOwedFull => 'Owed to me (lent)';

  @override
  String get previousImageTooltip => 'Previous image';

  @override
  String get nextImageTooltip => 'Next image';

  @override
  String get viewAllButton => 'View all';

  @override
  String get settingsDataHeader => 'Data';

  @override
  String get settingsDataFolderTitle => 'Data folder';

  @override
  String get settingsDeleteBackupsTitle => 'Delete old backups';

  @override
  String settingsBackupCount(String count) {
    return '$count backup file(s) (.bak)';
  }

  @override
  String get settingsResetTitle => 'Reset current data';

  @override
  String get settingsResetSubtitle =>
      'Erase everything and start fresh (backed up first)';

  @override
  String get deleteBackupsConfirmTitle => 'DELETE old backups?';

  @override
  String deleteBackupsConfirmBody(String count) {
    return 'You are about to DELETE $count old backup file(s) (.bak). Your current data is not affected, but you will no longer be able to restore from these backups.\n\nAre you sure?';
  }

  @override
  String get deleteBackupsConfirmButton => 'Delete backups';

  @override
  String deleteBackupsDone(String count) {
    return 'Deleted $count backup file(s)';
  }

  @override
  String get noBackups => 'No backup files';

  @override
  String get resetConfirmTitle => 'RESET current data?';

  @override
  String get resetConfirmBody =>
      'You are about to RESET your data: all wallets, transactions, debts, plans, events, goals and assets will be erased and the app returns to a fresh install. A .bak backup is made first.\n\nAre you sure?';

  @override
  String get resetConfirmButton => 'Reset';

  @override
  String resetDone(String file) {
    return 'Data reset. Backup: $file';
  }

  @override
  String get resetDoneNoBackup => 'Data reset';

  @override
  String get dailySpendingTitle => 'Daily spending';

  @override
  String get dailyColToday => 'Today';

  @override
  String get dailyColWeekAvg => 'Avg/day (week)';

  @override
  String get dailyColMonthAvg => 'Avg/day (month)';

  @override
  String get dailyRowTotal => 'Total spent';

  @override
  String get dailyRowFood => 'Food & drink';

  @override
  String get dailyRowShopping => 'Shopping';

  @override
  String get dailyRowUnplanned => 'Unplanned';

  @override
  String get dailyRecentDays => 'Last 7 days';

  @override
  String dailyDayDetail(String food, String shopping, String unplanned) {
    return 'Food $food · Shopping $shopping · Unplanned $unplanned';
  }

  @override
  String dailyAboveAvg(String period, String amount) {
    return 'Above the $period average ($amount/day)';
  }

  @override
  String dailyBelowAvg(String period, String amount) {
    return 'Below the $period average ($amount/day)';
  }

  @override
  String dailyEqualAvg(String period, String amount) {
    return 'Equal to the $period average ($amount/day)';
  }

  @override
  String get dailyPeriodWeek => 'week';

  @override
  String get dailyPeriodMonth => 'month';

  @override
  String get dailyWeekShort => 'Wk';

  @override
  String get dailyMonthShort => 'Mo';

  @override
  String get dailyNote =>
      'Unplanned: spending flagged as unplanned, or in a category with no planned amount this month. Average = total spent on the days so far this week/month (incl. today) ÷ that number of days.';

  @override
  String get allowanceTitle => 'Daily spending allowance';

  @override
  String get allowanceLeftThisMonth => 'Left this month (income − expense)';

  @override
  String get allowancePlannedUnspent => 'Planned this month, not yet spent';

  @override
  String get allowanceFreeToSpend => 'Free to spend';

  @override
  String allowancePerDay(String amount, String days) {
    return '≈ $amount per day for the $days days left (incl. today)';
  }

  @override
  String allowanceOver(String amount) {
    return 'Short by $amount against this month\'s remaining planned spending — avoid extra spending.';
  }

  @override
  String get compareTitle => 'Compare weeks / months';

  @override
  String get compareColumnTitle => 'Income – expense per period';

  @override
  String get compareLineTitle => 'Spending by group per period';

  @override
  String compareAvgPerDay(String amount) {
    return 'avg $amount/day';
  }

  @override
  String get compareSoFar => 'so far';

  @override
  String get compareNote =>
      'The current period counts only up to today and a period cut by the chosen range counts only the part inside it; the % change uses average spending per day, so an unfinished period compares fairly with full ones.';

  @override
  String compareNWeeks(String n) {
    return '$n weeks';
  }

  @override
  String compareNMonths(String n) {
    return '$n months';
  }

  @override
  String get comparePartial => 'partial';

  @override
  String compareRangeLimitedWeeks(String n) {
    return 'At most $n weeks — the start date was moved.';
  }

  @override
  String compareRangeLimitedMonths(String n) {
    return 'At most $n months — the start date was moved.';
  }

  @override
  String get dayChartTitle => 'Spending by day';

  @override
  String get dayChartFrom => 'From';

  @override
  String get dayChartTo => 'To';

  @override
  String get dayChartThisMonth => 'This month';

  @override
  String get dayChartLastMonth => 'Last month';

  @override
  String get dayChartOther => 'Other';

  @override
  String dayChartAvgLine(String amount) {
    return 'Average $amount/day';
  }

  @override
  String dayChartSummary(String total, String days, String max, String date) {
    return 'Total $total · $days days · highest $max ($date)';
  }

  @override
  String dayChartRangeLimited(String days) {
    return 'At most $days days — the start date was moved.';
  }

  @override
  String get dayChartNoData => 'No spending in this range';
}
