import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('vi'),
  ];

  /// No description provided for @commonSave.
  ///
  /// In vi, this message translates to:
  /// **'Lưu'**
  String get commonSave;

  /// No description provided for @commonCancel.
  ///
  /// In vi, this message translates to:
  /// **'Huỷ'**
  String get commonCancel;

  /// No description provided for @commonDelete.
  ///
  /// In vi, this message translates to:
  /// **'Xoá'**
  String get commonDelete;

  /// No description provided for @commonNote.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú'**
  String get commonNote;

  /// No description provided for @commonDateNotChosen.
  ///
  /// In vi, this message translates to:
  /// **'Chưa chọn'**
  String get commonDateNotChosen;

  /// No description provided for @commonPreviousPeriod.
  ///
  /// In vi, this message translates to:
  /// **'Kỳ trước'**
  String get commonPreviousPeriod;

  /// No description provided for @commonNextPeriod.
  ///
  /// In vi, this message translates to:
  /// **'Kỳ sau'**
  String get commonNextPeriod;

  /// No description provided for @amountInputHintDefault.
  ///
  /// In vi, this message translates to:
  /// **'Gõ 30 = 30.000 ₫'**
  String get amountInputHintDefault;

  /// No description provided for @amountSuffixThousand.
  ///
  /// In vi, this message translates to:
  /// **'nghìn ₫'**
  String get amountSuffixThousand;

  /// No description provided for @periodDay.
  ///
  /// In vi, this message translates to:
  /// **'Ngày'**
  String get periodDay;

  /// No description provided for @periodWeek.
  ///
  /// In vi, this message translates to:
  /// **'Tuần'**
  String get periodWeek;

  /// No description provided for @periodMonth.
  ///
  /// In vi, this message translates to:
  /// **'Tháng'**
  String get periodMonth;

  /// No description provided for @periodQuarter.
  ///
  /// In vi, this message translates to:
  /// **'Quý'**
  String get periodQuarter;

  /// No description provided for @periodYear.
  ///
  /// In vi, this message translates to:
  /// **'Năm'**
  String get periodYear;

  /// No description provided for @txnTypeIncome.
  ///
  /// In vi, this message translates to:
  /// **'Thu'**
  String get txnTypeIncome;

  /// No description provided for @txnTypeExpense.
  ///
  /// In vi, this message translates to:
  /// **'Chi'**
  String get txnTypeExpense;

  /// No description provided for @txnTypeTransfer.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển'**
  String get txnTypeTransfer;

  /// No description provided for @txnTypeAdjust.
  ///
  /// In vi, this message translates to:
  /// **'Điều chỉnh'**
  String get txnTypeAdjust;

  /// No description provided for @dateLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ngày'**
  String get dateLabel;

  /// No description provided for @walletLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ví'**
  String get walletLabel;

  /// No description provided for @bulletLine.
  ///
  /// In vi, this message translates to:
  /// **'•  {text}'**
  String bulletLine(String text);

  /// No description provided for @addTransactionTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Thêm giao dịch'**
  String get addTransactionTooltip;

  /// No description provided for @navOverview.
  ///
  /// In vi, this message translates to:
  /// **'Tổng quan'**
  String get navOverview;

  /// No description provided for @navTransactions.
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch'**
  String get navTransactions;

  /// No description provided for @navDebt.
  ///
  /// In vi, this message translates to:
  /// **'Nợ'**
  String get navDebt;

  /// No description provided for @navAssets.
  ///
  /// In vi, this message translates to:
  /// **'Tài sản'**
  String get navAssets;

  /// No description provided for @navPlan.
  ///
  /// In vi, this message translates to:
  /// **'Kế hoạch'**
  String get navPlan;

  /// No description provided for @navAnalysis.
  ///
  /// In vi, this message translates to:
  /// **'Phân tích'**
  String get navAnalysis;

  /// No description provided for @settingsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt'**
  String get settingsTitle;

  /// No description provided for @settingsWalletTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ví'**
  String get settingsWalletTitle;

  /// No description provided for @settingsWalletSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Tiền mặt, tài khoản, thẻ tín dụng, ví điện tử'**
  String get settingsWalletSubtitle;

  /// No description provided for @settingsCategoryTitle.
  ///
  /// In vi, this message translates to:
  /// **'Danh mục thu chi'**
  String get settingsCategoryTitle;

  /// No description provided for @settingsFamilyPlanTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nạp kế hoạch gia đình'**
  String get settingsFamilyPlanTitle;

  /// No description provided for @settingsFamilyPlanSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Lương, thưởng, hóa đơn, học phí Hấu, ILA và 3 khoản nợ (theo idea2.md)'**
  String get settingsFamilyPlanSubtitle;

  /// No description provided for @settingsHelpTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tác giả và hướng dẫn sử dụng'**
  String get settingsHelpTitle;

  /// No description provided for @settingsHelpSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Trợ giúp'**
  String get settingsHelpSubtitle;

  /// No description provided for @settingsAboutTitle.
  ///
  /// In vi, this message translates to:
  /// **'Giới thiệu'**
  String get settingsAboutTitle;

  /// No description provided for @settingsLanguageTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ngôn ngữ'**
  String get settingsLanguageTitle;

  /// No description provided for @settingsLanguageVi.
  ///
  /// In vi, this message translates to:
  /// **'Tiếng Việt'**
  String get settingsLanguageVi;

  /// No description provided for @settingsLanguageEn.
  ///
  /// In vi, this message translates to:
  /// **'English'**
  String get settingsLanguageEn;

  /// No description provided for @aboutAuthorLine.
  ///
  /// In vi, this message translates to:
  /// **'Tác giả: {author}'**
  String aboutAuthorLine(String author);

  /// No description provided for @aboutDataLocalOnly.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu chỉ lưu trên máy này (SQLite), không gửi đi đâu.'**
  String get aboutDataLocalOnly;

  /// No description provided for @familyPlanConfirmBody.
  ///
  /// In vi, this message translates to:
  /// **'Thêm vào app:\n• Lương 40 triệu/tháng, thưởng tháng 3 khoảng 80 triệu\n• Điện, nước, Internet, rác, ứng ông bà ngoại, bill ngân hàng (hằng tháng)\n• Học phí Hấu theo từng tháng, 8 kỳ ILA (mỗi 9 tháng)\n• Nợ ông bà nội 400 triệu, ông bà ngoại 130 triệu, ngân hàng 1,47 tỷ\n\nKhoản nào đã có cùng tên sẽ được bỏ qua. Tiếp tục?'**
  String get familyPlanConfirmBody;

  /// No description provided for @familyPlanConfirmButton.
  ///
  /// In vi, this message translates to:
  /// **'Nạp'**
  String get familyPlanConfirmButton;

  /// No description provided for @familyPlanNothingAdded.
  ///
  /// In vi, this message translates to:
  /// **'Đã có đủ, không thêm gì'**
  String get familyPlanNothingAdded;

  /// No description provided for @familyPlanAddedResult.
  ///
  /// In vi, this message translates to:
  /// **'Đã thêm {plans} khoản kế hoạch và {debts} khoản nợ'**
  String familyPlanAddedResult(String plans, String debts);

  /// No description provided for @categoryAddTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Thêm danh mục'**
  String get categoryAddTooltip;

  /// No description provided for @categoryTitle.
  ///
  /// In vi, this message translates to:
  /// **'Danh mục'**
  String get categoryTitle;

  /// No description provided for @categoryAddTitleExpense.
  ///
  /// In vi, this message translates to:
  /// **'Thêm danh mục chi'**
  String get categoryAddTitleExpense;

  /// No description provided for @categoryAddTitleIncome.
  ///
  /// In vi, this message translates to:
  /// **'Thêm danh mục thu'**
  String get categoryAddTitleIncome;

  /// No description provided for @categoryEditTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sửa danh mục'**
  String get categoryEditTitle;

  /// No description provided for @fieldName.
  ///
  /// In vi, this message translates to:
  /// **'Tên'**
  String get fieldName;

  /// No description provided for @categoryInUse.
  ///
  /// In vi, this message translates to:
  /// **'Danh mục đang được dùng, không xoá được'**
  String get categoryInUse;

  /// No description provided for @helpTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tác giả và hướng dẫn'**
  String get helpTitle;

  /// No description provided for @helpGuideHeader.
  ///
  /// In vi, this message translates to:
  /// **'Hướng dẫn sử dụng'**
  String get helpGuideHeader;

  /// No description provided for @helpDataLocalOnly.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu chỉ lưu trên máy này (SQLite), không gửi đi đâu. Gỡ app là mất dữ liệu.'**
  String get helpDataLocalOnly;

  /// No description provided for @txnFormTitleAdd.
  ///
  /// In vi, this message translates to:
  /// **'Thêm giao dịch'**
  String get txnFormTitleAdd;

  /// No description provided for @txnFormTitleEdit.
  ///
  /// In vi, this message translates to:
  /// **'Sửa giao dịch'**
  String get txnFormTitleEdit;

  /// No description provided for @txnDeleteConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Xoá giao dịch này?'**
  String get txnDeleteConfirm;

  /// No description provided for @errChooseWallet.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ví'**
  String get errChooseWallet;

  /// No description provided for @errEnterActualBalance.
  ///
  /// In vi, this message translates to:
  /// **'Nhập số dư thực tế'**
  String get errEnterActualBalance;

  /// No description provided for @errBalanceAlreadyMatches.
  ///
  /// In vi, this message translates to:
  /// **'Số dư đã khớp, không cần điều chỉnh'**
  String get errBalanceAlreadyMatches;

  /// No description provided for @errEnterAmount.
  ///
  /// In vi, this message translates to:
  /// **'Nhập số tiền'**
  String get errEnterAmount;

  /// No description provided for @errChooseDestWallet.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ví nhận'**
  String get errChooseDestWallet;

  /// No description provided for @errSameWallet.
  ///
  /// In vi, this message translates to:
  /// **'Ví chuyển và ví nhận phải khác nhau'**
  String get errSameWallet;

  /// No description provided for @errChooseCategory.
  ///
  /// In vi, this message translates to:
  /// **'Chọn danh mục'**
  String get errChooseCategory;

  /// No description provided for @debtRoleFallback.
  ///
  /// In vi, this message translates to:
  /// **'Khoản nợ'**
  String get debtRoleFallback;

  /// No description provided for @debtRoleDisbursement.
  ///
  /// In vi, this message translates to:
  /// **'Giải ngân (tiền vay nhận về / cho mượn)'**
  String get debtRoleDisbursement;

  /// No description provided for @debtRoleMore.
  ///
  /// In vi, this message translates to:
  /// **'Vay thêm / cho mượn thêm'**
  String get debtRoleMore;

  /// No description provided for @debtRoleRepay.
  ///
  /// In vi, this message translates to:
  /// **'Trả nợ / thu nợ'**
  String get debtRoleRepay;

  /// No description provided for @txnForEvent.
  ///
  /// In vi, this message translates to:
  /// **'Cho sự kiện: {ten}'**
  String txnForEvent(String ten);

  /// No description provided for @unlinkEventTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ gắn sự kiện'**
  String get unlinkEventTooltip;

  /// No description provided for @walletToAdjust.
  ///
  /// In vi, this message translates to:
  /// **'Ví cần điều chỉnh'**
  String get walletToAdjust;

  /// No description provided for @balanceInAppLabel.
  ///
  /// In vi, this message translates to:
  /// **'Số dư trong app: {value}'**
  String balanceInAppLabel(String value);

  /// No description provided for @debtBalanceValue.
  ///
  /// In vi, this message translates to:
  /// **'dư nợ {amount}'**
  String debtBalanceValue(String amount);

  /// No description provided for @actualDebtLabel.
  ///
  /// In vi, this message translates to:
  /// **'Dư nợ thực tế'**
  String get actualDebtLabel;

  /// No description provided for @actualBalanceLabel.
  ///
  /// In vi, this message translates to:
  /// **'Số dư thực tế'**
  String get actualBalanceLabel;

  /// No description provided for @diffWillRecord.
  ///
  /// In vi, this message translates to:
  /// **'Chênh lệch sẽ ghi: {amount}'**
  String diffWillRecord(String amount);

  /// No description provided for @amountLabel.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền'**
  String get amountLabel;

  /// No description provided for @fromWallet.
  ///
  /// In vi, this message translates to:
  /// **'Từ ví'**
  String get fromWallet;

  /// No description provided for @toWallet.
  ///
  /// In vi, this message translates to:
  /// **'Đến ví'**
  String get toWallet;

  /// No description provided for @quickAtm.
  ///
  /// In vi, this message translates to:
  /// **'Rút ATM'**
  String get quickAtm;

  /// No description provided for @quickPayCard.
  ///
  /// In vi, this message translates to:
  /// **'Trả thẻ tín dụng'**
  String get quickPayCard;

  /// No description provided for @transferFee.
  ///
  /// In vi, this message translates to:
  /// **'Phí chuyển (nếu có)'**
  String get transferFee;

  /// No description provided for @incomeToWallet.
  ///
  /// In vi, this message translates to:
  /// **'Vào ví'**
  String get incomeToWallet;

  /// No description provided for @expenseFromWallet.
  ///
  /// In vi, this message translates to:
  /// **'Chi từ ví'**
  String get expenseFromWallet;

  /// No description provided for @categoryLabel.
  ///
  /// In vi, this message translates to:
  /// **'Danh mục'**
  String get categoryLabel;

  /// No description provided for @outOfPlanTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ngoài kế hoạch'**
  String get outOfPlanTitle;

  /// No description provided for @outOfPlanSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Khoản phát sinh không dự tính trước'**
  String get outOfPlanSubtitle;

  /// No description provided for @walletDebtSuffix.
  ///
  /// In vi, this message translates to:
  /// **'nợ {amount}'**
  String walletDebtSuffix(String amount);

  /// No description provided for @txnScreenTitle.
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch'**
  String get txnScreenTitle;

  /// No description provided for @filterAll.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả'**
  String get filterAll;

  /// No description provided for @filterTransferAdjust.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển / điều chỉnh'**
  String get filterTransferAdjust;

  /// No description provided for @filterOutOfPlan.
  ///
  /// In vi, this message translates to:
  /// **'Ngoài kế hoạch'**
  String get filterOutOfPlan;

  /// No description provided for @filterDebt.
  ///
  /// In vi, this message translates to:
  /// **'Vay / trả nợ'**
  String get filterDebt;

  /// No description provided for @txnEmptyState.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có giao dịch.\nBấm + để thêm.'**
  String get txnEmptyState;

  /// No description provided for @txnTitleReceiveLoan.
  ///
  /// In vi, this message translates to:
  /// **'Nhận tiền vay'**
  String get txnTitleReceiveLoan;

  /// No description provided for @txnTitleLend.
  ///
  /// In vi, this message translates to:
  /// **'Cho mượn'**
  String get txnTitleLend;

  /// No description provided for @txnTitleBorrowMore.
  ///
  /// In vi, this message translates to:
  /// **'Vay thêm'**
  String get txnTitleBorrowMore;

  /// No description provided for @txnTitleLendMore.
  ///
  /// In vi, this message translates to:
  /// **'Cho mượn thêm'**
  String get txnTitleLendMore;

  /// No description provided for @txnTitleCollectDebt.
  ///
  /// In vi, this message translates to:
  /// **'Thu nợ'**
  String get txnTitleCollectDebt;

  /// No description provided for @txnTitleRepayDebt.
  ///
  /// In vi, this message translates to:
  /// **'Trả nợ'**
  String get txnTitleRepayDebt;

  /// No description provided for @txnTitleAdjustBalance.
  ///
  /// In vi, this message translates to:
  /// **'Điều chỉnh số dư'**
  String get txnTitleAdjustBalance;

  /// No description provided for @txnFeeSuffix.
  ///
  /// In vi, this message translates to:
  /// **'phí {amount}'**
  String txnFeeSuffix(String amount);

  /// No description provided for @txnOutOfPlanTag.
  ///
  /// In vi, this message translates to:
  /// **'ngoài kế hoạch'**
  String get txnOutOfPlanTag;

  /// No description provided for @txnDoneTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Đã hoàn tất'**
  String get txnDoneTooltip;

  /// No description provided for @txnNotDoneTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Chưa hoàn tất'**
  String get txnNotDoneTooltip;

  /// No description provided for @planScreenTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kế hoạch'**
  String get planScreenTitle;

  /// No description provided for @planTabBudget.
  ///
  /// In vi, this message translates to:
  /// **'Dự chi'**
  String get planTabBudget;

  /// No description provided for @planTabExpected.
  ///
  /// In vi, this message translates to:
  /// **'Thu – chi dự kiến'**
  String get planTabExpected;

  /// No description provided for @planTabEvents.
  ///
  /// In vi, this message translates to:
  /// **'Sự kiện'**
  String get planTabEvents;

  /// No description provided for @colExpected.
  ///
  /// In vi, this message translates to:
  /// **'Dự kiến'**
  String get colExpected;

  /// No description provided for @colActual.
  ///
  /// In vi, this message translates to:
  /// **'Thực tế'**
  String get colActual;

  /// No description provided for @rowRemaining.
  ///
  /// In vi, this message translates to:
  /// **'Còn lại'**
  String get rowRemaining;

  /// No description provided for @dailyBudgetLeft.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi ngày còn được chi ≈ {amount}'**
  String dailyBudgetLeft(String amount);

  /// No description provided for @overspent.
  ///
  /// In vi, this message translates to:
  /// **'Đã chi vượt dự kiến {amount}'**
  String overspent(String amount);

  /// No description provided for @daysLeftInPeriod.
  ///
  /// In vi, this message translates to:
  /// **'Còn {days} ngày trong kỳ · còn được chi {amount}'**
  String daysLeftInPeriod(String days, String amount);

  /// No description provided for @byCategoryTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi theo danh mục'**
  String get byCategoryTitle;

  /// No description provided for @budgetEmptyState.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dự kiến chi.\nThêm ở tab \"Thu – chi dự kiến\" hoặc \"Sự kiện\".'**
  String get budgetEmptyState;

  /// No description provided for @categoryUncategorizedFee.
  ///
  /// In vi, this message translates to:
  /// **'Chưa phân loại / phí'**
  String get categoryUncategorizedFee;

  /// No description provided for @addExpectedTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Thêm khoản dự kiến'**
  String get addExpectedTooltip;

  /// No description provided for @monthlyAverageTitle.
  ///
  /// In vi, this message translates to:
  /// **'Trung bình mỗi tháng (12 tháng tới, gồm sự kiện)'**
  String get monthlyAverageTitle;

  /// No description provided for @monthlyAverageSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Thu {income}\nChi {expense}\nDư {net}'**
  String monthlyAverageSubtitle(String income, String expense, String net);

  /// No description provided for @expectedIncomeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thu dự kiến (lương, thưởng, lì xì...)'**
  String get expectedIncomeTitle;

  /// No description provided for @expectedExpenseTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi dự kiến'**
  String get expectedExpenseTitle;

  /// No description provided for @fromDate.
  ///
  /// In vi, this message translates to:
  /// **'từ {date}'**
  String fromDate(String date);

  /// No description provided for @toDate.
  ///
  /// In vi, this message translates to:
  /// **'đến {date}'**
  String toDate(String date);

  /// No description provided for @expectedIncomeExample.
  ///
  /// In vi, this message translates to:
  /// **'VD: Lương 15.000 nghìn hằng tháng ngày 5'**
  String get expectedIncomeExample;

  /// No description provided for @expectedExpenseExample.
  ///
  /// In vi, this message translates to:
  /// **'VD: Ăn uống 100 nghìn hằng ngày'**
  String get expectedExpenseExample;

  /// No description provided for @planFormTitleAdd.
  ///
  /// In vi, this message translates to:
  /// **'Thêm khoản dự kiến'**
  String get planFormTitleAdd;

  /// No description provided for @planFormTitleEdit.
  ///
  /// In vi, this message translates to:
  /// **'Sửa khoản dự kiến'**
  String get planFormTitleEdit;

  /// No description provided for @errEnterAmountAndCategory.
  ///
  /// In vi, this message translates to:
  /// **'Nhập số tiền và chọn danh mục'**
  String get errEnterAmountAndCategory;

  /// No description provided for @planDefaultName.
  ///
  /// In vi, this message translates to:
  /// **'Khoản dự kiến'**
  String get planDefaultName;

  /// No description provided for @confirmDeletePlan.
  ///
  /// In vi, this message translates to:
  /// **'Xoá khoản \"{name}\"?'**
  String confirmDeletePlan(String name);

  /// No description provided for @nameOptionalHint.
  ///
  /// In vi, this message translates to:
  /// **'Tên (bỏ trống = tên danh mục)'**
  String get nameOptionalHint;

  /// No description provided for @nameExampleSalary.
  ///
  /// In vi, this message translates to:
  /// **'VD: Lương công ty, Thưởng cuối năm'**
  String get nameExampleSalary;

  /// No description provided for @amountPerOccurrence.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền mỗi lần'**
  String get amountPerOccurrence;

  /// No description provided for @walletToUse.
  ///
  /// In vi, this message translates to:
  /// **'Ví sử dụng'**
  String get walletToUse;

  /// No description provided for @cycleLabel.
  ///
  /// In vi, this message translates to:
  /// **'Chu kỳ'**
  String get cycleLabel;

  /// No description provided for @startFromLabel.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu từ (ngày xảy ra lần đầu)'**
  String get startFromLabel;

  /// No description provided for @endOptionalLabel.
  ///
  /// In vi, this message translates to:
  /// **'Kết thúc (tuỳ chọn)'**
  String get endOptionalLabel;

  /// No description provided for @cycleDaily.
  ///
  /// In vi, this message translates to:
  /// **'Hằng ngày'**
  String get cycleDaily;

  /// No description provided for @cycleWeekly.
  ///
  /// In vi, this message translates to:
  /// **'Hằng tuần'**
  String get cycleWeekly;

  /// No description provided for @cycleMonthly.
  ///
  /// In vi, this message translates to:
  /// **'Hằng tháng'**
  String get cycleMonthly;

  /// No description provided for @cycleQuarterly.
  ///
  /// In vi, this message translates to:
  /// **'Hằng quý'**
  String get cycleQuarterly;

  /// No description provided for @cycleYearly.
  ///
  /// In vi, this message translates to:
  /// **'Hằng năm'**
  String get cycleYearly;

  /// No description provided for @cycleOnce.
  ///
  /// In vi, this message translates to:
  /// **'Một lần'**
  String get cycleOnce;

  /// No description provided for @debtScreenTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nợ'**
  String get debtScreenTitle;

  /// No description provided for @debtTabOwe.
  ///
  /// In vi, this message translates to:
  /// **'Mình nợ'**
  String get debtTabOwe;

  /// No description provided for @debtTabOwed.
  ///
  /// In vi, this message translates to:
  /// **'Nợ mình'**
  String get debtTabOwed;

  /// No description provided for @addDebtTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Thêm khoản nợ'**
  String get addDebtTooltip;

  /// No description provided for @debtEmptyOwe.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có khoản vay nào.\nBấm + để thêm.'**
  String get debtEmptyOwe;

  /// No description provided for @debtEmptyOwed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa cho ai vay.\nBấm + để thêm.'**
  String get debtEmptyOwed;

  /// No description provided for @debtTotalOwe.
  ///
  /// In vi, this message translates to:
  /// **'Tổng còn phải trả'**
  String get debtTotalOwe;

  /// No description provided for @debtTotalOwed.
  ///
  /// In vi, this message translates to:
  /// **'Tổng còn chờ thu'**
  String get debtTotalOwed;

  /// No description provided for @debtSettled.
  ///
  /// In vi, this message translates to:
  /// **'Đã tất toán'**
  String get debtSettled;

  /// No description provided for @debtOverdue.
  ///
  /// In vi, this message translates to:
  /// **'Quá hạn'**
  String get debtOverdue;

  /// No description provided for @debtPaidProgressOwe.
  ///
  /// In vi, this message translates to:
  /// **'Đã trả {paid} / {total}'**
  String debtPaidProgressOwe(String paid, String total);

  /// No description provided for @debtPaidProgressOwed.
  ///
  /// In vi, this message translates to:
  /// **'Đã thu {paid} / {total}'**
  String debtPaidProgressOwed(String paid, String total);

  /// No description provided for @debtRemainingLabel.
  ///
  /// In vi, this message translates to:
  /// **'Còn'**
  String get debtRemainingLabel;

  /// No description provided for @debtDueDate.
  ///
  /// In vi, this message translates to:
  /// **'Hạn {date}'**
  String debtDueDate(String date);

  /// No description provided for @debtInterestRate.
  ///
  /// In vi, this message translates to:
  /// **'Lãi {rate}%/năm'**
  String debtInterestRate(String rate);

  /// No description provided for @debtMinPayment.
  ///
  /// In vi, this message translates to:
  /// **'Trả {amount}/tháng'**
  String debtMinPayment(String amount);

  /// No description provided for @debtFormTitleAdd.
  ///
  /// In vi, this message translates to:
  /// **'Thêm khoản nợ'**
  String get debtFormTitleAdd;

  /// No description provided for @debtFormTitleEdit.
  ///
  /// In vi, this message translates to:
  /// **'Sửa khoản nợ'**
  String get debtFormTitleEdit;

  /// No description provided for @errEnterNameAndPrincipal.
  ///
  /// In vi, this message translates to:
  /// **'Nhập tên khoản nợ và số tiền gốc'**
  String get errEnterNameAndPrincipal;

  /// No description provided for @debtTypeOwe.
  ///
  /// In vi, this message translates to:
  /// **'Mình đi vay'**
  String get debtTypeOwe;

  /// No description provided for @debtTypeOwed.
  ///
  /// In vi, this message translates to:
  /// **'Mình cho vay'**
  String get debtTypeOwed;

  /// No description provided for @debtNameLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tên khoản'**
  String get debtNameLabel;

  /// No description provided for @debtNameHintOwe.
  ///
  /// In vi, this message translates to:
  /// **'VD: Vay mua nhà'**
  String get debtNameHintOwe;

  /// No description provided for @debtNameHintOwed.
  ///
  /// In vi, this message translates to:
  /// **'VD: Cho anh Nam mượn'**
  String get debtNameHintOwed;

  /// No description provided for @debtPartnerOwe.
  ///
  /// In vi, this message translates to:
  /// **'Vay của ai / ngân hàng nào'**
  String get debtPartnerOwe;

  /// No description provided for @debtPartnerOwed.
  ///
  /// In vi, this message translates to:
  /// **'Người mượn'**
  String get debtPartnerOwed;

  /// No description provided for @principalAmount.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền gốc'**
  String get principalAmount;

  /// No description provided for @loanDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày vay'**
  String get loanDate;

  /// No description provided for @lendDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày cho vay'**
  String get lendDate;

  /// No description provided for @dueDateLabel.
  ///
  /// In vi, this message translates to:
  /// **'Hạn trả'**
  String get dueDateLabel;

  /// No description provided for @interestRateLabel.
  ///
  /// In vi, this message translates to:
  /// **'Lãi suất (bỏ trống nếu không lãi)'**
  String get interestRateLabel;

  /// No description provided for @perYearSuffix.
  ///
  /// In vi, this message translates to:
  /// **'%/năm'**
  String get perYearSuffix;

  /// No description provided for @minMonthlyPayment.
  ///
  /// In vi, this message translates to:
  /// **'Trả tối thiểu mỗi tháng (dùng cho dự báo)'**
  String get minMonthlyPayment;

  /// No description provided for @loanAlreadyInWallet.
  ///
  /// In vi, this message translates to:
  /// **'Tiền vay đã vào ví'**
  String get loanAlreadyInWallet;

  /// No description provided for @lendFromWallet.
  ///
  /// In vi, this message translates to:
  /// **'Tiền cho vay lấy từ ví'**
  String get lendFromWallet;

  /// No description provided for @autoRecordTxnSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Tự ghi giao dịch để số dư ví đúng'**
  String get autoRecordTxnSubtitle;

  /// No description provided for @confirmDeleteDebt.
  ///
  /// In vi, this message translates to:
  /// **'Xoá khoản nợ \"{name}\" và {count} giao dịch liên quan?'**
  String confirmDeleteDebt(String name, String count);

  /// No description provided for @debtDetailRemainingOwe.
  ///
  /// In vi, this message translates to:
  /// **'Còn phải trả'**
  String get debtDetailRemainingOwe;

  /// No description provided for @debtDetailRemainingOwed.
  ///
  /// In vi, this message translates to:
  /// **'Còn chờ thu'**
  String get debtDetailRemainingOwed;

  /// No description provided for @debtPrincipalPaidOwe.
  ///
  /// In vi, this message translates to:
  /// **'Gốc {principal} · đã trả {paid}'**
  String debtPrincipalPaidOwe(String principal, String paid);

  /// No description provided for @debtPrincipalPaidOwed.
  ///
  /// In vi, this message translates to:
  /// **'Gốc {principal} · đã thu {paid}'**
  String debtPrincipalPaidOwed(String principal, String paid);

  /// No description provided for @debtLenderLine.
  ///
  /// In vi, this message translates to:
  /// **'Vay của: {name}'**
  String debtLenderLine(String name);

  /// No description provided for @debtBorrowerLine.
  ///
  /// In vi, this message translates to:
  /// **'Người mượn: {name}'**
  String debtBorrowerLine(String name);

  /// No description provided for @debtDueLine.
  ///
  /// In vi, this message translates to:
  /// **'Hạn trả: {date}'**
  String debtDueLine(String date);

  /// No description provided for @debtInterestLine.
  ///
  /// In vi, this message translates to:
  /// **'Lãi suất: {rate}%/năm'**
  String debtInterestLine(String rate);

  /// No description provided for @recordRepay.
  ///
  /// In vi, this message translates to:
  /// **'Ghi trả nợ'**
  String get recordRepay;

  /// No description provided for @recordCollect.
  ///
  /// In vi, this message translates to:
  /// **'Ghi thu nợ'**
  String get recordCollect;

  /// No description provided for @historyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử'**
  String get historyTitle;

  /// No description provided for @debtNoPaymentYet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có lần trả nào'**
  String get debtNoPaymentYet;

  /// No description provided for @amountSuggestionRemaining.
  ///
  /// In vi, this message translates to:
  /// **'Còn nợ {amount}'**
  String amountSuggestionRemaining(String amount);

  /// No description provided for @principalLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tiền gốc'**
  String get principalLabel;

  /// No description provided for @interestLabelOptional.
  ///
  /// In vi, this message translates to:
  /// **'Tiền lãi (nếu có)'**
  String get interestLabelOptional;

  /// No description provided for @payFromWallet.
  ///
  /// In vi, this message translates to:
  /// **'Trả từ ví'**
  String get payFromWallet;

  /// No description provided for @receiveIntoWallet.
  ///
  /// In vi, this message translates to:
  /// **'Nhận vào ví'**
  String get receiveIntoWallet;

  /// No description provided for @interestNote.
  ///
  /// In vi, this message translates to:
  /// **'Lãi {name}'**
  String interestNote(String name);

  /// No description provided for @assetScreenTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tài sản tích lũy'**
  String get assetScreenTitle;

  /// No description provided for @addAssetTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Thêm tài sản'**
  String get addAssetTooltip;

  /// No description provided for @assetEmptyState.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có tài sản tích lũy.\nBấm + để thêm vàng, USD, đất đai hoặc chứng khoán.'**
  String get assetEmptyState;

  /// No description provided for @assetTotalValueTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tổng giá trị quy đổi'**
  String get assetTotalValueTitle;

  /// No description provided for @assetTotalValueSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Tính theo giá/tỷ giá bạn đã nhập'**
  String get assetTotalValueSubtitle;

  /// No description provided for @assetTypeGold.
  ///
  /// In vi, this message translates to:
  /// **'Vàng'**
  String get assetTypeGold;

  /// No description provided for @assetTypeUsd.
  ///
  /// In vi, this message translates to:
  /// **'USD'**
  String get assetTypeUsd;

  /// No description provided for @assetTypeLand.
  ///
  /// In vi, this message translates to:
  /// **'Đất đai'**
  String get assetTypeLand;

  /// No description provided for @assetTypeStock.
  ///
  /// In vi, this message translates to:
  /// **'Chứng khoán'**
  String get assetTypeStock;

  /// No description provided for @assetTypeCash.
  ///
  /// In vi, this message translates to:
  /// **'Tiền mặt'**
  String get assetTypeCash;

  /// No description provided for @cashAmountLabel.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền'**
  String get cashAmountLabel;

  /// No description provided for @assetFormTitleAdd.
  ///
  /// In vi, this message translates to:
  /// **'Thêm tài sản'**
  String get assetFormTitleAdd;

  /// No description provided for @assetFormTitleEdit.
  ///
  /// In vi, this message translates to:
  /// **'Sửa tài sản'**
  String get assetFormTitleEdit;

  /// No description provided for @assetDeleteTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Xóa tài sản'**
  String get assetDeleteTooltip;

  /// No description provided for @confirmDeleteAsset.
  ///
  /// In vi, this message translates to:
  /// **'Xóa tài sản \"{name}\"?'**
  String confirmDeleteAsset(String name);

  /// No description provided for @errAssetFields.
  ///
  /// In vi, this message translates to:
  /// **'Nhập tên, số lượng và giá mỗi đơn vị lớn hơn 0'**
  String get errAssetFields;

  /// No description provided for @assetTypeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Loại tài sản'**
  String get assetTypeLabel;

  /// No description provided for @assetNameLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tên tài sản'**
  String get assetNameLabel;

  /// No description provided for @assetNameHint.
  ///
  /// In vi, this message translates to:
  /// **'VD: Vàng cưới, Đất ở quê'**
  String get assetNameHint;

  /// No description provided for @quantityLabel.
  ///
  /// In vi, this message translates to:
  /// **'Số lượng'**
  String get quantityLabel;

  /// No description provided for @unitLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đơn vị'**
  String get unitLabel;

  /// No description provided for @exchangeRateLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tỷ giá (₫/USD)'**
  String get exchangeRateLabel;

  /// No description provided for @pricePerUnitLabel.
  ///
  /// In vi, this message translates to:
  /// **'Giá mỗi đơn vị (₫)'**
  String get pricePerUnitLabel;

  /// No description provided for @convertedValueTitle.
  ///
  /// In vi, this message translates to:
  /// **'Giá trị quy đổi sang VND'**
  String get convertedValueTitle;

  /// No description provided for @goalSectionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Mục tiêu'**
  String get goalSectionTitle;

  /// No description provided for @addGoalButton.
  ///
  /// In vi, this message translates to:
  /// **'Thêm mục tiêu'**
  String get addGoalButton;

  /// No description provided for @goalEmptyState.
  ///
  /// In vi, this message translates to:
  /// **'Thêm mục tiêu như trả nợ, định cư, mua nhà hoặc mua xe.'**
  String get goalEmptyState;

  /// No description provided for @editGoalTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Sửa mục tiêu'**
  String get editGoalTooltip;

  /// No description provided for @deleteGoalTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Xóa mục tiêu'**
  String get deleteGoalTooltip;

  /// No description provided for @confirmDeleteGoal.
  ///
  /// In vi, this message translates to:
  /// **'Xóa mục tiêu \"{name}\"?'**
  String confirmDeleteGoal(String name);

  /// No description provided for @goalFormTitleAdd.
  ///
  /// In vi, this message translates to:
  /// **'Thêm mục tiêu'**
  String get goalFormTitleAdd;

  /// No description provided for @goalFormTitleEdit.
  ///
  /// In vi, this message translates to:
  /// **'Sửa mục tiêu'**
  String get goalFormTitleEdit;

  /// No description provided for @errEnterGoalName.
  ///
  /// In vi, this message translates to:
  /// **'Nhập tên mục tiêu'**
  String get errEnterGoalName;

  /// No description provided for @chooseImageButton.
  ///
  /// In vi, this message translates to:
  /// **'Chọn hình'**
  String get chooseImageButton;

  /// No description provided for @goalNameLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tên mục tiêu'**
  String get goalNameLabel;

  /// No description provided for @goalNameHint.
  ///
  /// In vi, this message translates to:
  /// **'VD: Trả nợ, định cư, mua nhà, mua xe'**
  String get goalNameHint;

  /// No description provided for @walletScreenTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ví'**
  String get walletScreenTitle;

  /// No description provided for @addWalletTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Thêm ví'**
  String get addWalletTooltip;

  /// No description provided for @walletArchivedSuffix.
  ///
  /// In vi, this message translates to:
  /// **' (đã lưu trữ)'**
  String get walletArchivedSuffix;

  /// No description provided for @errEnterWalletName.
  ///
  /// In vi, this message translates to:
  /// **'Nhập tên ví'**
  String get errEnterWalletName;

  /// No description provided for @walletHasTxnCannotDelete.
  ///
  /// In vi, this message translates to:
  /// **'Ví đã có giao dịch, không xoá được. Hãy bật \"Lưu trữ\" để ẩn ví.'**
  String get walletHasTxnCannotDelete;

  /// No description provided for @confirmDeleteWallet.
  ///
  /// In vi, this message translates to:
  /// **'Xoá ví \"{name}\"?'**
  String confirmDeleteWallet(String name);

  /// No description provided for @dayOrdinal.
  ///
  /// In vi, this message translates to:
  /// **'Ngày {n}'**
  String dayOrdinal(String n);

  /// No description provided for @walletFormTitleAdd.
  ///
  /// In vi, this message translates to:
  /// **'Thêm ví'**
  String get walletFormTitleAdd;

  /// No description provided for @walletFormTitleEdit.
  ///
  /// In vi, this message translates to:
  /// **'Sửa ví'**
  String get walletFormTitleEdit;

  /// No description provided for @walletTypeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Loại'**
  String get walletTypeLabel;

  /// No description provided for @walletNameLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tên ví'**
  String get walletNameLabel;

  /// No description provided for @walletNameHintCard.
  ///
  /// In vi, this message translates to:
  /// **'VD: Thẻ VCB'**
  String get walletNameHintCard;

  /// No description provided for @walletNameHintAccount.
  ///
  /// In vi, this message translates to:
  /// **'VD: Tài khoản lương'**
  String get walletNameHintAccount;

  /// No description provided for @currentDebtLabel.
  ///
  /// In vi, this message translates to:
  /// **'Dư nợ hiện tại (lúc bắt đầu dùng app)'**
  String get currentDebtLabel;

  /// No description provided for @currentBalanceLabel.
  ///
  /// In vi, this message translates to:
  /// **'Số dư hiện tại (lúc bắt đầu dùng app)'**
  String get currentBalanceLabel;

  /// No description provided for @creditLimitLabel.
  ///
  /// In vi, this message translates to:
  /// **'Hạn mức thẻ'**
  String get creditLimitLabel;

  /// No description provided for @statementDateLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ngày sao kê'**
  String get statementDateLabel;

  /// No description provided for @paymentDueDateLabel.
  ///
  /// In vi, this message translates to:
  /// **'Hạn thanh toán'**
  String get paymentDueDateLabel;

  /// No description provided for @cardInterestRateLabel.
  ///
  /// In vi, this message translates to:
  /// **'Lãi suất thẻ'**
  String get cardInterestRateLabel;

  /// No description provided for @archiveTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lưu trữ (ẩn ví)'**
  String get archiveTitle;

  /// No description provided for @archiveSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Ví không dùng nữa; lịch sử vẫn giữ'**
  String get archiveSubtitle;

  /// No description provided for @walletEditTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Sửa ví'**
  String get walletEditTooltip;

  /// No description provided for @cardDebtLabel.
  ///
  /// In vi, this message translates to:
  /// **'Dư nợ thẻ'**
  String get cardDebtLabel;

  /// No description provided for @balanceLabel.
  ///
  /// In vi, this message translates to:
  /// **'Số dư'**
  String get balanceLabel;

  /// No description provided for @creditLimitLine.
  ///
  /// In vi, this message translates to:
  /// **'Hạn mức {limit} · còn {available}'**
  String creditLimitLine(String limit, String available);

  /// No description provided for @statementDay.
  ///
  /// In vi, this message translates to:
  /// **'Sao kê ngày {day}'**
  String statementDay(String day);

  /// No description provided for @paymentDueDay.
  ///
  /// In vi, this message translates to:
  /// **'hạn thanh toán ngày {day}'**
  String paymentDueDay(String day);

  /// No description provided for @interestPerYear.
  ///
  /// In vi, this message translates to:
  /// **'lãi {rate}%/năm'**
  String interestPerYear(String rate);

  /// No description provided for @payCardButton.
  ///
  /// In vi, this message translates to:
  /// **'Trả thẻ'**
  String get payCardButton;

  /// No description provided for @transferMoneyButton.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển tiền'**
  String get transferMoneyButton;

  /// No description provided for @adjustBalanceButton.
  ///
  /// In vi, this message translates to:
  /// **'Điều chỉnh số dư'**
  String get adjustBalanceButton;

  /// No description provided for @walletHistoryEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có giao dịch'**
  String get walletHistoryEmpty;

  /// No description provided for @overviewTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tổng quan'**
  String get overviewTitle;

  /// No description provided for @incomeExpenseChartTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thu và chi'**
  String get incomeExpenseChartTitle;

  /// No description provided for @totalExpenseLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tổng chi'**
  String get totalExpenseLabel;

  /// No description provided for @otherCategory.
  ///
  /// In vi, this message translates to:
  /// **'Khác'**
  String get otherCategory;

  /// No description provided for @transferFeeCategory.
  ///
  /// In vi, this message translates to:
  /// **'Phí chuyển tiền'**
  String get transferFeeCategory;

  /// No description provided for @vsPreviousPeriod.
  ///
  /// In vi, this message translates to:
  /// **'{arrow} {percent} so kỳ trước'**
  String vsPreviousPeriod(String arrow, String percent);

  /// No description provided for @upcoming30DaysTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sắp tới (30 ngày)'**
  String get upcoming30DaysTitle;

  /// No description provided for @eventsApprox.
  ///
  /// In vi, this message translates to:
  /// **'Sự kiện ≈ {amount}'**
  String eventsApprox(String amount);

  /// No description provided for @dueRepayment.
  ///
  /// In vi, this message translates to:
  /// **'Hạn trả: {name}'**
  String dueRepayment(String name);

  /// No description provided for @overdueTag.
  ///
  /// In vi, this message translates to:
  /// **' — QUÁ HẠN'**
  String get overdueTag;

  /// No description provided for @cardPaymentDue.
  ///
  /// In vi, this message translates to:
  /// **'Hạn thanh toán thẻ {wallet}'**
  String cardPaymentDue(String wallet);

  /// No description provided for @occurrenceIndex.
  ///
  /// In vi, this message translates to:
  /// **' — lần {n}'**
  String occurrenceIndex(String n);

  /// No description provided for @chartNoIncomeExpense.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thu chi trong kỳ này'**
  String get chartNoIncomeExpense;

  /// No description provided for @chartNoExpense.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có khoản chi nào'**
  String get chartNoExpense;

  /// No description provided for @chartNotEnoughData.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đủ dữ liệu để vẽ'**
  String get chartNotEnoughData;

  /// No description provided for @analysisScreenTitle.
  ///
  /// In vi, this message translates to:
  /// **'Phân tích'**
  String get analysisScreenTitle;

  /// No description provided for @analysisTabUnplanned.
  ///
  /// In vi, this message translates to:
  /// **'Ngoài dự tính'**
  String get analysisTabUnplanned;

  /// No description provided for @analysisTabDebtScenario.
  ///
  /// In vi, this message translates to:
  /// **'Trả nợ & kịch bản'**
  String get analysisTabDebtScenario;

  /// No description provided for @strategyInterestFirst.
  ///
  /// In vi, this message translates to:
  /// **'Lãi cao trước'**
  String get strategyInterestFirst;

  /// No description provided for @strategySmallDebtFirst.
  ///
  /// In vi, this message translates to:
  /// **'Nợ nhỏ trước'**
  String get strategySmallDebtFirst;

  /// No description provided for @todayDateHeader.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay {date} — {lunar}'**
  String todayDateHeader(String date, String lunar);

  /// No description provided for @addEventTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Thêm sự kiện'**
  String get addEventTooltip;

  /// No description provided for @addSampleTetButton.
  ///
  /// In vi, this message translates to:
  /// **'Thêm lễ Tết mẫu'**
  String get addSampleTetButton;

  /// No description provided for @sampleTetAlreadyAdded.
  ///
  /// In vi, this message translates to:
  /// **'Đã có đủ lễ Tết mẫu'**
  String get sampleTetAlreadyAdded;

  /// No description provided for @sampleTetAdded.
  ///
  /// In vi, this message translates to:
  /// **'Đã thêm {n} sự kiện mẫu'**
  String sampleTetAdded(String n);

  /// No description provided for @pastUnrecordedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đã qua, chưa ghi chi'**
  String get pastUnrecordedTitle;

  /// No description provided for @eventEmptyState.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có sự kiện.\nThêm sinh nhật, ngày giỗ...'**
  String get eventEmptyState;

  /// No description provided for @monthHeader.
  ///
  /// In vi, this message translates to:
  /// **'Tháng {month}/{year}'**
  String monthHeader(String month, String year);

  /// No description provided for @expectedAmount.
  ///
  /// In vi, this message translates to:
  /// **'Dự kiến {amount}'**
  String expectedAmount(String amount);

  /// No description provided for @disabledEventsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang tắt'**
  String get disabledEventsTitle;

  /// No description provided for @todayTag.
  ///
  /// In vi, this message translates to:
  /// **'HÔM NAY'**
  String get todayTag;

  /// No description provided for @daysLeft.
  ///
  /// In vi, this message translates to:
  /// **'còn {n} ngày'**
  String daysLeft(String n);

  /// No description provided for @recordIncomeButton.
  ///
  /// In vi, this message translates to:
  /// **'Ghi thu'**
  String get recordIncomeButton;

  /// No description provided for @recordExpenseButton.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chi'**
  String get recordExpenseButton;

  /// No description provided for @eventFormTitleAdd.
  ///
  /// In vi, this message translates to:
  /// **'Thêm sự kiện'**
  String get eventFormTitleAdd;

  /// No description provided for @eventFormTitleEdit.
  ///
  /// In vi, this message translates to:
  /// **'Sửa sự kiện'**
  String get eventFormTitleEdit;

  /// No description provided for @errEnterEventName.
  ///
  /// In vi, this message translates to:
  /// **'Nhập tên sự kiện'**
  String get errEnterEventName;

  /// No description provided for @confirmDeleteEvent.
  ///
  /// In vi, this message translates to:
  /// **'Xoá sự kiện \"{name}\"?'**
  String confirmDeleteEvent(String name);

  /// No description provided for @eventTypeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Loại'**
  String get eventTypeLabel;

  /// No description provided for @eventNameHint.
  ///
  /// In vi, this message translates to:
  /// **'VD: Giỗ ông nội, Sinh nhật mẹ'**
  String get eventNameHint;

  /// No description provided for @relatedPersonLabel.
  ///
  /// In vi, this message translates to:
  /// **'Người liên quan / quan hệ'**
  String get relatedPersonLabel;

  /// No description provided for @lunarDecember.
  ///
  /// In vi, this message translates to:
  /// **'12 (Chạp)'**
  String get lunarDecember;

  /// No description provided for @repeatYearlyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lặp lại hằng năm'**
  String get repeatYearlyTitle;

  /// No description provided for @birthYearOptional.
  ///
  /// In vi, this message translates to:
  /// **'Năm sinh (để tính tuổi, tuỳ chọn)'**
  String get birthYearOptional;

  /// No description provided for @deathYearLunar.
  ///
  /// In vi, this message translates to:
  /// **'Năm mất (âm lịch, để tính giỗ lần thứ mấy)'**
  String get deathYearLunar;

  /// No description provided for @startYearOptional.
  ///
  /// In vi, this message translates to:
  /// **'Năm bắt đầu (tuỳ chọn)'**
  String get startYearOptional;

  /// No description provided for @originYearOptional.
  ///
  /// In vi, this message translates to:
  /// **'Năm gốc (tuỳ chọn)'**
  String get originYearOptional;

  /// No description provided for @mustPayLabel.
  ///
  /// In vi, this message translates to:
  /// **'Phải chi'**
  String get mustPayLabel;

  /// No description provided for @willReceiveLabel.
  ///
  /// In vi, this message translates to:
  /// **'Được nhận'**
  String get willReceiveLabel;

  /// No description provided for @expectedAmountLabel.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền dự kiến'**
  String get expectedAmountLabel;

  /// No description provided for @enabledTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đang bật'**
  String get enabledTitle;

  /// No description provided for @enabledSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Tắt thì không tính vào dự chi'**
  String get enabledSubtitle;

  /// No description provided for @lastYearSpent.
  ///
  /// In vi, this message translates to:
  /// **'Năm {year} đã chi {amount}'**
  String lastYearSpent(String year, String amount);

  /// No description provided for @lastYearReceived.
  ///
  /// In vi, this message translates to:
  /// **'Năm {year} đã nhận {amount}'**
  String lastYearReceived(String year, String amount);

  /// No description provided for @lunarFallsOn.
  ///
  /// In vi, this message translates to:
  /// **'Năm âm {year} rơi vào {weekday}, {date} dương lịch'**
  String lunarFallsOn(String year, String weekday, String date);

  /// No description provided for @eventTypeBirthday.
  ///
  /// In vi, this message translates to:
  /// **'Sinh nhật'**
  String get eventTypeBirthday;

  /// No description provided for @eventTypeMemorial.
  ///
  /// In vi, this message translates to:
  /// **'Đám giỗ'**
  String get eventTypeMemorial;

  /// No description provided for @eventTypeWedding.
  ///
  /// In vi, this message translates to:
  /// **'Cưới / hiếu / hỉ'**
  String get eventTypeWedding;

  /// No description provided for @eventTypeHoliday.
  ///
  /// In vi, this message translates to:
  /// **'Lễ, Tết'**
  String get eventTypeHoliday;

  /// No description provided for @eventTypeAnniversary.
  ///
  /// In vi, this message translates to:
  /// **'Kỷ niệm'**
  String get eventTypeAnniversary;

  /// No description provided for @calendarSolar.
  ///
  /// In vi, this message translates to:
  /// **'Dương lịch'**
  String get calendarSolar;

  /// No description provided for @calendarLunar.
  ///
  /// In vi, this message translates to:
  /// **'Âm lịch'**
  String get calendarLunar;

  /// No description provided for @walletTypeCash.
  ///
  /// In vi, this message translates to:
  /// **'Tiền mặt'**
  String get walletTypeCash;

  /// No description provided for @walletTypeAccount.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản ngân hàng'**
  String get walletTypeAccount;

  /// No description provided for @walletTypeCard.
  ///
  /// In vi, this message translates to:
  /// **'Thẻ tín dụng'**
  String get walletTypeCard;

  /// No description provided for @walletTypeEwallet.
  ///
  /// In vi, this message translates to:
  /// **'Ví điện tử'**
  String get walletTypeEwallet;

  /// No description provided for @debtTypeOweFull.
  ///
  /// In vi, this message translates to:
  /// **'Mình nợ (đi vay)'**
  String get debtTypeOweFull;

  /// No description provided for @debtTypeOwedFull.
  ///
  /// In vi, this message translates to:
  /// **'Nợ mình (cho vay)'**
  String get debtTypeOwedFull;

  /// No description provided for @previousImageTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Hình trước'**
  String get previousImageTooltip;

  /// No description provided for @nextImageTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Hình sau'**
  String get nextImageTooltip;

  /// No description provided for @viewAllButton.
  ///
  /// In vi, this message translates to:
  /// **'Xem tất cả'**
  String get viewAllButton;

  /// No description provided for @settingsDataHeader.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu'**
  String get settingsDataHeader;

  /// No description provided for @settingsDataFolderTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thư mục dữ liệu'**
  String get settingsDataFolderTitle;

  /// No description provided for @settingsDeleteBackupsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xoá các bản sao lưu cũ'**
  String get settingsDeleteBackupsTitle;

  /// No description provided for @settingsBackupCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} bản sao lưu (.bak)'**
  String settingsBackupCount(String count);

  /// No description provided for @settingsResetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đặt lại dữ liệu hiện tại'**
  String get settingsResetTitle;

  /// No description provided for @settingsResetSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Xoá hết, quay về như mới cài (tự sao lưu trước)'**
  String get settingsResetSubtitle;

  /// No description provided for @deleteBackupsConfirmTitle.
  ///
  /// In vi, this message translates to:
  /// **'XOÁ bản sao lưu cũ?'**
  String get deleteBackupsConfirmTitle;

  /// No description provided for @deleteBackupsConfirmBody.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đang XOÁ {count} bản sao lưu cũ (.bak). Dữ liệu đang dùng không bị ảnh hưởng, nhưng sau đó không khôi phục được từ các bản này nữa.\n\nBạn có chắc chắn không?'**
  String deleteBackupsConfirmBody(String count);

  /// No description provided for @deleteBackupsConfirmButton.
  ///
  /// In vi, this message translates to:
  /// **'Xoá bản sao lưu'**
  String get deleteBackupsConfirmButton;

  /// No description provided for @deleteBackupsDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã xoá {count} bản sao lưu'**
  String deleteBackupsDone(String count);

  /// No description provided for @noBackups.
  ///
  /// In vi, this message translates to:
  /// **'Không có bản sao lưu nào'**
  String get noBackups;

  /// No description provided for @resetConfirmTitle.
  ///
  /// In vi, this message translates to:
  /// **'ĐẶT LẠI dữ liệu hiện tại?'**
  String get resetConfirmTitle;

  /// No description provided for @resetConfirmBody.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đang ĐẶT LẠI dữ liệu: toàn bộ ví, giao dịch, nợ, kế hoạch, sự kiện, mục tiêu và tài sản sẽ bị xoá, app quay về như mới cài. Trước đó app tự sao lưu ra một file .bak.\n\nBạn có chắc chắn không?'**
  String get resetConfirmBody;

  /// No description provided for @resetConfirmButton.
  ///
  /// In vi, this message translates to:
  /// **'Đặt lại'**
  String get resetConfirmButton;

  /// No description provided for @resetDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã đặt lại dữ liệu. Bản sao lưu: {file}'**
  String resetDone(String file);

  /// No description provided for @resetDoneNoBackup.
  ///
  /// In vi, this message translates to:
  /// **'Đã đặt lại dữ liệu'**
  String get resetDoneNoBackup;

  /// No description provided for @dailySpendingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiêu mỗi ngày'**
  String get dailySpendingTitle;

  /// No description provided for @dailyColToday.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay'**
  String get dailyColToday;

  /// No description provided for @dailyColWeekAvg.
  ///
  /// In vi, this message translates to:
  /// **'TB/ngày tuần'**
  String get dailyColWeekAvg;

  /// No description provided for @dailyColMonthAvg.
  ///
  /// In vi, this message translates to:
  /// **'TB/ngày tháng'**
  String get dailyColMonthAvg;

  /// No description provided for @dailyRowTotal.
  ///
  /// In vi, this message translates to:
  /// **'Tổng chi'**
  String get dailyRowTotal;

  /// No description provided for @dailyRowFood.
  ///
  /// In vi, this message translates to:
  /// **'Ăn uống'**
  String get dailyRowFood;

  /// No description provided for @dailyRowShopping.
  ///
  /// In vi, this message translates to:
  /// **'Mua sắm'**
  String get dailyRowShopping;

  /// No description provided for @dailyRowUnplanned.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại lệ'**
  String get dailyRowUnplanned;

  /// No description provided for @dailyRecentDays.
  ///
  /// In vi, this message translates to:
  /// **'7 ngày gần đây'**
  String get dailyRecentDays;

  /// No description provided for @dailyDayDetail.
  ///
  /// In vi, this message translates to:
  /// **'Ăn uống {food} · Mua sắm {shopping} · Ngoại lệ {unplanned}'**
  String dailyDayDetail(String food, String shopping, String unplanned);

  /// No description provided for @dailyAboveAvg.
  ///
  /// In vi, this message translates to:
  /// **'Cao hơn trung bình {period} ({amount}/ngày)'**
  String dailyAboveAvg(String period, String amount);

  /// No description provided for @dailyBelowAvg.
  ///
  /// In vi, this message translates to:
  /// **'Thấp hơn trung bình {period} ({amount}/ngày)'**
  String dailyBelowAvg(String period, String amount);

  /// No description provided for @dailyEqualAvg.
  ///
  /// In vi, this message translates to:
  /// **'Bằng trung bình {period} ({amount}/ngày)'**
  String dailyEqualAvg(String period, String amount);

  /// No description provided for @dailyPeriodWeek.
  ///
  /// In vi, this message translates to:
  /// **'tuần'**
  String get dailyPeriodWeek;

  /// No description provided for @dailyPeriodMonth.
  ///
  /// In vi, this message translates to:
  /// **'tháng'**
  String get dailyPeriodMonth;

  /// No description provided for @dailyWeekShort.
  ///
  /// In vi, this message translates to:
  /// **'Tuần'**
  String get dailyWeekShort;

  /// No description provided for @dailyMonthShort.
  ///
  /// In vi, this message translates to:
  /// **'Tháng'**
  String get dailyMonthShort;

  /// No description provided for @dailyNote.
  ///
  /// In vi, this message translates to:
  /// **'Ngoại lệ: chi gắn cờ ngoài kế hoạch hoặc thuộc danh mục không có dự kiến trong tháng. Trung bình = tổng chi các ngày đã qua của tuần/tháng (gồm hôm nay) ÷ số ngày đó.'**
  String get dailyNote;

  /// No description provided for @allowanceTitle.
  ///
  /// In vi, this message translates to:
  /// **'Mức nên tiêu mỗi ngày'**
  String get allowanceTitle;

  /// No description provided for @allowanceLeftThisMonth.
  ///
  /// In vi, this message translates to:
  /// **'Còn lại tháng này (thu − chi)'**
  String get allowanceLeftThisMonth;

  /// No description provided for @allowancePlannedUnspent.
  ///
  /// In vi, this message translates to:
  /// **'Dự chi tháng này chưa chi'**
  String get allowancePlannedUnspent;

  /// No description provided for @allowanceFreeToSpend.
  ///
  /// In vi, this message translates to:
  /// **'Còn được tiêu'**
  String get allowanceFreeToSpend;

  /// No description provided for @allowancePerDay.
  ///
  /// In vi, this message translates to:
  /// **'≈ {amount} mỗi ngày cho {days} ngày còn lại (gồm hôm nay)'**
  String allowancePerDay(String amount, String days);

  /// No description provided for @allowanceOver.
  ///
  /// In vi, this message translates to:
  /// **'Thiếu {amount} so với dự chi còn lại của tháng — nên hạn chế chi thêm.'**
  String allowanceOver(String amount);

  /// No description provided for @compareTitle.
  ///
  /// In vi, this message translates to:
  /// **'So sánh các tuần / tháng'**
  String get compareTitle;

  /// No description provided for @compareColumnTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thu – chi từng kỳ'**
  String get compareColumnTitle;

  /// No description provided for @compareLineTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi theo nhóm từng kỳ'**
  String get compareLineTitle;

  /// No description provided for @compareAvgPerDay.
  ///
  /// In vi, this message translates to:
  /// **'TB {amount}/ngày'**
  String compareAvgPerDay(String amount);

  /// No description provided for @compareSoFar.
  ///
  /// In vi, this message translates to:
  /// **'đến nay'**
  String get compareSoFar;

  /// No description provided for @compareNote.
  ///
  /// In vi, this message translates to:
  /// **'Kỳ hiện tại chỉ tính đến hôm nay, kỳ bị khoảng chọn cắt ngang chỉ tính phần trong khoảng; so % theo chi trung bình mỗi ngày nên so được kỳ chưa hết với kỳ đã trọn.'**
  String get compareNote;

  /// No description provided for @compareNWeeks.
  ///
  /// In vi, this message translates to:
  /// **'{n} tuần'**
  String compareNWeeks(String n);

  /// No description provided for @compareNMonths.
  ///
  /// In vi, this message translates to:
  /// **'{n} tháng'**
  String compareNMonths(String n);

  /// No description provided for @comparePartial.
  ///
  /// In vi, this message translates to:
  /// **'một phần'**
  String get comparePartial;

  /// No description provided for @compareRangeLimitedWeeks.
  ///
  /// In vi, this message translates to:
  /// **'Tối đa {n} tuần — đã dời ngày bắt đầu.'**
  String compareRangeLimitedWeeks(String n);

  /// No description provided for @compareRangeLimitedMonths.
  ///
  /// In vi, this message translates to:
  /// **'Tối đa {n} tháng — đã dời ngày bắt đầu.'**
  String compareRangeLimitedMonths(String n);

  /// No description provided for @dayChartTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiêu các ngày'**
  String get dayChartTitle;

  /// No description provided for @dayChartFrom.
  ///
  /// In vi, this message translates to:
  /// **'Từ'**
  String get dayChartFrom;

  /// No description provided for @dayChartTo.
  ///
  /// In vi, this message translates to:
  /// **'Đến'**
  String get dayChartTo;

  /// No description provided for @dayChartThisMonth.
  ///
  /// In vi, this message translates to:
  /// **'Tháng này'**
  String get dayChartThisMonth;

  /// No description provided for @dayChartLastMonth.
  ///
  /// In vi, this message translates to:
  /// **'Tháng trước'**
  String get dayChartLastMonth;

  /// No description provided for @dayChartOther.
  ///
  /// In vi, this message translates to:
  /// **'Chi khác'**
  String get dayChartOther;

  /// No description provided for @dayChartAvgLine.
  ///
  /// In vi, this message translates to:
  /// **'Trung bình {amount}/ngày'**
  String dayChartAvgLine(String amount);

  /// No description provided for @dayChartSummary.
  ///
  /// In vi, this message translates to:
  /// **'Tổng {total} · {days} ngày · cao nhất {max} ({date})'**
  String dayChartSummary(String total, String days, String max, String date);

  /// No description provided for @dayChartRangeLimited.
  ///
  /// In vi, this message translates to:
  /// **'Tối đa {days} ngày — đã dời ngày bắt đầu.'**
  String dayChartRangeLimited(String days);

  /// No description provided for @dayChartNoData.
  ///
  /// In vi, this message translates to:
  /// **'Không có khoản chi nào trong khoảng này'**
  String get dayChartNoData;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
