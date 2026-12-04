// Định dạng số tiền VND. Không phụ thuộc thư viện ngoài.

/// 1500000 -> '1.500.000'
String nhomSo(int n) {
  final am = n < 0;
  final s = n.abs().toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
    buf.write(s[i]);
  }
  return am ? '-$buf' : buf.toString();
}

/// 1500000 -> '1.500.000 ₫'
String tien(int n) => '${nhomSo(n)} ₫';

/// Có dấu: '+1.500.000 ₫' / '-1.500.000 ₫'
String tienCoDau(int n) => n > 0 ? '+${tien(n)}' : tien(n);

/// Số gọn cho trục biểu đồ: 250k, 1,5tr, 2,3 tỷ.
String tienGon(num n) {
  final am = n < 0;
  final a = n.abs();
  String s;
  if (a >= 1e9) {
    s = '${_motSoLe(a / 1e9)} tỷ';
  } else if (a >= 1e6) {
    s = '${_motSoLe(a / 1e6)}tr';
  } else if (a >= 1e3) {
    s = '${_motSoLe(a / 1e3)}k';
  } else {
    s = a.round().toString();
  }
  return am ? '-$s' : s;
}

String _motSoLe(num x) {
  final r = (x * 10).round() / 10;
  if (r == r.roundToDouble()) return r.round().toString();
  return r.toStringAsFixed(1).replaceAll('.', ',');
}

/// Đọc chuỗi người dùng nhập ('1.500.000', '1500000') thành số. Trả null nếu rỗng/sai.
int? docSoTien(String s) {
  final chiSo = s.replaceAll(RegExp(r'[^0-9]'), '');
  if (chiSo.isEmpty) return null;
  return int.tryParse(chiSo);
}

// ---------------------------------------------------------------- Nhập nhanh theo nghìn đồng
// Ô nhập tiền tính theo đơn vị NGHÌN đồng: gõ 30 -> 30.000 ₫, gõ 1,5 -> 1.500 ₫,
// gõ 12.748,227 -> 12.748.227 ₫. Phần sau dấu phẩy là phần lẻ dưới 1.000 đ (tối đa 3 chữ số).

/// Chuỗi người dùng gõ (đơn vị nghìn) -> số đồng. null nếu rỗng.
int? docNghin(String s) {
  final t = s.trim();
  if (t.isEmpty) return null;
  final phay = t.indexOf(',');
  final phanNguyen = (phay < 0 ? t : t.substring(0, phay)).replaceAll(RegExp(r'[^0-9]'), '');
  var phanLe = phay < 0 ? '' : t.substring(phay + 1).replaceAll(RegExp(r'[^0-9]'), '');
  if (phanNguyen.isEmpty && phanLe.isEmpty) return null;
  if (phanLe.length > 3) phanLe = phanLe.substring(0, 3);
  final nghin = phanNguyen.isEmpty ? 0 : int.parse(phanNguyen);
  final le = phanLe.isEmpty ? 0 : int.parse(phanLe.padRight(3, '0'));
  return nghin * 1000 + le;
}

/// Số đồng -> chuỗi hiển thị trong ô nhập (đơn vị nghìn): 30000 -> '30', 1500 -> '1,5',
/// 12748227 -> '12.748,227'.
String hienNghin(int dong) {
  final am = dong < 0;
  final a = dong.abs();
  final nghin = a ~/ 1000;
  final le = a % 1000;
  var s = nhomSo(nghin);
  if (le > 0) {
    s += ',${le.toString().padLeft(3, '0').replaceFirst(RegExp(r'0+$'), '')}';
  }
  return am ? '-$s' : s;
}

/// Định dạng lại chuỗi đang gõ: nhóm phần nguyên bằng dấu chấm, giữ một dấu phẩy và tối đa 3 số lẻ.
String chuanHoaNhapNghin(String s) {
  final phay = s.indexOf(',');
  var nguyen = (phay < 0 ? s : s.substring(0, phay)).replaceAll(RegExp(r'[^0-9]'), '');
  nguyen = nguyen.replaceFirst(RegExp(r'^0+(?=\d)'), '');
  final nhom = nguyen.isEmpty ? (phay < 0 ? '' : '0') : nhomSo(int.parse(nguyen));
  if (phay < 0) return nhom;
  var le = s.substring(phay + 1).replaceAll(RegExp(r'[^0-9]'), '');
  if (le.length > 3) le = le.substring(0, 3);
  return '$nhom,$le';
}

/// Phần trăm gọn: 0.256 -> '26%'
String phanTram(double x) => '${(x * 100).round()}%';
