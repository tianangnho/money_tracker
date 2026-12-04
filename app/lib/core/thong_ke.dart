// Thống kê thu/chi theo kỳ, theo danh mục, dự chi vs thực tế, khoản ngoài dự tính.
// Hàm thuần: nhận danh sách, trả kết quả — test được không cần giao diện.

import '../data/models.dart';
import 'lan_phat_sinh.dart';
import 'thoi_gian.dart';

class TongThuChi {
  final int thu;
  final int chi;
  const TongThuChi(this.thu, this.chi);
  int get conLai => thu - chi;
}

bool _trong(DateTime d, DateTime tu, DateTime den) => !d.isBefore(tu) && d.isBefore(den);

/// Tổng thu, chi trong [tu, den). Chuyển ví/điều chỉnh/vay-trả gốc không tính; phí chuyển tính là chi.
TongThuChi tongThuChi(List<GiaoDich> ds, DateTime tu, DateTime den) {
  var thu = 0, chi = 0;
  for (final g in ds) {
    if (!g.hoanTat || !_trong(g.ngay, tu, den)) continue;
    if (g.tinhThuChi) {
      if (g.loai == LoaiGiaoDich.thu) thu += g.soTien;
      if (g.loai == LoaiGiaoDich.chi) chi += g.soTien;
    }
    if (g.loai == LoaiGiaoDich.chuyen) chi += g.phi;
  }
  return TongThuChi(thu, chi);
}

/// Thu/chi của từng kỳ con (để vẽ cột).
List<TongThuChi> thuChiTheoKyCon(List<GiaoDich> ds, Ky ky) => [
  for (final k in ky.cacKyCon) tongThuChi(ds, k.dau, k.sau),
];

/// Tổng theo danh mục (null = phí chuyển tiền / chưa phân loại).
Map<int?, int> theoDanhMuc(List<GiaoDich> ds, DateTime tu, DateTime den, HuongTien huong) {
  final kq = <int?, int>{};
  for (final g in ds) {
    if (!g.hoanTat || !_trong(g.ngay, tu, den)) continue;
    if (huong == HuongTien.chi && g.loai == LoaiGiaoDich.chuyen && g.phi > 0) {
      kq[null] = (kq[null] ?? 0) + g.phi;
      continue;
    }
    if (!g.tinhThuChi) continue;
    final dung = huong == HuongTien.thu ? g.loai == LoaiGiaoDich.thu : g.loai == LoaiGiaoDich.chi;
    if (dung) kq[g.danhMucId] = (kq[g.danhMucId] ?? 0) + g.soTien;
  }
  return kq;
}

/// Gộp danh mục nhỏ thành "Khác" (key = -1) khi quá [toiDa] mục, tổng giữ nguyên.
List<MapEntry<int?, int>> gopKhac(Map<int?, int> m, {int toiDa = 6}) {
  final ds = m.entries.where((e) => e.value > 0).toList()..sort((a, b) => b.value.compareTo(a.value));
  if (ds.length <= toiDa) return ds;
  final dau = ds.take(toiDa - 1).toList();
  final khac = ds.skip(toiDa - 1).fold<int>(0, (s, e) => s + e.value);
  return [...dau, MapEntry(-1, khac)];
}

class DongDuChi {
  final int? danhMucId;
  final int duKien;
  final int thucTe;

  /// Thực tế không tính các giao dịch đã gắn cờ "ngoài kế hoạch".
  final int thucTeTrongKeHoach;
  const DongDuChi(this.danhMucId, this.duKien, this.thucTe, this.thucTeTrongKeHoach);

  double get tiLe => duKien <= 0 ? (thucTe > 0 ? 9.99 : 0) : thucTe / duKien;
  int get conDuoc => duKien - thucTe;
  int get vuot => thucTeTrongKeHoach > duKien && duKien > 0 ? thucTeTrongKeHoach - duKien : 0;
}

/// Dự kiến (kế hoạch + sự kiện) so với thực tế, theo danh mục, trong [tu, den).
List<DongDuChi> duChiTheoDanhMuc({
  required List<KhoanKeHoach> khoans,
  required List<SuKien> suKiens,
  required List<GiaoDich> ds,
  required DateTime tu,
  required DateTime den,
  HuongTien huong = HuongTien.chi,
}) {
  final duKien = <int?, int>{};
  for (final p in tatCaPhatSinh(khoans, suKiens, tu, den)) {
    if (p.huong != huong) continue;
    duKien[p.danhMucId] = (duKien[p.danhMucId] ?? 0) + p.soTien;
  }
  final thucTe = theoDanhMuc(ds, tu, den, huong);
  final trongKH = theoDanhMuc(ds.where((g) => !g.ngoaiKeHoach).toList(), tu, den, huong);
  final keys = {...duKien.keys, ...thucTe.keys};
  final kq = [for (final k in keys) DongDuChi(k, duKien[k] ?? 0, thucTe[k] ?? 0, trongKH[k] ?? 0)];
  kq.sort((a, b) => b.duKien.compareTo(a.duKien) != 0 ? b.duKien.compareTo(a.duKien) : b.thucTe.compareTo(a.thucTe));
  return kq;
}

