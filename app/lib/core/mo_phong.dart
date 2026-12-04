// Mô phỏng trả nợ theo tháng và bài toán ngược
// ("muốn hết nợ sau N tháng thì mỗi tháng cần dành bao nhiêu / thu nhập phải tăng bao nhiêu").
// Hàm thuần, số tiền là int (đồng); lãi tính theo tháng = dư nợ × lãi năm / 12, làm tròn đến đồng.

import 'ngay.dart';

class KhoanNoMoPhong {
  final String ten;
  final int duNo;

  /// Lãi suất năm, dạng tỉ lệ (0.1 = 10%/năm).
  final double laiSuatNam;

  /// Số tiền trả tối thiểu mỗi tháng (0 = không bắt buộc).
  final int traToiThieu;

  const KhoanNoMoPhong({required this.ten, required this.duNo, this.laiSuatNam = 0, this.traToiThieu = 0});
}

enum ChienLuoc { laiCaoTruoc, noNhoTruoc }

extension ChienLuocTen on ChienLuoc {
  String get ten => this == ChienLuoc.laiCaoTruoc ? 'Lãi cao trước' : 'Nợ nhỏ trước';
}

/// Từ tháng thứ [tuThang] (0 = tháng đầu tiên) tiền dành trả nợ mỗi tháng tăng thêm [soTien].
class DieuChinhThu {
  final int tuThang;
  final int soTien;
  const DieuChinhThu(this.tuThang, this.soTien);
}

class ThangMoPhong {
  /// 1 = tháng đầu tiên.
  final int thu;
  final DateTime thang;
  final List<int> duNo;
  final int lai;
  final int daTra;
  const ThangMoPhong(this.thu, this.thang, this.duNo, this.lai, this.daTra);
  int get tongDuNo => duNo.fold<int>(0, (s, x) => s + x);
}

class KetQuaMoPhong {
  final List<ThangMoPhong> cacThang;

  /// Số tháng để hết nợ (0 = không có nợ); null = không hết nợ trong giới hạn.
  final int? soThangHetNo;

  /// Tháng hết nợ của từng khoản (theo thứ tự đầu vào); null = chưa hết.
  final List<int?> thangHetNoTungKhoan;
  final int tongLai;
  final DateTime batDau;

  const KetQuaMoPhong(this.cacThang, this.soThangHetNo, this.thangHetNoTungKhoan, this.tongLai, this.batDau);

  bool get hetNo => soThangHetNo != null;

  /// Tháng (dương lịch) trả khoản cuối cùng.
  DateTime? get thangHetNo => soThangHetNo == null ? null : congThang(batDau, soThangHetNo! - 1, ngayGoc: 1);
}

/// Mô phỏng trả nợ với [nganSachThang] mỗi tháng dành cho trả nợ (gồm cả tối thiểu).
/// Mỗi tháng: cộng lãi -> trả tối thiểu từng khoản -> phần dư trả thêm theo [chienLuoc].
KetQuaMoPhong moPhongTraNo({
  required List<KhoanNoMoPhong> cacNo,
  required int nganSachThang,
  DateTime? batDau,
  List<DieuChinhThu> dieuChinh = const [],
  ChienLuoc chienLuoc = ChienLuoc.laiCaoTruoc,
  int soThangToiDa = 600,
}) {
  final bd = dauThang(batDau ?? DateTime.now());
  final duNo = [for (final n in cacNo) n.duNo < 0 ? 0 : n.duNo];
  final hetTungKhoan = List<int?>.filled(cacNo.length, null);
  for (var i = 0; i < duNo.length; i++) {
    if (duNo[i] == 0) hetTungKhoan[i] = 0;
  }
  if (duNo.every((x) => x == 0)) return KetQuaMoPhong(const [], 0, hetTungKhoan, 0, bd);

  final cacThang = <ThangMoPhong>[];
  var tongLai = 0;
  for (var t = 1; t <= soThangToiDa; t++) {
    var nganSach = nganSachThang;
    for (final dc in dieuChinh) {
      if (t - 1 >= dc.tuThang) nganSach += dc.soTien;
    }
    var laiThang = 0;
    for (var i = 0; i < duNo.length; i++) {
      if (duNo[i] <= 0) continue;
      final lai = (duNo[i] * cacNo[i].laiSuatNam / 12).round();
      duNo[i] += lai;
      laiThang += lai;
    }
    tongLai += laiThang;

    var con = nganSach < 0 ? 0 : nganSach;
    // Trả tối thiểu.
    for (var i = 0; i < duNo.length && con > 0; i++) {
      if (duNo[i] <= 0) continue;
      var tra = cacNo[i].traToiThieu;
      if (tra > duNo[i]) tra = duNo[i];
      if (tra > con) tra = con;
      duNo[i] -= tra;
      con -= tra;
    }
    // Trả thêm theo chiến lược.
    final thuTu = [
      for (var i = 0; i < duNo.length; i++)
        if (duNo[i] > 0) i,
    ];
    if (chienLuoc == ChienLuoc.laiCaoTruoc) {
      thuTu.sort((a, b) {
        final c = cacNo[b].laiSuatNam.compareTo(cacNo[a].laiSuatNam);
        return c != 0 ? c : duNo[a].compareTo(duNo[b]);
      });
    } else {
      thuTu.sort((a, b) => duNo[a].compareTo(duNo[b]));
    }
    for (final i in thuTu) {
      if (con <= 0) break;
      final tra = duNo[i] < con ? duNo[i] : con;
      duNo[i] -= tra;
      con -= tra;
    }
    for (var i = 0; i < duNo.length; i++) {
      if (duNo[i] <= 0 && hetTungKhoan[i] == null) hetTungKhoan[i] = t;
    }
    final daTra = (nganSach < 0 ? 0 : nganSach) - con;
    cacThang.add(ThangMoPhong(t, congThang(bd, t - 1, ngayGoc: 1), List.of(duNo), laiThang, daTra));
    if (duNo.every((x) => x <= 0)) {
      return KetQuaMoPhong(cacThang, t, hetTungKhoan, tongLai, bd);
    }
  }
  return KetQuaMoPhong(cacThang, null, hetTungKhoan, tongLai, bd);
}

