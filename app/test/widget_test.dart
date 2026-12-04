// Test giao diện: chạy cả app với kho trong bộ nhớ (không cần điện thoại, không cần SQLite).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_tracker/app.dart';
import 'package:money_tracker/data/kho.dart';
import 'package:money_tracker/core/ngay.dart';
import 'package:money_tracker/core/thoi_gian.dart';
import 'package:money_tracker/data/models.dart';
import 'package:money_tracker/features/loi_csdl/man_hinh_loi_csdl.dart';
import 'package:money_tracker/thong_tin_app.dart';
import 'package:money_tracker/widgets/bieu_do.dart';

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
    await tester.ensureVisible(find.text('Tác giả và hướng dẫn sử dụng'));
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

  testWidgets('tổng quan hiện chi tiêu mỗi ngày và mức nên tiêu mỗi ngày', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);

    final kho = await _khoMau();
    final anUong = (await kho.docBang(bangDanhMuc)).firstWhere((d) => d['ten'] == 'Ăn uống')['id'] as int;
    await kho.them(
      bangGiaoDich,
      GiaoDich(loai: LoaiGiaoDich.chi, soTien: 45000, ngay: homNay(), viId: 1, danhMucId: anUong).toMap(),
    );
    await tester.pumpWidget(MoneyTrackerApp(kho: kho));
    await tester.pumpAndSettle();

    final tieuDe = find.text('Chi tiêu mỗi ngày');
    await tester.scrollUntilVisible(tieuDe, 200, scrollable: _danhSachDoc());
    expect(find.text('Hôm nay'), findsWidgets);
    expect(find.text('Mua sắm'), findsWidgets);
    expect(find.text('Ngoại lệ'), findsWidgets);
    expect(find.text('45k'), findsWidgets);
    // Biểu đồ chi tiêu các ngày (mặc định tháng này) + nút tháng trước.
    final cacNgay = find.text('Chi tiêu các ngày');
    await tester.scrollUntilVisible(cacNgay, 200, scrollable: _danhSachDoc());
    await tester.scrollUntilVisible(find.byType(BieuDoCotChong), 200, scrollable: _danhSachDoc());
    expect(find.byType(BieuDoCotChong), findsOneWidget);
    await tester.ensureVisible(find.text('Tháng trước'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tháng trước'));
    await tester.pumpAndSettle();
    expect(find.text('Không có khoản chi nào trong khoảng này'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Tháng này'), -200, scrollable: _danhSachDoc());
    await tester.ensureVisible(find.text('Chi tiêu các ngày'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tháng này'));
    await tester.pumpAndSettle();
    expect(find.text('Không có khoản chi nào trong khoảng này'), findsNothing);

    final mucNenTieu = find.text('Mức nên tiêu mỗi ngày');
    await tester.scrollUntilVisible(mucNenTieu, -200, scrollable: _danhSachDoc());
    expect(mucNenTieu, findsOneWidget);

    final bayNgay = find.text('7 ngày gần đây');
    await tester.scrollUntilVisible(bayNgay, 200, scrollable: _danhSachDoc());
    await tester.tap(bayNgay);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.sentiment_neutral), findsWidgets);

    // So sánh các tuần / tháng: có biểu đồ cột + đường, đổi qua 12 tháng không lỗi.
    final soSanh = find.text('So sánh các tuần / tháng');
    await tester.scrollUntilVisible(soSanh, 200, scrollable: _danhSachDoc());
    expect(find.text('Thu – chi từng kỳ'), findsOneWidget);
    expect(find.text('8 tuần'), findsOneWidget);
    final thangSeg = find.descendant(of: find.byType(SegmentedButton<LoaiKy>), matching: find.text('Tháng'));
    await tester.ensureVisible(thangSeg);
    await tester.pumpAndSettle();
    await tester.tap(thangSeg);
    await tester.pumpAndSettle();
    // Mặc định 12 tháng gần nhất: ô Từ là ngày đầu tháng của 11 tháng trước.
    expect(find.text('12 tháng'), findsOneWidget);
    expect(find.byType(Slider), findsNothing);
    final h = homNay();
    expect(find.text('Từ ${hienNgay(DateTime(h.year, h.month - 11, 1))}'), findsOneWidget);
    expect(find.text('Đến ${hienNgay(h)}'), findsWidgets);
    await tester.scrollUntilVisible(find.text('Chi theo nhóm từng kỳ'), 200, scrollable: _danhSachDoc());
    expect(find.textContaining('(đến nay)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('thêm tài sản tiền mặt chỉ cần nhập số tiền', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MoneyTrackerApp(kho: await _khoMau()));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.byIcon(Icons.account_balance_outlined)));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Thêm tài sản'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<LoaiTaiSan>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tiền mặt').last);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextField, 'Số lượng'), findsNothing);
    await tester.enterText(find.widgetWithText(TextField, 'Tên tài sản'), 'Tiền để két');
    await tester.enterText(find.widgetWithText(TextField, 'Số tiền'), '5.000');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();

    expect(find.text('Tiền để két'), findsOneWidget);
    expect(find.text('5.000.000 ₫'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('cài đặt: đặt lại dữ liệu hỏi chắc chắn rồi xoá dữ liệu', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);

    final kho = await _khoMau(coNo: true);
    await tester.pumpWidget(MoneyTrackerApp(kho: kho));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Cài đặt'));
    await tester.pumpAndSettle();
    expect(find.text('Không có bản sao lưu nào'), findsOneWidget);

    final datLai = find.text('Đặt lại dữ liệu hiện tại');
    await tester.ensureVisible(datLai);
    await tester.pumpAndSettle();
    await tester.tap(datLai);
    await tester.pumpAndSettle();
    expect(find.text('ĐẶT LẠI dữ liệu hiện tại?'), findsOneWidget);
    expect(find.textContaining('Bạn có chắc chắn không?'), findsOneWidget);

    // Huỷ thì không đổi gì.
    await tester.tap(find.text('Huỷ'));
    await tester.pumpAndSettle();
    expect((await kho.docBang(bangNo)).map((n) => n['ten']), contains('Vay mua nhà'));

    await tester.tap(datLai);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Đặt lại'));
    await tester.pumpAndSettle();
    expect(find.text('Đã đặt lại dữ liệu'), findsOneWidget);
    expect((await kho.docBang(bangNo)).map((n) => n['ten']), isNot(contains('Vay mua nhà')));
    expect(await kho.docBang(bangDanhMuc), isNotEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('màn hình lỗi khi CSDL mới hơn app', (tester) async {
    var thuLai = 0;
    await tester.pumpWidget(
      ManHinhLoiCsdl(loi: const CsdlMoiHonApp(9), thuMuc: null, thuLai: () => thuLai++),
    );
    await tester.pumpAndSettle();
    expect(find.text('Dữ liệu được tạo bởi bản app mới hơn, hãy cập nhật app.'), findsOneWidget);
    expect(find.textContaining('CSDL phiên bản 9'), findsWidgets);
    await tester.tap(find.text('Thử lại / Retry'));
    expect(thuLai, 1);
    expect(tester.takeException(), isNull);
  });
}