/// Tổng dự kiến một hướng trong khoảng.
int tongDuKien(List<KhoanKeHoach> khoans, List<SuKien> suKiens, DateTime tu, DateTime den, HuongTien huong) {
  var t = 0;
  for (final p in tatCaPhatSinh(khoans, suKiens, tu, den)) {
    if (p.huong == huong) t += p.soTien;
  }
  return t;
}

class KetQuaNgoaiDuTinh {
  /// Giao dịch chi gắn cờ "ngoài kế hoạch".
  final List<GiaoDich> coCo;

  /// Giao dịch chi thuộc danh mục không có dự kiến nào trong kỳ.
  final List<GiaoDich> khongCoKeHoach;

  /// Danh mục có kế hoạch nhưng chi vượt dự kiến.
  final List<DongDuChi> vuot;

  /// Thu ngoài dự tính (thu ở danh mục không có kế hoạch, hoặc gắn cờ).
  final List<GiaoDich> thuNgoai;

  final int tongChi;

  const KetQuaNgoaiDuTinh(this.coCo, this.khongCoKeHoach, this.vuot, this.thuNgoai, this.tongChi);

  int get tongNgoai =>
      coCo.fold<int>(0, (s, g) => s + g.soTien) +
      khongCoKeHoach.fold<int>(0, (s, g) => s + g.soTien) +
      vuot.fold<int>(0, (s, d) => s + d.vuot);

  int get tongThuNgoai => thuNgoai.fold<int>(0, (s, g) => s + g.soTien);

  double get tiLe => tongChi == 0 ? 0 : tongNgoai / tongChi;

  /// Top khoản ngoài dự tính lớn nhất (giao dịch).
  List<GiaoDich> top([int n = 5]) {
    final ds = [...coCo, ...khongCoKeHoach]..sort((a, b) => b.soTien.compareTo(a.soTien));
    return ds.take(n).toList();
  }
}

/// Thống kê khoản ngoài dự tính trong [tu, den).
KetQuaNgoaiDuTinh ngoaiDuTinh({
  required List<KhoanKeHoach> khoans,
  required List<SuKien> suKiens,
  required List<GiaoDich> ds,
  required DateTime tu,
  required DateTime den,
}) {
  final phatSinh = tatCaPhatSinh(khoans, suKiens, tu, den);
  final dmChiCoKH = {
    for (final p in phatSinh)
      if (p.huong == HuongTien.chi) p.danhMucId,
  };
  final dmThuCoKH = {
    for (final p in phatSinh)
      if (p.huong == HuongTien.thu) p.danhMucId,
  };
  final coCo = <GiaoDich>[], khongKH = <GiaoDich>[], thuNgoai = <GiaoDich>[];
  for (final g in ds) {
    if (!g.hoanTat || !_trong(g.ngay, tu, den) || !g.tinhThuChi) continue;
    if (g.loai == LoaiGiaoDich.chi) {
      if (g.ngoaiKeHoach) {
        coCo.add(g);
      } else if (g.suKienId == null && !dmChiCoKH.contains(g.danhMucId)) {
        khongKH.add(g);
      }
    } else if (g.loai == LoaiGiaoDich.thu) {
      if (g.ngoaiKeHoach || (g.suKienId == null && !dmThuCoKH.contains(g.danhMucId))) thuNgoai.add(g);
    }
  }
  final vuot = duChiTheoDanhMuc(
    khoans: khoans,
    suKiens: suKiens,
    ds: ds,
    tu: tu,
    den: den,
  ).where((d) => d.vuot > 0).toList();
  coCo.sort((a, b) => b.ngay.compareTo(a.ngay));
  khongKH.sort((a, b) => b.ngay.compareTo(a.ngay));
  return KetQuaNgoaiDuTinh(coCo, khongKH, vuot, thuNgoai, tongThuChi(ds, tu, den).chi);
}

/// Trung bình ngoài dự tính mỗi tháng của [soThang] tháng trước tháng chứa [den].
int trungBinhNgoaiDuTinh({
  required List<KhoanKeHoach> khoans,
  required List<SuKien> suKiens,
  required List<GiaoDich> ds,
  required DateTime den,
  int soThang = 6,
}) {
  var tong = 0;
  var thang = Ky.chua(LoaiKy.thang, den).truoc;
  for (var i = 0; i < soThang; i++) {
    tong += ngoaiDuTinh(khoans: khoans, suKiens: suKiens, ds: ds, tu: thang.dau, den: thang.sau).tongNgoai;
    thang = thang.truoc;
  }
  return (tong / soThang).round();
}
