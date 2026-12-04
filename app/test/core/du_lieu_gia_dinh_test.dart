// Kiểm tra dữ liệu gia đình nạp vào app khớp các số đã tính trong idea2.md.

import 'package:flutter_test/flutter_test.dart';
import 'package:money_tracker/core/thong_ke.dart';
import 'package:money_tracker/data/kho.dart';
import 'package:money_tracker/data/models.dart';
import 'package:money_tracker/state/app_state.dart';

Future<AppState> _napSan() async {
  final kho = KhoBoNho();
  await gieoMacDinh(kho);
  final s = AppState(kho);
  await s.tai();
  await s.napKeHoachGiaDinh();
  return s;
}

int _du(AppState s, DateTime tu, DateTime den, HuongTien h) =>
    tongDuKien(s.khoans, s.suKiens, tu, den, h);

void main() {
  test('nạp đủ khoản kế hoạch, 3 khoản nợ; bấm lần 2 không bị trùng', () async {
    final kho = KhoBoNho();
    await gieoMacDinh(kho);
    final s = AppState(kho);
    await s.tai();
    final (khoan, no) = await s.napKeHoachGiaDinh();
    // 2 thu + 6 hoá đơn + 9 học phí + 8 kỳ ILA
    expect(khoan, 25);
    expect(no, 3);
    expect(await s.napKeHoachGiaDinh(), (0, 0));
    expect(s.khoans.length, 25);
    expect(s.nos.fold<int>(0, (t, n) => t + n.soTienGoc), 2000000000);
    expect(s.danhMucTheoTen('Gia đình'), isNotNull);
    expect(s.danhMucTheoTen('Trả ngân hàng'), isNotNull);
    expect(
      s.khoans.every((k) => k.danhMucId != null),
      isTrue,
      reason: 'mọi khoản đều có danh mục',
    );
  });

  test(
    'năm 2027 khớp idea2.md: thu 560 triệu, chi đã biết 346.413.000',
    () async {
      final s = await _napSan();
      final tu = DateTime(2027, 1, 1), den = DateTime(2028, 1, 1);
      expect(_du(s, tu, den, HuongTien.thu), 560000000);
      expect(_du(s, tu, den, HuongTien.chi), 346413000);
    },
  );

  test('từng tháng 2027 khớp bảng trong idea2.md', () async {
    final s = await _napSan();
    int chi(int thang) => _du(
      s,
      DateTime(2027, thang, 1),
      DateTime(2027, thang + 1, 1),
      HuongTien.chi,
    );
    int thu(int thang) => _du(
      s,
      DateTime(2027, thang, 1),
      DateTime(2027, thang + 1, 1),
      HuongTien.thu,
    );
    expect(chi(1), 21812000);
    expect(chi(3), 62647000);
    expect(thu(3), 120000000);
    expect(chi(6), 19200000);
    expect(chi(9), 32647000);
    expect(chi(12), 62647000);
    expect(thu(12) - chi(12), -22647000);
  });

  test('ILA rơi đúng các tháng mỗi 9 tháng', () async {
    final s = await _napSan();
    final ila =
        s.khoans
            .where((k) => k.ten.startsWith('ILA'))
            .map((k) => k.ngayBatDau)
            .toList()
          ..sort();
    expect(ila.first, DateTime(2027, 3, 1));
    expect(ila[1], DateTime(2027, 12, 1));
    expect(ila[2], DateTime(2028, 9, 1));
    expect(ila.last, DateTime(2032, 6, 1));
  });
}
