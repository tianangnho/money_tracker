// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get commonSave => 'Lưu';

  @override
  String get commonCancel => 'Huỷ';

  @override
  String get commonDelete => 'Xoá';

  @override
  String get commonNote => 'Ghi chú';

  @override
  String get commonDateNotChosen => 'Chưa chọn';

  @override
  String get commonPreviousPeriod => 'Kỳ trước';

  @override
  String get commonNextPeriod => 'Kỳ sau';

  @override
  String get amountInputHintDefault => 'Gõ 30 = 30.000 ₫';

  @override
  String get amountSuffixThousand => 'nghìn ₫';

  @override
  String get periodDay => 'Ngày';

  @override
  String get periodWeek => 'Tuần';

  @override
  String get periodMonth => 'Tháng';

  @override
  String get periodQuarter => 'Quý';

  @override
  String get periodYear => 'Năm';

  @override
  String get txnTypeIncome => 'Thu';

  @override
  String get txnTypeExpense => 'Chi';

  @override
  String get txnTypeTransfer => 'Chuyển';

  @override
  String get txnTypeAdjust => 'Điều chỉnh';

  @override
  String get dateLabel => 'Ngày';

  @override
  String get walletLabel => 'Ví';

  @override
  String bulletLine(String text) {
    return '•  $text';
  }

  @override
  String get addTransactionTooltip => 'Thêm giao dịch';

  @override
  String get navOverview => 'Tổng quan';

  @override
  String get navTransactions => 'Giao dịch';

  @override
  String get navDebt => 'Nợ';

  @override
  String get navAssets => 'Tài sản';

  @override
  String get navPlan => 'Kế hoạch';

  @override
  String get navAnalysis => 'Phân tích';

  @override
  String get settingsTitle => 'Cài đặt';

  @override
  String get settingsWalletTitle => 'Ví';

  @override
  String get settingsWalletSubtitle =>
      'Tiền mặt, tài khoản, thẻ tín dụng, ví điện tử';

  @override
  String get settingsCategoryTitle => 'Danh mục thu chi';

  @override
  String get settingsFamilyPlanTitle => 'Nạp kế hoạch gia đình';

  @override
  String get settingsFamilyPlanSubtitle =>
      'Lương, thưởng, hóa đơn, học phí Hấu, ILA và 3 khoản nợ (theo idea2.md)';

  @override
  String get settingsHelpTitle => 'Tác giả và hướng dẫn sử dụng';

  @override
  String get settingsHelpSubtitle => 'Trợ giúp';

  @override
  String get settingsAboutTitle => 'Giới thiệu';

  @override
  String get settingsLanguageTitle => 'Ngôn ngữ';

  @override
  String get settingsLanguageVi => 'Tiếng Việt';

  @override
  String get settingsLanguageEn => 'English';

  @override
  String aboutAuthorLine(String author) {
    return 'Tác giả: $author';
  }

  @override
  String get aboutDataLocalOnly =>
      'Dữ liệu chỉ lưu trên máy này (SQLite), không gửi đi đâu.';

  @override
  String get familyPlanConfirmBody =>
      'Thêm vào app:\n• Lương 40 triệu/tháng, thưởng tháng 3 khoảng 80 triệu\n• Điện, nước, Internet, rác, ứng ông bà ngoại, bill ngân hàng (hằng tháng)\n• Học phí Hấu theo từng tháng, 8 kỳ ILA (mỗi 9 tháng)\n• Nợ ông bà nội 400 triệu, ông bà ngoại 130 triệu, ngân hàng 1,47 tỷ\n\nKhoản nào đã có cùng tên sẽ được bỏ qua. Tiếp tục?';

  @override
  String get familyPlanConfirmButton => 'Nạp';

  @override
  String get familyPlanNothingAdded => 'Đã có đủ, không thêm gì';

  @override
  String familyPlanAddedResult(String plans, String debts) {
    return 'Đã thêm $plans khoản kế hoạch và $debts khoản nợ';
  }

  @override
  String get categoryAddTooltip => 'Thêm danh mục';

  @override
  String get categoryTitle => 'Danh mục';

  @override
  String get categoryAddTitleExpense => 'Thêm danh mục chi';

  @override
  String get categoryAddTitleIncome => 'Thêm danh mục thu';

  @override
  String get categoryEditTitle => 'Sửa danh mục';

  @override
  String get fieldName => 'Tên';

  @override
  String get categoryInUse => 'Danh mục đang được dùng, không xoá được';

  @override
  String get helpTitle => 'Tác giả và hướng dẫn';

  @override
  String get helpGuideHeader => 'Hướng dẫn sử dụng';

  @override
  String get helpDataLocalOnly =>
      'Dữ liệu chỉ lưu trên máy này (SQLite), không gửi đi đâu. Gỡ app là mất dữ liệu.';

  @override
  String get txnFormTitleAdd => 'Thêm giao dịch';

  @override
  String get txnFormTitleEdit => 'Sửa giao dịch';

  @override
  String get txnDeleteConfirm => 'Xoá giao dịch này?';

  @override
  String get errChooseWallet => 'Chọn ví';

  @override
  String get errEnterActualBalance => 'Nhập số dư thực tế';

  @override
  String get errBalanceAlreadyMatches => 'Số dư đã khớp, không cần điều chỉnh';

  @override
  String get errEnterAmount => 'Nhập số tiền';

  @override
  String get errChooseDestWallet => 'Chọn ví nhận';

  @override
  String get errSameWallet => 'Ví chuyển và ví nhận phải khác nhau';

  @override
  String get errChooseCategory => 'Chọn danh mục';

  @override
  String get debtRoleFallback => 'Khoản nợ';

  @override
  String get debtRoleDisbursement => 'Giải ngân (tiền vay nhận về / cho mượn)';

  @override
  String get debtRoleMore => 'Vay thêm / cho mượn thêm';

  @override
  String get debtRoleRepay => 'Trả nợ / thu nợ';

  @override
  String txnForEvent(String ten) {
    return 'Cho sự kiện: $ten';
  }

  @override
  String get unlinkEventTooltip => 'Bỏ gắn sự kiện';

  @override
  String get walletToAdjust => 'Ví cần điều chỉnh';

  @override
  String balanceInAppLabel(String value) {
    return 'Số dư trong app: $value';
  }

  @override
  String debtBalanceValue(String amount) {
    return 'dư nợ $amount';
  }

  @override
  String get actualDebtLabel => 'Dư nợ thực tế';

  @override
  String get actualBalanceLabel => 'Số dư thực tế';

  @override
  String diffWillRecord(String amount) {
    return 'Chênh lệch sẽ ghi: $amount';
  }

  @override
  String get amountLabel => 'Số tiền';

  @override
  String get fromWallet => 'Từ ví';

  @override
  String get toWallet => 'Đến ví';

  @override
  String get quickAtm => 'Rút ATM';

  @override
  String get quickPayCard => 'Trả thẻ tín dụng';

  @override
  String get transferFee => 'Phí chuyển (nếu có)';

  @override
  String get incomeToWallet => 'Vào ví';

  @override
  String get expenseFromWallet => 'Chi từ ví';

  @override
  String get categoryLabel => 'Danh mục';

  @override
  String get outOfPlanTitle => 'Ngoài kế hoạch';

  @override
  String get outOfPlanSubtitle => 'Khoản phát sinh không dự tính trước';

  @override
  String walletDebtSuffix(String amount) {
    return 'nợ $amount';
  }

  @override
  String get txnScreenTitle => 'Giao dịch';

  @override
  String get filterAll => 'Tất cả';

  @override
  String get filterTransferAdjust => 'Chuyển / điều chỉnh';

  @override
  String get filterOutOfPlan => 'Ngoài kế hoạch';

  @override
  String get filterDebt => 'Vay / trả nợ';

  @override
  String get txnEmptyState => 'Chưa có giao dịch.\nBấm + để thêm.';

  @override
  String get txnTitleReceiveLoan => 'Nhận tiền vay';

  @override
  String get txnTitleLend => 'Cho mượn';

  @override
  String get txnTitleBorrowMore => 'Vay thêm';

  @override
  String get txnTitleLendMore => 'Cho mượn thêm';

  @override
  String get txnTitleCollectDebt => 'Thu nợ';

  @override
  String get txnTitleRepayDebt => 'Trả nợ';

  @override
  String get txnTitleAdjustBalance => 'Điều chỉnh số dư';

  @override
  String txnFeeSuffix(String amount) {
    return 'phí $amount';
  }

  @override
  String get txnOutOfPlanTag => 'ngoài kế hoạch';

  @override
  String get txnDoneTooltip => 'Đã hoàn tất';

  @override
  String get txnNotDoneTooltip => 'Chưa hoàn tất';

  @override
  String get planScreenTitle => 'Kế hoạch';

  @override
  String get planTabBudget => 'Dự chi';

  @override
  String get planTabExpected => 'Thu – chi dự kiến';

  @override
  String get planTabEvents => 'Sự kiện';

  @override
  String get colExpected => 'Dự kiến';

  @override
  String get colActual => 'Thực tế';

  @override
  String get rowRemaining => 'Còn lại';

  @override
  String dailyBudgetLeft(String amount) {
    return 'Mỗi ngày còn được chi ≈ $amount';
  }

  @override
  String overspent(String amount) {
    return 'Đã chi vượt dự kiến $amount';
  }

  @override
  String daysLeftInPeriod(String days, String amount) {
    return 'Còn $days ngày trong kỳ · còn được chi $amount';
  }

  @override
  String get byCategoryTitle => 'Chi theo danh mục';

  @override
  String get budgetEmptyState =>
      'Chưa có dự kiến chi.\nThêm ở tab \"Thu – chi dự kiến\" hoặc \"Sự kiện\".';

  @override
  String get categoryUncategorizedFee => 'Chưa phân loại / phí';

  @override
  String get addExpectedTooltip => 'Thêm khoản dự kiến';

  @override
  String get monthlyAverageTitle =>
      'Trung bình mỗi tháng (12 tháng tới, gồm sự kiện)';

  @override
  String monthlyAverageSubtitle(String income, String expense, String net) {
    return 'Thu $income\nChi $expense\nDư $net';
  }

  @override
  String get expectedIncomeTitle => 'Thu dự kiến (lương, thưởng, lì xì...)';

  @override
  String get expectedExpenseTitle => 'Chi dự kiến';

  @override
  String fromDate(String date) {
    return 'từ $date';
  }

  @override
  String toDate(String date) {
    return 'đến $date';
  }

  @override
  String get expectedIncomeExample =>
      'VD: Lương 15.000 nghìn hằng tháng ngày 5';

  @override
  String get expectedExpenseExample => 'VD: Ăn uống 100 nghìn hằng ngày';

  @override
  String get planFormTitleAdd => 'Thêm khoản dự kiến';

  @override
  String get planFormTitleEdit => 'Sửa khoản dự kiến';

  @override
  String get errEnterAmountAndCategory => 'Nhập số tiền và chọn danh mục';

  @override
  String get planDefaultName => 'Khoản dự kiến';

  @override
  String confirmDeletePlan(String name) {
    return 'Xoá khoản \"$name\"?';
  }

  @override
  String get nameOptionalHint => 'Tên (bỏ trống = tên danh mục)';

  @override
  String get nameExampleSalary => 'VD: Lương công ty, Thưởng cuối năm';

  @override
  String get amountPerOccurrence => 'Số tiền mỗi lần';

  @override
  String get walletToUse => 'Ví sử dụng';

  @override
  String get cycleLabel => 'Chu kỳ';

  @override
  String get startFromLabel => 'Bắt đầu từ (ngày xảy ra lần đầu)';

  @override
  String get endOptionalLabel => 'Kết thúc (tuỳ chọn)';

  @override
  String get cycleDaily => 'Hằng ngày';

  @override
  String get cycleWeekly => 'Hằng tuần';

  @override
  String get cycleMonthly => 'Hằng tháng';

  @override
  String get cycleQuarterly => 'Hằng quý';

  @override
  String get cycleYearly => 'Hằng năm';

  @override
  String get cycleOnce => 'Một lần';

  @override
  String get debtScreenTitle => 'Nợ';

  @override
  String get debtTabOwe => 'Mình nợ';

  @override
  String get debtTabOwed => 'Nợ mình';

  @override
  String get addDebtTooltip => 'Thêm khoản nợ';

  @override
  String get debtEmptyOwe => 'Chưa có khoản vay nào.\nBấm + để thêm.';

  @override
  String get debtEmptyOwed => 'Chưa cho ai vay.\nBấm + để thêm.';

  @override
  String get debtTotalOwe => 'Tổng còn phải trả';

  @override
  String get debtTotalOwed => 'Tổng còn chờ thu';

  @override
  String get debtSettled => 'Đã tất toán';

  @override
  String get debtOverdue => 'Quá hạn';

  @override
  String debtPaidProgressOwe(String paid, String total) {
    return 'Đã trả $paid / $total';
  }

  @override
  String debtPaidProgressOwed(String paid, String total) {
    return 'Đã thu $paid / $total';
  }

  @override
  String get debtRemainingLabel => 'Còn';

  @override
  String debtDueDate(String date) {
    return 'Hạn $date';
  }

  @override
  String debtInterestRate(String rate) {
    return 'Lãi $rate%/năm';
  }

  @override
  String debtMinPayment(String amount) {
    return 'Trả $amount/tháng';
  }

  @override
  String get debtFormTitleAdd => 'Thêm khoản nợ';

  @override
  String get debtFormTitleEdit => 'Sửa khoản nợ';

  @override
  String get errEnterNameAndPrincipal => 'Nhập tên khoản nợ và số tiền gốc';

  @override
  String get debtTypeOwe => 'Mình đi vay';

  @override
  String get debtTypeOwed => 'Mình cho vay';

  @override
  String get debtNameLabel => 'Tên khoản';

  @override
  String get debtNameHintOwe => 'VD: Vay mua nhà';

  @override
  String get debtNameHintOwed => 'VD: Cho anh Nam mượn';

  @override
  String get debtPartnerOwe => 'Vay của ai / ngân hàng nào';

  @override
  String get debtPartnerOwed => 'Người mượn';

  @override
  String get principalAmount => 'Số tiền gốc';

  @override
  String get loanDate => 'Ngày vay';

  @override
  String get lendDate => 'Ngày cho vay';

  @override
  String get dueDateLabel => 'Hạn trả';

  @override
  String get interestRateLabel => 'Lãi suất (bỏ trống nếu không lãi)';

  @override
  String get perYearSuffix => '%/năm';

  @override
  String get minMonthlyPayment => 'Trả tối thiểu mỗi tháng (dùng cho dự báo)';

  @override
  String get loanAlreadyInWallet => 'Tiền vay đã vào ví';

  @override
  String get lendFromWallet => 'Tiền cho vay lấy từ ví';

  @override
  String get autoRecordTxnSubtitle => 'Tự ghi giao dịch để số dư ví đúng';

  @override
  String confirmDeleteDebt(String name, String count) {
    return 'Xoá khoản nợ \"$name\" và $count giao dịch liên quan?';
  }

  @override
  String get debtDetailRemainingOwe => 'Còn phải trả';

  @override
  String get debtDetailRemainingOwed => 'Còn chờ thu';

  @override
  String debtPrincipalPaidOwe(String principal, String paid) {
    return 'Gốc $principal · đã trả $paid';
  }

  @override
  String debtPrincipalPaidOwed(String principal, String paid) {
    return 'Gốc $principal · đã thu $paid';
  }

  @override
  String debtLenderLine(String name) {
    return 'Vay của: $name';
  }

  @override
  String debtBorrowerLine(String name) {
    return 'Người mượn: $name';
  }

  @override
  String debtDueLine(String date) {
    return 'Hạn trả: $date';
  }

  @override
  String debtInterestLine(String rate) {
    return 'Lãi suất: $rate%/năm';
  }

  @override
  String get recordRepay => 'Ghi trả nợ';

  @override
  String get recordCollect => 'Ghi thu nợ';

  @override
  String get historyTitle => 'Lịch sử';

  @override
  String get debtNoPaymentYet => 'Chưa có lần trả nào';

  @override
  String amountSuggestionRemaining(String amount) {
    return 'Còn nợ $amount';
  }

  @override
  String get principalLabel => 'Tiền gốc';

  @override
  String get interestLabelOptional => 'Tiền lãi (nếu có)';

  @override
  String get payFromWallet => 'Trả từ ví';

  @override
  String get receiveIntoWallet => 'Nhận vào ví';

  @override
  String interestNote(String name) {
    return 'Lãi $name';
  }

  @override
  String get assetScreenTitle => 'Tài sản tích lũy';

  @override
  String get addAssetTooltip => 'Thêm tài sản';

  @override
  String get assetEmptyState =>
      'Chưa có tài sản tích lũy.\nBấm + để thêm vàng, USD, đất đai hoặc chứng khoán.';

  @override
  String get assetTotalValueTitle => 'Tổng giá trị quy đổi';

  @override
  String get assetTotalValueSubtitle => 'Tính theo giá/tỷ giá bạn đã nhập';

  @override
  String get assetTypeGold => 'Vàng';

  @override
  String get assetTypeUsd => 'USD';

  @override
  String get assetTypeLand => 'Đất đai';

  @override
  String get assetTypeStock => 'Chứng khoán';

  @override
  String get assetTypeCash => 'Tiền mặt';

  @override
  String get cashAmountLabel => 'Số tiền';

  @override
  String get assetFormTitleAdd => 'Thêm tài sản';

  @override
  String get assetFormTitleEdit => 'Sửa tài sản';

  @override
  String get assetDeleteTooltip => 'Xóa tài sản';

  @override
  String confirmDeleteAsset(String name) {
    return 'Xóa tài sản \"$name\"?';
  }

  @override
  String get errAssetFields => 'Nhập tên, số lượng và giá mỗi đơn vị lớn hơn 0';

  @override
  String get assetTypeLabel => 'Loại tài sản';

  @override
  String get assetNameLabel => 'Tên tài sản';

  @override
  String get assetNameHint => 'VD: Vàng cưới, Đất ở quê';

  @override
  String get quantityLabel => 'Số lượng';

  @override
  String get unitLabel => 'Đơn vị';

  @override
  String get exchangeRateLabel => 'Tỷ giá (₫/USD)';

  @override
  String get pricePerUnitLabel => 'Giá mỗi đơn vị (₫)';

  @override
  String get convertedValueTitle => 'Giá trị quy đổi sang VND';

  @override
  String get goalSectionTitle => 'Mục tiêu';

  @override
  String get addGoalButton => 'Thêm mục tiêu';

  @override
  String get goalEmptyState =>
      'Thêm mục tiêu như trả nợ, định cư, mua nhà hoặc mua xe.';

  @override
  String get editGoalTooltip => 'Sửa mục tiêu';

  @override
  String get deleteGoalTooltip => 'Xóa mục tiêu';

  @override
  String confirmDeleteGoal(String name) {
    return 'Xóa mục tiêu \"$name\"?';
  }

  @override
  String get goalFormTitleAdd => 'Thêm mục tiêu';

  @override
  String get goalFormTitleEdit => 'Sửa mục tiêu';

  @override
  String get errEnterGoalName => 'Nhập tên mục tiêu';

  @override
  String get chooseImageButton => 'Chọn hình';

  @override
  String get goalNameLabel => 'Tên mục tiêu';

  @override
  String get goalNameHint => 'VD: Trả nợ, định cư, mua nhà, mua xe';

  @override
  String get walletScreenTitle => 'Ví';

  @override
  String get addWalletTooltip => 'Thêm ví';

  @override
  String get walletArchivedSuffix => ' (đã lưu trữ)';

  @override
  String get errEnterWalletName => 'Nhập tên ví';

  @override
  String get walletHasTxnCannotDelete =>
      'Ví đã có giao dịch, không xoá được. Hãy bật \"Lưu trữ\" để ẩn ví.';

  @override
  String confirmDeleteWallet(String name) {
    return 'Xoá ví \"$name\"?';
  }

  @override
  String dayOrdinal(String n) {
    return 'Ngày $n';
  }

  @override
  String get walletFormTitleAdd => 'Thêm ví';

  @override
  String get walletFormTitleEdit => 'Sửa ví';

  @override
  String get walletTypeLabel => 'Loại';

  @override
  String get walletNameLabel => 'Tên ví';

  @override
  String get walletNameHintCard => 'VD: Thẻ VCB';

  @override
  String get walletNameHintAccount => 'VD: Tài khoản lương';

  @override
  String get currentDebtLabel => 'Dư nợ hiện tại (lúc bắt đầu dùng app)';

  @override
  String get currentBalanceLabel => 'Số dư hiện tại (lúc bắt đầu dùng app)';

  @override
  String get creditLimitLabel => 'Hạn mức thẻ';

  @override
  String get statementDateLabel => 'Ngày sao kê';

  @override
  String get paymentDueDateLabel => 'Hạn thanh toán';

  @override
  String get cardInterestRateLabel => 'Lãi suất thẻ';

  @override
  String get archiveTitle => 'Lưu trữ (ẩn ví)';

  @override
  String get archiveSubtitle => 'Ví không dùng nữa; lịch sử vẫn giữ';

  @override
  String get walletEditTooltip => 'Sửa ví';

  @override
  String get cardDebtLabel => 'Dư nợ thẻ';

  @override
  String get balanceLabel => 'Số dư';

  @override
  String creditLimitLine(String limit, String available) {
    return 'Hạn mức $limit · còn $available';
  }

  @override
  String statementDay(String day) {
    return 'Sao kê ngày $day';
  }

  @override
  String paymentDueDay(String day) {
    return 'hạn thanh toán ngày $day';
  }

  @override
  String interestPerYear(String rate) {
    return 'lãi $rate%/năm';
  }

  @override
  String get payCardButton => 'Trả thẻ';

  @override
  String get transferMoneyButton => 'Chuyển tiền';

  @override
  String get adjustBalanceButton => 'Điều chỉnh số dư';

  @override
  String get walletHistoryEmpty => 'Chưa có giao dịch';

  @override
  String get overviewTitle => 'Tổng quan';

  @override
  String get incomeExpenseChartTitle => 'Thu và chi';

  @override
  String get totalExpenseLabel => 'Tổng chi';

  @override
  String get otherCategory => 'Khác';

  @override
  String get transferFeeCategory => 'Phí chuyển tiền';

  @override
  String vsPreviousPeriod(String arrow, String percent) {
    return '$arrow $percent so kỳ trước';
  }

  @override
  String get upcoming30DaysTitle => 'Sắp tới (30 ngày)';

  @override
  String eventsApprox(String amount) {
    return 'Sự kiện ≈ $amount';
  }

  @override
  String dueRepayment(String name) {
    return 'Hạn trả: $name';
  }

  @override
  String get overdueTag => ' — QUÁ HẠN';

  @override
  String cardPaymentDue(String wallet) {
    return 'Hạn thanh toán thẻ $wallet';
  }

  @override
  String occurrenceIndex(String n) {
    return ' — lần $n';
  }

  @override
  String get chartNoIncomeExpense => 'Chưa có thu chi trong kỳ này';

  @override
  String get chartNoExpense => 'Chưa có khoản chi nào';

  @override
  String get chartNotEnoughData => 'Chưa đủ dữ liệu để vẽ';

  @override
  String get analysisScreenTitle => 'Phân tích';

  @override
  String get analysisTabUnplanned => 'Ngoài dự tính';

  @override
  String get analysisTabDebtScenario => 'Trả nợ & kịch bản';

  @override
  String get strategyInterestFirst => 'Lãi cao trước';

  @override
  String get strategySmallDebtFirst => 'Nợ nhỏ trước';

  @override
  String todayDateHeader(String date, String lunar) {
    return 'Hôm nay $date — $lunar';
  }

  @override
  String get addEventTooltip => 'Thêm sự kiện';

  @override
  String get addSampleTetButton => 'Thêm lễ Tết mẫu';

  @override
  String get sampleTetAlreadyAdded => 'Đã có đủ lễ Tết mẫu';

  @override
  String sampleTetAdded(String n) {
    return 'Đã thêm $n sự kiện mẫu';
  }

  @override
  String get pastUnrecordedTitle => 'Đã qua, chưa ghi chi';

  @override
  String get eventEmptyState => 'Chưa có sự kiện.\nThêm sinh nhật, ngày giỗ...';

  @override
  String monthHeader(String month, String year) {
    return 'Tháng $month/$year';
  }

  @override
  String expectedAmount(String amount) {
    return 'Dự kiến $amount';
  }

  @override
  String get disabledEventsTitle => 'Đang tắt';

  @override
  String get todayTag => 'HÔM NAY';

  @override
  String daysLeft(String n) {
    return 'còn $n ngày';
  }

  @override
  String get recordIncomeButton => 'Ghi thu';

  @override
  String get recordExpenseButton => 'Ghi chi';

  @override
  String get eventFormTitleAdd => 'Thêm sự kiện';

  @override
  String get eventFormTitleEdit => 'Sửa sự kiện';

  @override
  String get errEnterEventName => 'Nhập tên sự kiện';

  @override
  String confirmDeleteEvent(String name) {
    return 'Xoá sự kiện \"$name\"?';
  }

  @override
  String get eventTypeLabel => 'Loại';

  @override
  String get eventNameHint => 'VD: Giỗ ông nội, Sinh nhật mẹ';

  @override
  String get relatedPersonLabel => 'Người liên quan / quan hệ';

  @override
  String get lunarDecember => '12 (Chạp)';

  @override
  String get repeatYearlyTitle => 'Lặp lại hằng năm';

  @override
  String get birthYearOptional => 'Năm sinh (để tính tuổi, tuỳ chọn)';

  @override
  String get deathYearLunar => 'Năm mất (âm lịch, để tính giỗ lần thứ mấy)';

  @override
  String get startYearOptional => 'Năm bắt đầu (tuỳ chọn)';

  @override
  String get originYearOptional => 'Năm gốc (tuỳ chọn)';

  @override
  String get mustPayLabel => 'Phải chi';

  @override
  String get willReceiveLabel => 'Được nhận';

  @override
  String get expectedAmountLabel => 'Số tiền dự kiến';

  @override
  String get enabledTitle => 'Đang bật';

  @override
  String get enabledSubtitle => 'Tắt thì không tính vào dự chi';

  @override
  String lastYearSpent(String year, String amount) {
    return 'Năm $year đã chi $amount';
  }

  @override
  String lastYearReceived(String year, String amount) {
    return 'Năm $year đã nhận $amount';
  }

  @override
  String lunarFallsOn(String year, String weekday, String date) {
    return 'Năm âm $year rơi vào $weekday, $date dương lịch';
  }

  @override
  String get eventTypeBirthday => 'Sinh nhật';

  @override
  String get eventTypeMemorial => 'Đám giỗ';

  @override
  String get eventTypeWedding => 'Cưới / hiếu / hỉ';

  @override
  String get eventTypeHoliday => 'Lễ, Tết';

  @override
  String get eventTypeAnniversary => 'Kỷ niệm';

  @override
  String get calendarSolar => 'Dương lịch';

  @override
  String get calendarLunar => 'Âm lịch';

  @override
  String get walletTypeCash => 'Tiền mặt';

  @override
  String get walletTypeAccount => 'Tài khoản ngân hàng';

  @override
  String get walletTypeCard => 'Thẻ tín dụng';

  @override
  String get walletTypeEwallet => 'Ví điện tử';

  @override
  String get debtTypeOweFull => 'Mình nợ (đi vay)';

  @override
  String get debtTypeOwedFull => 'Nợ mình (cho vay)';

  @override
  String get previousImageTooltip => 'Hình trước';

  @override
  String get nextImageTooltip => 'Hình sau';

  @override
  String get viewAllButton => 'Xem tất cả';

  @override
  String get settingsDataHeader => 'Dữ liệu';

  @override
  String get settingsDataFolderTitle => 'Thư mục dữ liệu';

  @override
  String get settingsDeleteBackupsTitle => 'Xoá các bản sao lưu cũ';

  @override
  String settingsBackupCount(String count) {
    return '$count bản sao lưu (.bak)';
  }

  @override
  String get settingsResetTitle => 'Đặt lại dữ liệu hiện tại';

  @override
  String get settingsResetSubtitle =>
      'Xoá hết, quay về như mới cài (tự sao lưu trước)';

  @override
  String get deleteBackupsConfirmTitle => 'XOÁ bản sao lưu cũ?';

  @override
  String deleteBackupsConfirmBody(String count) {
    return 'Bạn đang XOÁ $count bản sao lưu cũ (.bak). Dữ liệu đang dùng không bị ảnh hưởng, nhưng sau đó không khôi phục được từ các bản này nữa.\n\nBạn có chắc chắn không?';
  }

  @override
  String get deleteBackupsConfirmButton => 'Xoá bản sao lưu';

  @override
  String deleteBackupsDone(String count) {
    return 'Đã xoá $count bản sao lưu';
  }

  @override
  String get noBackups => 'Không có bản sao lưu nào';

  @override
  String get resetConfirmTitle => 'ĐẶT LẠI dữ liệu hiện tại?';

  @override
  String get resetConfirmBody =>
      'Bạn đang ĐẶT LẠI dữ liệu: toàn bộ ví, giao dịch, nợ, kế hoạch, sự kiện, mục tiêu và tài sản sẽ bị xoá, app quay về như mới cài. Trước đó app tự sao lưu ra một file .bak.\n\nBạn có chắc chắn không?';

  @override
  String get resetConfirmButton => 'Đặt lại';

  @override
  String resetDone(String file) {
    return 'Đã đặt lại dữ liệu. Bản sao lưu: $file';
  }

  @override
  String get resetDoneNoBackup => 'Đã đặt lại dữ liệu';

  @override
  String get dailySpendingTitle => 'Chi tiêu mỗi ngày';

  @override
  String get dailyColToday => 'Hôm nay';

  @override
  String get dailyColWeekAvg => 'TB/ngày tuần';

  @override
  String get dailyColMonthAvg => 'TB/ngày tháng';

  @override
  String get dailyRowTotal => 'Tổng chi';

  @override
  String get dailyRowFood => 'Ăn uống';

  @override
  String get dailyRowShopping => 'Mua sắm';

  @override
  String get dailyRowUnplanned => 'Ngoại lệ';

  @override
  String get dailyRecentDays => '7 ngày gần đây';

  @override
  String dailyDayDetail(String food, String shopping, String unplanned) {
    return 'Ăn uống $food · Mua sắm $shopping · Ngoại lệ $unplanned';
  }

  @override
  String dailyAboveAvg(String period, String amount) {
    return 'Cao hơn trung bình $period ($amount/ngày)';
  }

  @override
  String dailyBelowAvg(String period, String amount) {
    return 'Thấp hơn trung bình $period ($amount/ngày)';
  }

  @override
  String dailyEqualAvg(String period, String amount) {
    return 'Bằng trung bình $period ($amount/ngày)';
  }

  @override
  String get dailyPeriodWeek => 'tuần';

  @override
  String get dailyPeriodMonth => 'tháng';

  @override
  String get dailyWeekShort => 'Tuần';

  @override
  String get dailyMonthShort => 'Tháng';

  @override
  String get dailyNote =>
      'Ngoại lệ: chi gắn cờ ngoài kế hoạch hoặc thuộc danh mục không có dự kiến trong tháng. Trung bình = tổng chi các ngày đã qua của tuần/tháng (gồm hôm nay) ÷ số ngày đó.';

  @override
  String get allowanceTitle => 'Mức nên tiêu mỗi ngày';

  @override
  String get allowanceLeftThisMonth => 'Còn lại tháng này (thu − chi)';

  @override
  String get allowancePlannedUnspent => 'Dự chi tháng này chưa chi';

  @override
  String get allowanceFreeToSpend => 'Còn được tiêu';

  @override
  String allowancePerDay(String amount, String days) {
    return '≈ $amount mỗi ngày cho $days ngày còn lại (gồm hôm nay)';
  }

  @override
  String allowanceOver(String amount) {
    return 'Thiếu $amount so với dự chi còn lại của tháng — nên hạn chế chi thêm.';
  }

  @override
  String get compareTitle => 'So sánh các tuần / tháng';

  @override
  String get compareColumnTitle => 'Thu – chi từng kỳ';

  @override
  String get compareLineTitle => 'Chi theo nhóm từng kỳ';

  @override
  String compareAvgPerDay(String amount) {
    return 'TB $amount/ngày';
  }

  @override
  String get compareSoFar => 'đến nay';

  @override
  String get compareNote =>
      'Kỳ hiện tại chỉ tính đến hôm nay, kỳ bị khoảng chọn cắt ngang chỉ tính phần trong khoảng; so % theo chi trung bình mỗi ngày nên so được kỳ chưa hết với kỳ đã trọn.';

  @override
  String compareNWeeks(String n) {
    return '$n tuần';
  }

  @override
  String compareNMonths(String n) {
    return '$n tháng';
  }

  @override
  String get comparePartial => 'một phần';

  @override
  String compareRangeLimitedWeeks(String n) {
    return 'Tối đa $n tuần — đã dời ngày bắt đầu.';
  }

  @override
  String compareRangeLimitedMonths(String n) {
    return 'Tối đa $n tháng — đã dời ngày bắt đầu.';
  }

  @override
  String get dayChartTitle => 'Chi tiêu các ngày';

  @override
  String get dayChartFrom => 'Từ';

  @override
  String get dayChartTo => 'Đến';

  @override
  String get dayChartThisMonth => 'Tháng này';

  @override
  String get dayChartLastMonth => 'Tháng trước';

  @override
  String get dayChartOther => 'Chi khác';

  @override
  String dayChartAvgLine(String amount) {
    return 'Trung bình $amount/ngày';
  }

  @override
  String dayChartSummary(String total, String days, String max, String date) {
    return 'Tổng $total · $days ngày · cao nhất $max ($date)';
  }

  @override
  String dayChartRangeLimited(String days) {
    return 'Tối đa $days ngày — đã dời ngày bắt đầu.';
  }

  @override
  String get dayChartNoData => 'Không có khoản chi nào trong khoảng này';
}
