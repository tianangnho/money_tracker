// Sinh các lần xảy ra của khoản kế hoạch và sự kiện trong một khoảng [tu, den).
// Mọi con số dự chi/dự thu theo ngày-tuần-tháng-năm, dự báo và nhắc nhở đều lấy từ đây.

import '../data/models.dart';
import 'lich_am.dart';
import 'ngay.dart';

class LanPhatSinh {
  final DateTime ngay;
  final String ten;
  final HuongTien huong;
  final int soTien;
  final int? danhMucId;
  final int? khoanId;
  final int? suKienId;

  /// Lần thứ N (sinh nhật lần 62, giỗ lần 5...) nếu biết năm gốc.
  final int? lanThu;

  /// Ngày âm tương ứng (chỉ với sự kiện âm lịch).
  final NgayAm? ngayAm;

  const LanPhatSinh({
    required this.ngay,
    required this.ten,
    required this.huong,
    required this.soTien,
    this.danhMucId,
    this.khoanId,
    this.suKienId,
    this.lanThu,
    this.ngayAm,
  });
}

bool _trong(DateTime d, DateTime tu, DateTime den) => !d.isBefore(tu) && d.isBefore(den);

/// Các ngày khoản kế hoạch [k] xảy ra trong [tu, den).
List<DateTime> cacNgayKeHoach(KhoanKeHoach k, DateTime tu, DateTime den) {
  final kq = <DateTime>[];
  final bd = chiNgay(k.ngayBatDau);
  final kt = k.ngayKetThuc;
  bool conHieuLuc(DateTime d) => kt == null || !d.isAfter(kt);

  switch (k.chuKy) {
    case ChuKy.motLan:
      if (_trong(bd, tu, den)) kq.add(bd);
      break;
    case ChuKy.ngay:
    case ChuKy.tuan:
      final buoc = k.chuKy == ChuKy.ngay ? 1 : 7;
      var i = 0;
      if (tu.isAfter(bd)) {
        i = (soNgayGiua(bd, tu) + buoc - 1) ~/ buoc;
      }
      while (true) {
        final d = congNgay(bd, i * buoc);
        if (!d.isBefore(den) || !conHieuLuc(d)) break;
        if (!d.isBefore(tu)) kq.add(d);
        i++;
      }
      break;
    case ChuKy.thang:
    case ChuKy.quy:
    case ChuKy.nam:
      final buoc = switch (k.chuKy) {
        ChuKy.thang => 1,
        ChuKy.quy => 3,
        _ => 12,
      };
      var i = 0;
      if (tu.isAfter(bd)) {
        i = soThangGiua(bd, tu) ~/ buoc - 1;
        if (i < 0) i = 0;
      }
      while (true) {
        final d = congThang(bd, i * buoc, ngayGoc: bd.day);
        if (!d.isBefore(den) || !conHieuLuc(d)) break;
        if (!d.isBefore(tu)) kq.add(d);
        i++;
      }
      break;
  }
  return kq;
}

/// Các ngày sự kiện [s] xảy ra trong [tu, den), kèm năm (dương hoặc âm) dùng để tính "lần thứ N".
List<({DateTime ngay, int nam, NgayAm? am})> cacNgaySuKien(SuKien s, DateTime tu, DateTime den) {
  final kq = <({DateTime ngay, int nam, NgayAm? am})>[];
  final cacNam = s.hangNam ? [for (var y = tu.year - 1; y <= den.year; y++) y] : [if (s.nam != null) s.nam!];
  for (final y in cacNam) {
    DateTime? d;
    NgayAm? am;
    if (s.kieuLich == KieuLich.duong) {
      // 29/2 ở năm không nhuận -> 28/2; ngày 31 ở tháng 30 ngày -> ngày cuối tháng.
      final ngay = s.ngay.clamp(1, soNgayTrongThang(y, s.thang));
      d = DateTime(y, s.thang, ngay);
    } else {
      d = amSangDuongAnToan(s.ngay, s.thang, y);
      if (d != null) am = duongSangAm(d);
    }
    if (d != null && _trong(d, tu, den)) kq.add((ngay: d, nam: y, am: am));
  }
  kq.sort((a, b) => a.ngay.compareTo(b.ngay));
  return kq;
}

List<LanPhatSinh> phatSinhKeHoach(List<KhoanKeHoach> ds, DateTime tu, DateTime den) {
  final kq = <LanPhatSinh>[];
  for (final k in ds) {
    for (final d in cacNgayKeHoach(k, tu, den)) {
      kq.add(LanPhatSinh(ngay: d, ten: k.ten, huong: k.huong, soTien: k.soTien, danhMucId: k.danhMucId, khoanId: k.id));
    }
  }
  kq.sort((a, b) => a.ngay.compareTo(b.ngay));
  return kq;
}

List<LanPhatSinh> phatSinhSuKien(List<SuKien> ds, DateTime tu, DateTime den, {bool chiBat = true}) {
  final kq = <LanPhatSinh>[];
  for (final s in ds) {
    if (chiBat && !s.bat) continue;
    for (final x in cacNgaySuKien(s, tu, den)) {
      kq.add(
        LanPhatSinh(
          ngay: x.ngay,
          ten: s.ten,
          huong: s.huong,
          soTien: s.soTienDuKien,
          danhMucId: s.danhMucId,
          suKienId: s.id,
          lanThu: s.namGoc == null ? null : x.nam - s.namGoc!,
          ngayAm: x.am,
        ),
      );
    }
  }
  kq.sort((a, b) => a.ngay.compareTo(b.ngay));
  return kq;
}

/// Tất cả khoản dự kiến (kế hoạch + sự kiện) trong khoảng.
List<LanPhatSinh> tatCaPhatSinh(List<KhoanKeHoach> khoans, List<SuKien> suKiens, DateTime tu, DateTime den) {
  final kq = [...phatSinhKeHoach(khoans, tu, den), ...phatSinhSuKien(suKiens, tu, den)];
  kq.sort((a, b) => a.ngay.compareTo(b.ngay));
  return kq;
}

/// Trung bình mỗi tháng của một hướng (thu/chi) trong 12 tháng kể từ [tuThang].
int trungBinhThang(List<KhoanKeHoach> khoans, List<SuKien> suKiens, HuongTien huong, DateTime tuThang) {
  final tu = dauThang(tuThang);
  final den = DateTime(tu.year + 1, tu.month, 1);
  var tong = 0;
  for (final p in tatCaPhatSinh(khoans, suKiens, tu, den)) {
    if (p.huong == huong) tong += p.soTien;
  }
  return (tong / 12).round();
}
