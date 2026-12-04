import 'package:flutter_test/flutter_test.dart';
import 'package:money_tracker/core/lich_am.dart';
import 'package:money_tracker/core/ngay.dart';

void main() {
  test('mùng 1 Tết Nguyên Đán các năm (đối chiếu lịch chính thức)', () {
    expect(amSangDuong(1, 1, 2023), DateTime(2023, 1, 22));
    expect(amSangDuong(1, 1, 2024), DateTime(2024, 2, 10));
    expect(amSangDuong(1, 1, 2025), DateTime(2025, 1, 29));
    expect(amSangDuong(1, 1, 2026), DateTime(2026, 2, 17));
  });

  test('dương -> âm', () {
    expect(duongSangAm(DateTime(2024, 2, 10)), const NgayAm(1, 1, 2024));
    // 9/2/2024 là 30 Tết năm Quý Mão (tháng Chạp 2023 âm).
    expect(duongSangAm(DateTime(2024, 2, 9)), const NgayAm(30, 12, 2023));
  });

  test('đổi đi rồi đổi về khớp mọi ngày 2020–2030', () {
    var d = DateTime(2020, 1, 1);
    final het = DateTime(2031, 1, 1);
    while (d.isBefore(het)) {
      final am = duongSangAm(d);
      expect(
        amSangDuong(am.ngay, am.thang, am.nam, nhuan: am.nhuan),
        d,
        reason: '$d -> $am',
      );
      d = congNgay(d, 1);
    }
  });

  test('năm nhuận âm lịch: 2023 nhuận tháng 2, 2025 nhuận tháng 6', () {
    expect(amSangDuong(1, 2, 2023, nhuan: true), isNotNull);
    expect(amSangDuong(1, 3, 2023, nhuan: true), isNull);
    expect(amSangDuong(1, 6, 2025, nhuan: true), isNotNull);
    expect(amSangDuong(1, 6, 2024, nhuan: true), isNull);
  });

  test('ngày 30 ở tháng thiếu lùi về ngày 29', () {
    for (var nam = 2020; nam <= 2030; nam++) {
      for (var thang = 1; thang <= 12; thang++) {
        final soNgay = soNgayThangAm(thang, nam);
        expect(soNgay == 29 || soNgay == 30, isTrue);
        final d = amSangDuongAnToan(30, thang, nam)!;
        expect(duongSangAm(d).ngay, soNgay, reason: '30/$thang/$nam');
      }
    }
  });
}