/// Tìm số tiền nhỏ nhất (bước [buoc] đồng) thoả [dat], tìm nhị phân trong [0, tran].
int? _timNhoNhat(bool Function(int) dat, int tran, int buoc) {
  if (!dat(tran)) return null;
  if (dat(0)) return 0;
  var thap = 0, cao = tran;
  while (cao - thap > buoc) {
    final giua = thap + (cao - thap) ~/ 2;
    if (dat(giua)) {
      cao = giua;
    } else {
      thap = giua;
    }
  }
  // Làm tròn lên bội số của [buoc] cho dễ đọc.
  return ((cao + buoc - 1) ~/ buoc) * buoc;
}

int _tran(List<KhoanNoMoPhong> cacNo) {
  final tong = cacNo.fold<int>(0, (s, n) => s + (n.duNo > 0 ? n.duNo : 0));
  return tong * 2 + 1000000;
}

/// Muốn hết nợ trong [soThangMucTieu] tháng thì mỗi tháng phải dành bao nhiêu cho trả nợ?
int? timNganSachCan({
  required List<KhoanNoMoPhong> cacNo,
  required int soThangMucTieu,
  ChienLuoc chienLuoc = ChienLuoc.laiCaoTruoc,
  int buoc = 1000,
}) {
  bool dat(int x) {
    final kq = moPhongTraNo(cacNo: cacNo, nganSachThang: x, chienLuoc: chienLuoc, soThangToiDa: soThangMucTieu);
    return kq.hetNo && kq.soThangHetNo! <= soThangMucTieu;
  }

  return _timNhoNhat(dat, _tran(cacNo), buoc);
}

/// Hiện dành [nganSachHienTai]/tháng. Từ tháng thứ [tuThang], thu nhập (tiền dành trả nợ)
/// phải tăng thêm bao nhiêu mỗi tháng để hết nợ trong [soThangMucTieu] tháng?
int? timTangThuCan({
  required List<KhoanNoMoPhong> cacNo,
  required int nganSachHienTai,
  required int soThangMucTieu,
  int tuThang = 0,
  ChienLuoc chienLuoc = ChienLuoc.laiCaoTruoc,
  int buoc = 1000,
}) {
  bool dat(int x) {
    final kq = moPhongTraNo(
      cacNo: cacNo,
      nganSachThang: nganSachHienTai,
      dieuChinh: [DieuChinhThu(tuThang, x)],
      chienLuoc: chienLuoc,
      soThangToiDa: soThangMucTieu,
    );
    return kq.hetNo && kq.soThangHetNo! <= soThangMucTieu;
  }

  if (tuThang >= soThangMucTieu) {
    // Tăng quá muộn: chỉ đạt nếu không cần tăng.
    return dat(0) ? 0 : null;
  }
  return _timNhoNhat(dat, _tran(cacNo), buoc);
}
