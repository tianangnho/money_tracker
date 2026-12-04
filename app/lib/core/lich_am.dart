// Đổi âm lịch <-> dương lịch Việt Nam (múi giờ +7).
// Theo thuật toán công khai của Hồ Ngọc Đức ("Âm lịch Việt Nam", dựa trên
// "Astronomical Algorithms" của Jean Meeus). Hàm thuần, không phụ thuộc Flutter.

import 'dart:math' as math;

const double _muiGio = 7.0;

class NgayAm {
  final int ngay;
  final int thang;
  final int nam;
  final bool nhuan;

  const NgayAm(this.ngay, this.thang, this.nam, {this.nhuan = false});

  @override
  String toString() => '$ngay/$thang${nhuan ? ' (nhuận)' : ''}/$nam';

  /// '10/12' hoặc '10/2N' (tháng nhuận)
  String get ngan => '$ngay/$thang${nhuan ? 'N' : ''}';

  @override
  bool operator ==(Object other) =>
      other is NgayAm && other.ngay == ngay && other.thang == thang && other.nam == nam && other.nhuan == nhuan;

  @override
  int get hashCode => Object.hash(ngay, thang, nam, nhuan);
}

int _jdTuNgay(int dd, int mm, int yy) {
  final a = (14 - mm) ~/ 12;
  final y = yy + 4800 - a;
  final m = mm + 12 * a - 3;
  var jd = dd + (153 * m + 2) ~/ 5 + 365 * y + y ~/ 4 - y ~/ 100 + y ~/ 400 - 32045;
  if (jd < 2299161) {
    jd = dd + (153 * m + 2) ~/ 5 + 365 * y + y ~/ 4 - 32083;
  }
  return jd;
}

DateTime _ngayTuJd(int jd) {
  int b, c;
  if (jd > 2299160) {
    final a = jd + 32044;
    b = (4 * a + 3) ~/ 146097;
    c = a - (b * 146097) ~/ 4;
  } else {
    b = 0;
    c = jd + 32082;
  }
  final d = (4 * c + 3) ~/ 1461;
  final e = c - (1461 * d) ~/ 4;
  final m = (5 * e + 2) ~/ 153;
  final ngay = e - (153 * m + 2) ~/ 5 + 1;
  final thang = m + 3 - 12 * (m ~/ 10);
  final nam = b * 100 + d - 4800 + m ~/ 10;
  return DateTime(nam, thang, ngay);
}

/// Ngày Julius của điểm sóc (trăng mới) thứ k.
int _ngaySoc(int k) {
  final t = k / 1236.85;
  final t2 = t * t;
  final t3 = t2 * t;
  const dr = math.pi / 180;
  var jd1 = 2415020.75933 + 29.53058868 * k + 0.0001178 * t2 - 0.000000155 * t3;
  jd1 = jd1 + 0.00033 * math.sin((166.56 + 132.87 * t - 0.009173 * t2) * dr);
  final m = 359.2242 + 29.10535608 * k - 0.0000333 * t2 - 0.00000347 * t3;
  final mpr = 306.0253 + 385.81691806 * k + 0.0107306 * t2 + 0.00001236 * t3;
  final f = 21.2964 + 390.67050646 * k - 0.0016528 * t2 - 0.00000239 * t3;
  var c1 = (0.1734 - 0.000393 * t) * math.sin(m * dr) + 0.0021 * math.sin(2 * dr * m);
  c1 = c1 - 0.4068 * math.sin(mpr * dr) + 0.0161 * math.sin(dr * 2 * mpr);
  c1 = c1 - 0.0004 * math.sin(dr * 3 * mpr);
  c1 = c1 + 0.0104 * math.sin(dr * 2 * f) - 0.0051 * math.sin(dr * (m + mpr));
  c1 = c1 - 0.0074 * math.sin(dr * (m - mpr)) + 0.0004 * math.sin(dr * (2 * f + m));
  c1 = c1 - 0.0004 * math.sin(dr * (2 * f - m)) - 0.0006 * math.sin(dr * (2 * f + mpr));
  c1 = c1 + 0.0010 * math.sin(dr * (2 * f - mpr)) + 0.0005 * math.sin(dr * (2 * mpr + m));
  double deltat;
  if (t < -11) {
    deltat = 0.001 + 0.000839 * t + 0.0002261 * t2 - 0.00000845 * t3 - 0.000000081 * t * t3;
  } else {
    deltat = -0.000278 + 0.000265 * t + 0.000262 * t2;
  }
  final jdMoi = jd1 + c1 - deltat;
  return (jdMoi + 0.5 + _muiGio / 24).floor();
}

