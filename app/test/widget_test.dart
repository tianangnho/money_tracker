// Test giao diện: chạy cả app với kho trong bộ nhớ (không cần điện thoại, không cần SQLite).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_tracker/app.dart';
import 'package:money_tracker/data/kho.dart';
import 'package:money_tracker/data/models.dart';
import 'package:money_tracker/thong_tin_app.dart';

Future<KhoBoNho> _khoMau({bool coNo = false}) async {
  final kho = KhoBoNho();
  await gieoMacDinh(kho);
  if (coNo) {
    await kho.them(
      bangNo,
      No(
        ten: 'Vay mua nhà',
        loai: LoaiNo.diVay,
        soTienGoc: 600000000,
        ngayVay: DateTime(2026, 1, 1),
        laiSuatNam: 0.10,
      ).toMap(),
    );
  }
  return kho;
}

/// Danh sách cuộn dọc đang hiện (bỏ qua ô chữ, thanh cuộn ngang).
Finder _danhSachDoc() => find
    .byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
    )
    .last;

void main() {
  testWidgets('mở app, đi qua 5 tab không lỗi', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MoneyTrackerApp(kho: await _khoMau()));
    await tester.pumpAndSettle();
    expect(find.text('Mục tiêu'), findsOneWidget);
    expect(find.text('Tài sản ròng'), findsNothing);

    final tabs = <(IconData, String)>[
      (Icons.receipt_long_outlined, 'Giao dịch'),
      (Icons.handshake_outlined, 'Nợ'),
      (Icons.account_balance_outlined, 'Tài sản'),
      (Icons.event_note_outlined, 'Kế hoạch'),
      (Icons.insights_outlined, 'Phân tích'),
      (Icons.dashboard_outlined, 'Tổng quan'),
    ];
    for (final (icon, label) in tabs) {
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.byIcon(icon),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: label);
    }
  });

  testWidgets('nhập 30 nghìn tiền ăn bằng cách gõ "30"', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MoneyTrackerApp(kho: await _khoMau()));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Thêm giao dịch'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Số tiền'), '30');
    await tester.pump();
    expect(find.text('= 30.000 ₫'), findsOneWidget);

    await tester.tap(find.text('Ăn uống'));
    await tester.pump();
    await tester.scrollUntilVisible(
      find.text('Lưu'),
      300,
      scrollable: _danhSachDoc(),
    );
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();

    // Giao dịch thủ công được ghi hoàn tất; xem số tiền trong danh sách giao dịch.
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.byIcon(Icons.receipt_long_outlined),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('-30.000 ₫'), findsWidgets);
    expect(find.byType(Checkbox), findsOneWidget);
  });

  testWidgets('trang trợ giúp hiện tác giả và mở được các mục hướng dẫn', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MoneyTrackerApp(kho: await _khoMau()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Cài đặt'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tác giả và hướng dẫn sử dụng'));
    await tester.pumpAndSettle();

    expect(find.textContaining(tacGia), findsOneWidget);
    expect(find.text(emailTacGia), findsOneWidget);
    await tester.tap(find.text('Nhập số tiền (theo nghìn đồng)'));
    await tester.pumpAndSettle();
    expect(find.textContaining('gõ 30 = 30.000 ₫'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('nút "Nạp kế hoạch gia đình" thêm 3 khoản nợ', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MoneyTrackerApp(kho: await _khoMau()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Cài đặt'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nạp kế hoạch gia đình'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nạp'));
    await tester.pumpAndSettle();
    expect(
      find.text('Đã thêm 25 khoản kế hoạch và 3 khoản nợ'),
      findsOneWidget,
    );

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Nợ'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Nợ ngân hàng'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('kịch bản trả nợ hiện ngày hết nợ và số tiền cần cho 5 năm', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MoneyTrackerApp(kho: await _khoMau(coNo: true)));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Phân tích'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Trả nợ & kịch bản'));
    await tester.pumpAndSettle();

    // Chưa có kế hoạch thu chi -> ngân sách 0 -> không hết nợ được.
    expect(find.textContaining('Không hết nợ được'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextField, 'Mỗi tháng dành để trả nợ'),
      '12.749',
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('sau 5 năm'), findsOneWidget);
    final canDanh = find.textContaining('Cần dành 12.749.000 ₫/tháng');
    await tester.scrollUntilVisible(canDanh, 300, scrollable: _danhSachDoc());
    expect(canDanh, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('thêm tài sản và xem giá trị quy đổi sang VND', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MoneyTrackerApp(kho: await _khoMau()));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.byIcon(Icons.account_balance_outlined),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Thêm tài sản'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Tên tài sản'),
      'Vàng nhẫn',
    );
    await tester.enterText(find.widgetWithText(TextField, 'Số lượng'), '2.5');
    await tester.enterText(find.widgetWithText(TextField, 'Đơn vị'), 'chỉ');
    await tester.enterText(
      find.widgetWithText(TextField, 'Giá mỗi đơn vị (₫)'),
      '8000',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();

    expect(find.text('Vàng nhẫn'), findsOneWidget);
    expect(find.text('20.000.000 ₫'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'thêm mục tiêu với hình con_be.gif mặc định, đổi hình bằng nút < >',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(MoneyTrackerApp(kho: await _khoMau()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Thêm mục tiêu'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Tên mục tiêu'),
        'Mua nhà',
      );
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Image &&
              w.image is AssetImage &&
              (w.image as AssetImage).assetName == 'assets/images/con_be.gif',
        ),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip('Hình sau'));
      await tester.pumpAndSettle();
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Image &&
              w.image is AssetImage &&
              (w.image as AssetImage).assetName == 'assets/images/con_be.gif',
        ),
        findsNothing,
      );
      await tester.tap(find.byTooltip('Hình trước'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Hình trước'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lưu'));
      await tester.pumpAndSettle();

      expect(find.text('Mua nhà'), findsOneWidget);
      expect(find.text('Thêm mục tiêu'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('tổng quan hiện các ví và mở được form thêm ví', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MoneyTrackerApp(kho: await _khoMau()));
    await tester.pumpAndSettle();

    expect(find.text('Ví'), findsWidgets);
    expect(find.text('Tiền mặt'), findsWidgets);
    expect(find.text('Xem tất cả'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Thêm ví'),
      200,
      scrollable: find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.right,
      ),
    );
    await tester.ensureVisible(find.text('Thêm ví'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Thêm ví'));
    await tester.pumpAndSettle();
    expect(find.text('Tên ví'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
