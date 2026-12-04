// Số dư từng ví, tiền khả dụng, dư nợ thẻ, tài sản ròng.
// Số dư luôn tính lại từ giao dịch (không lưu cứng) để sửa/xoá giao dịch cũ không làm lệch.

import '../data/models.dart';

/// Tác động của một giao dịch lên số dư các ví: viId -> số tiền cộng/trừ.
Map<int, int> tacDongLenVi(GiaoDich g) {
  switch (g.loai) {
    case LoaiGiaoDich.thu:
      return {g.viId: g.soTien};
    case LoaiGiaoDich.chi:
      return {g.viId: -g.soTien};
    case LoaiGiaoDich.chuyen:
      final kq = <int, int>{g.viId: -(g.soTien + g.phi)};
      if (g.viDichId != null) kq[g.viDichId!] = (kq[g.viDichId!] ?? 0) + g.soTien;
      return kq;
    case LoaiGiaoDich.dieuChinh:
      return {g.viId: g.soTien};
  }
}

/// Số dư mọi ví. [denNgay] (không gồm): chỉ tính giao dịch trước ngày này.
/// [boQuaId]: bỏ qua một giao dịch (dùng khi sửa giao dịch điều chỉnh).
Map<int, int> soDuCacVi(List<Vi> vis, List<GiaoDich> ds, {DateTime? denNgay, int? boQuaId}) {
  final kq = <int, int>{for (final v in vis) v.id!: v.soDuBanDau};
  for (final g in ds) {
    if (!g.hoanTat) continue;
    if (boQuaId != null && g.id == boQuaId) continue;
    if (denNgay != null && !g.ngay.isBefore(denNgay)) continue;
    tacDongLenVi(g).forEach((viId, tien) {
      kq[viId] = (kq[viId] ?? 0) + tien;
    });
  }
  return kq;
}

/// Số còn nợ của một khoản = gốc + vay thêm − đã trả (chưa tính lãi phát sinh).
int conNo(No no, List<GiaoDich> ds) {
  var con = no.soTienGoc;
  for (final g in ds) {
    if (!g.hoanTat || g.noId != no.id) continue;
    if (g.vaiTroNo == VaiTroNo.vayThem) con += g.soTien;
    if (g.vaiTroNo == VaiTroNo.traNo) con -= g.soTien;
  }
  return con;
}

/// Tổng đã trả của một khoản nợ.
int daTra(No no, List<GiaoDich> ds) {
  var t = 0;
  for (final g in ds) {
    if (g.hoanTat && g.noId == no.id && g.vaiTroNo == VaiTroNo.traNo) t += g.soTien;
  }
  return t;
}

class TongTaiSan {
  /// Tiền mặt + tài khoản + ví điện tử.
  final int tienKhaDung;

  /// Dư nợ các thẻ tín dụng (số dương = đang nợ).
  final int duNoThe;

  /// Hạn mức thẻ còn lại.
  final int hanMucConLai;

  /// Nợ vay còn phải trả.
  final int noVay;

  /// Tiền cho vay còn chờ thu về.
  final int choVay;

  const TongTaiSan({
    required this.tienKhaDung,
    required this.duNoThe,
    required this.hanMucConLai,
    required this.noVay,
    required this.choVay,
  });

  int get taiSanRong => tienKhaDung - duNoThe - noVay + choVay;
}

TongTaiSan tinhTongTaiSan(List<Vi> vis, List<No> nos, List<GiaoDich> ds) {
  final soDu = soDuCacVi(vis, ds);
  var khaDung = 0, duNoThe = 0, hanMucCon = 0;
  for (final v in vis) {
    final s = soDu[v.id] ?? 0;
    if (v.loai.laThe) {
      duNoThe += -s;
      if (v.hanMuc != null) hanMucCon += v.hanMuc! + s;
    } else {
      khaDung += s;
    }
  }
  var noVay = 0, choVay = 0;
  for (final n in nos) {
    final c = conNo(n, ds);
    if (c <= 0) continue;
    if (n.loai == LoaiNo.diVay) {
      noVay += c;
    } else {
      choVay += c;
    }
  }
  return TongTaiSan(tienKhaDung: khaDung, duNoThe: duNoThe, hanMucConLai: hanMucCon, noVay: noVay, choVay: choVay);
}
