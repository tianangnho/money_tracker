// Tiện ích ngày tháng. Mọi "ngày" trong app là DateTime lúc 00:00 giờ địa phương,
// lưu xuống CSDL dạng chuỗi 'yyyy-MM-dd'.

import 'dart:math' as math;

DateTime chiNgay(DateTime d) => DateTime(d.year, d.month, d.day);

DateTime homNay() => chiNgay(DateTime.now());

String _hai(int n) => n.toString().padLeft(2, '0');

/// 'yyyy-MM-dd' để lưu CSDL và so sánh.
String ngayKey(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${_hai(d.month)}-${_hai(d.day)}';

DateTime docNgay(String s) {
  final p = s.split('-');
  return DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
}

DateTime? docNgayNull(Object? s) => (s is String && s.isNotEmpty) ? docNgay(s) : null;

/// 'dd/MM/yyyy'
String hienNgay(DateTime d) => '${_hai(d.day)}/${_hai(d.month)}/${d.year}';

/// 'dd/MM'
String hienNgayNgan(DateTime d) => '${_hai(d.day)}/${_hai(d.month)}';

/// 'MM/yyyy'
String hienThang(DateTime d) => '${_hai(d.month)}/${d.year}';

const _tenThu = ['Thứ Hai', 'Thứ Ba', 'Thứ Tư', 'Thứ Năm', 'Thứ Sáu', 'Thứ Bảy', 'Chủ Nhật'];
const _tenThuNgan = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];

String tenThu(DateTime d) => _tenThu[d.weekday - 1];
String tenThuNgan(DateTime d) => _tenThuNgan[d.weekday - 1];

int soNgayTrongThang(int nam, int thang) => DateTime(nam, thang + 1, 0).day;

/// Cộng ngày an toàn (không bị lệch do giờ mùa hè).
DateTime congNgay(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

/// Cộng tháng; ngày vượt quá số ngày của tháng đích thì lùi về ngày cuối tháng.
/// [ngayGoc]: ngày mong muốn (vd 31) để tháng sau quay lại đúng ngày 31 nếu có.
DateTime congThang(DateTime d, int soThang, {int? ngayGoc}) {
  final tong = d.year * 12 + (d.month - 1) + soThang;
  final nam = tong ~/ 12;
  final thang = tong % 12 + 1;
  final ngay = math.min(ngayGoc ?? d.day, soNgayTrongThang(nam, thang));
  return DateTime(nam, thang, ngay);
}

/// Số ngày từ [a] đến [b] (b − a), tính theo lịch, không phụ thuộc giờ.
int soNgayGiua(DateTime a, DateTime b) =>
    DateTime.utc(b.year, b.month, b.day).difference(DateTime.utc(a.year, a.month, a.day)).inDays;

/// Số tháng lịch từ [a] đến [b] (chỉ xét năm/tháng).
int soThangGiua(DateTime a, DateTime b) => (b.year - a.year) * 12 + (b.month - a.month);

DateTime dauThang(DateTime d) => DateTime(d.year, d.month, 1);