/// Kinh độ mặt trời tại ngày jdn, quy ra 0..11 (mỗi phần 30 độ).
int _kinhDoMatTroi(int jdn) {
  final t = (jdn - 2451545.5 - _muiGio / 24) / 36525;
  final t2 = t * t;
  const dr = math.pi / 180;
  final m = 357.52910 + 35999.05030 * t - 0.0001559 * t2 - 0.00000048 * t * t2;
  final l0 = 280.46645 + 36000.76983 * t + 0.0003032 * t2;
  var dl = (1.914600 - 0.004817 * t - 0.000014 * t2) * math.sin(dr * m);
  dl = dl + (0.019993 - 0.000101 * t) * math.sin(dr * 2 * m) + 0.000290 * math.sin(dr * 3 * m);
  var l = (l0 + dl) * dr;
  l = l - math.pi * 2 * (l / (math.pi * 2)).floor();
  return (l / math.pi * 6).floor();
}

/// Ngày bắt đầu tháng 11 âm lịch của năm dương [nam].
int _thang11(int nam) {
  final off = _jdTuNgay(31, 12, nam) - 2415021;
  final k = (off / 29.530588853).floor();
  var nm = _ngaySoc(k);
  if (_kinhDoMatTroi(nm) >= 9) nm = _ngaySoc(k - 1);
  return nm;
}

/// Vị trí tháng nhuận tính từ tháng 11 âm.
int _viTriThangNhuan(int a11) {
  final k = ((a11 - 2415021.076998695) / 29.530588853 + 0.5).floor();
  var i = 1;
  var cung = _kinhDoMatTroi(_ngaySoc(k + i));
  int truoc;
  do {
    truoc = cung;
    i++;
    cung = _kinhDoMatTroi(_ngaySoc(k + i));
  } while (cung != truoc && i < 14);
  return i - 1;
}

/// Dương lịch -> âm lịch.
NgayAm duongSangAm(DateTime d) {
  final soNgay = _jdTuNgay(d.day, d.month, d.year);
  final k = ((soNgay - 2415021.076998695) / 29.530588853).floor();
  var dauThang = _ngaySoc(k + 1);
  if (dauThang > soNgay) dauThang = _ngaySoc(k);
  var a11 = _thang11(d.year);
  var b11 = a11;
  int namAm;
  if (a11 >= dauThang) {
    namAm = d.year;
    a11 = _thang11(d.year - 1);
  } else {
    namAm = d.year + 1;
    b11 = _thang11(d.year + 1);
  }
  final ngayAm = soNgay - dauThang + 1;
  final diff = ((dauThang - a11) / 29).floor();
  var nhuan = false;
  var thangAm = diff + 11;
  if (b11 - a11 > 365) {
    final viTriNhuan = _viTriThangNhuan(a11);
    if (diff >= viTriNhuan) {
      thangAm = diff + 10;
      if (diff == viTriNhuan) nhuan = true;
    }
  }
  if (thangAm > 12) thangAm -= 12;
  if (thangAm >= 11 && diff < 4) namAm -= 1;
  return NgayAm(ngayAm, thangAm, namAm, nhuan: nhuan);
}

/// Âm lịch -> dương lịch. Trả null nếu tháng nhuận không tồn tại trong năm đó.
/// Lưu ý: ngày 30 ở tháng thiếu sẽ ra ngày mùng 1 tháng sau — dùng [amSangDuongAnToan].
DateTime? amSangDuong(int ngay, int thang, int nam, {bool nhuan = false}) {
  int a11, b11;
  if (thang < 11) {
    a11 = _thang11(nam - 1);
    b11 = _thang11(nam);
  } else {
    a11 = _thang11(nam);
    b11 = _thang11(nam + 1);
  }
  final k = (0.5 + (a11 - 2415021.076998695) / 29.530588853).floor();
  var off = thang - 11;
  if (off < 0) off += 12;
  if (b11 - a11 > 365) {
    final viTriNhuan = _viTriThangNhuan(a11);
    var thangNhuan = viTriNhuan - 2;
    if (thangNhuan < 0) thangNhuan += 12;
    if (nhuan && thang != thangNhuan) {
      return null;
    } else if (nhuan || off >= viTriNhuan) {
      off += 1;
    }
  } else if (nhuan) {
    return null;
  }
  final dauThang = _ngaySoc(k + off);
  return _ngayTuJd(dauThang + ngay - 1);
}

/// Như [amSangDuong] nhưng nếu tháng âm chỉ có 29 ngày mà hỏi ngày 30 thì lùi về ngày 29.
DateTime? amSangDuongAnToan(int ngay, int thang, int nam, {bool nhuan = false}) {
  final d = amSangDuong(ngay, thang, nam, nhuan: nhuan);
  if (d == null) return null;
  if (ngay == 30) {
    final nguoc = duongSangAm(d);
    if (nguoc.ngay != 30) return amSangDuong(29, thang, nam, nhuan: nhuan);
  }
  return d;
}

/// Số ngày của tháng âm (29 hoặc 30).
int soNgayThangAm(int thang, int nam, {bool nhuan = false}) {
  final d30 = amSangDuong(30, thang, nam, nhuan: nhuan);
  if (d30 == null) return 0;
  return duongSangAm(d30).ngay == 30 ? 30 : 29;
}
