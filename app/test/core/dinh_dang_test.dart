import 'package:flutter_test/flutter_test.dart';
import 'package:money_tracker/core/dinh_dang.dart';

void main() {
  test('nhóm số và định dạng tiền', () {
    expect(nhomSo(0), '0');
    expect(nhomSo(999), '999');
    expect(nhomSo(1000), '1.000');
    expect(nhomSo(1500000), '1.500.000');
    expect(nhomSo(-42850000), '-42.850.000');
    expect(tien(12748227), '12.748.227 ₫');
    expect(tienCoDau(5000), '+5.000 ₫');
  });

  test('số gọn cho biểu đồ', () {
    expect(tienGon(250000), '250k');
    expect(tienGon(1500000), '1,5tr');
    expect(tienGon(15000000), '15tr');
    expect(tienGon(2300000000), '2,3 tỷ');
    expect(tienGon(-6000000), '-6tr');
  });

  test('nhập theo nghìn: 1, 2, 3 là 1.000, 2.000, 3.000 đồng', () {
    expect(docNghin('1'), 1000);
    expect(docNghin('2'), 2000);
    expect(docNghin('3'), 3000);
    expect(docNghin('30'), 30000);
    expect(docNghin('15.000'), 15000000);
    expect(docNghin('1,5'), 1500);
    expect(docNghin('12.748,227'), 12748227);
    expect(docNghin('0,5'), 500);
    expect(docNghin(''), isNull);
    expect(docNghin(','), isNull);
  });

  test('hiện số đồng trong ô nhập (đơn vị nghìn) và đọc lại đúng', () {
    expect(hienNghin(30000), '30');
    expect(hienNghin(1500), '1,5');
    expect(hienNghin(15000000), '15.000');
    expect(hienNghin(12748227), '12.748,227');
    for (final x in [0, 1, 999, 1000, 1500, 30000, 12748227, 600000000]) {
      expect(docNghin(hienNghin(x)), x, reason: 'x = $x');
    }
  });

  test('chuẩn hoá chuỗi đang gõ', () {
    expect(chuanHoaNhapNghin('15000'), '15.000');
    expect(chuanHoaNhapNghin('1,'), '1,');
    expect(chuanHoaNhapNghin('1,2345'), '1,234');
    expect(chuanHoaNhapNghin(',5'), '0,5');
    expect(chuanHoaNhapNghin('007'), '7');
    expect(chuanHoaNhapNghin(''), '');
  });
}
