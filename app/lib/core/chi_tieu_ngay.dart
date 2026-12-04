// Chi tiêu từng ngày so với trung bình tuần / tháng, và mức nên tiêu mỗi ngày cho phần còn lại của tháng.
// Hàm thuần: nhận danh sách, trả kết quả — test được không cần giao diện.

import '../data/models.dart';
import 'ngay.dart';
import 'thoi_gian.dart';
import 'thong_ke.dart';

/// Các con số chi của một ngày (hoặc trung bình mỗi ngày của một kỳ).
class BaKhoanChi {
  /// Tổng chi (gồm phí chuyển tiền).
  final int tong;

  /// Chi thuộc danh mục ăn uống.
  final int anUong;

  /// Chi thuộc danh mục mua sắm.
  final int muaSam;

  /// Chi ngoài dự tính: gắn cờ ngoài kế hoạch, hoặc thuộc danh mục không có dự kiến trong tháng.
  final int ngoaiLe;

  const BaKhoanChi(this.tong, this.anUong, this.muaSam, this.ngoaiLe);

  static const khong = BaKhoanChi(0, 0, 0, 0);

  BaKhoanChi operator +(BaKhoanChi o) =>
      BaKhoanChi(tong + o.tong, anUong + o.anUong, muaSam + o.muaSam, ngoaiLe + o.ngoaiLe);

  BaKhoanChi chia(int n) => n <= 0
      ? khong
      : BaKhoanChi((tong / n).round(), (anUong / n).round(), (muaSam / n).round(), (ngoaiLe / n).round());
}

enum SoVoiTrungBinh { duoi, bang, tren }

SoVoiTrungBinh soVoi(int giaTri, int trungBinh) => giaTri > trungBinh
    ? SoVoiTrungBinh.tren
    : giaTri < trungBinh
    ? SoVoiTrungBinh.duoi
    : SoVoiTrungBinh.bang;

class ChiTieuNgay {
  final DateTime ngay;
  final BaKhoanChi chi;

  /// Trung bình mỗi ngày của tuần chứa [ngay] (chỉ tính các ngày đã qua, gồm cả hôm nay).
  final BaKhoanChi tbTuan;

  /// Trung bình mỗi ngày của tháng chứa [ngay] (chỉ tính các ngày đã qua, gồm cả hôm nay).
  final BaKhoanChi tbThang;

  const ChiTieuNgay(this.ngay, this.chi, this.tbTuan, this.tbThang);

  SoVoiTrungBinh get soVoiTuan => soVoi(chi.tong, tbTuan.tong);
  SoVoiTrungBinh get soVoiThang => soVoi(chi.tong, tbThang.tong);
}

/// Bảng tính chi theo ngày; mỗi tháng chỉ tính "ngoài dự tính" một lần.
class _BangChi {
  final List<GiaoDich> ds;
  final List<KhoanKeHoach> khoans;
  final List<SuKien> suKiens;
  final Set<int> anUongIds;
  final Set<int> muaSamIds;
  final _ngoaiLeTheoThang = <DateTime, Map<DateTime, int>>{};
  final _theoNgay = <DateTime, BaKhoanChi>{};

  _BangChi(this.ds, this.khoans, this.suKiens, this.anUongIds, this.muaSamIds);

  Map<DateTime, int> _ngoaiLe(DateTime ngay) {
    final thang = Ky.chua(LoaiKy.thang, ngay);
    return _ngoaiLeTheoThang.putIfAbsent(thang.dau, () {
      final kq = ngoaiDuTinh(khoans: khoans, suKiens: suKiens, ds: ds, tu: thang.dau, den: thang.sau);
      final m = <DateTime, int>{};
      for (final g in [...kq.coCo, ...kq.khongCoKeHoach]) {
        m[g.ngay] = (m[g.ngay] ?? 0) + g.soTien;
      }
      return m;
    });
  }

  BaKhoanChi ngay(DateTime d) => _theoNgay.putIfAbsent(d, () {
    final sau = congNgay(d, 1);
    final tong = tongThuChi(ds, d, sau).chi;
    final theoDm = theoDanhMuc(ds, d, sau, HuongTien.chi);
    int cua(Set<int> ids) => theoDm.entries.where((e) => ids.contains(e.key)).fold<int>(0, (s, e) => s + e.value);
    return BaKhoanChi(tong, cua(anUongIds), cua(muaSamIds), _ngoaiLe(d)[d] ?? 0);
  });

  /// Tổng chi trong [tu, den) (tính thẳng theo khoảng, không cộng từng ngày).
  BaKhoanChi tongKhoang(DateTime tu, DateTime den) {
    final tong = tongThuChi(ds, tu, den).chi;
    final theoDm = theoDanhMuc(ds, tu, den, HuongTien.chi);
    int cua(Set<int> ids) => theoDm.entries.where((e) => ids.contains(e.key)).fold<int>(0, (s, e) => s + e.value);
    var ngoaiLe = 0;
    for (var t = DateTime(tu.year, tu.month, 1); t.isBefore(den); t = DateTime(t.year, t.month + 1, 1)) {
      for (final e in _ngoaiLe(t).entries) {
        if (!e.key.isBefore(tu) && e.key.isBefore(den)) ngoaiLe += e.value;
      }
    }
    return BaKhoanChi(tong, cua(anUongIds), cua(muaSamIds), ngoaiLe);
  }

  /// Trung bình mỗi ngày trong [tu, den).
  BaKhoanChi trungBinh(DateTime tu, DateTime den) {
    final n = soNgayGiua(tu, den);
    var tong = BaKhoanChi.khong;
    for (var i = 0; i < n; i++) {
      tong += ngay(congNgay(tu, i));
    }
    return tong.chia(n);
  }
}

/// Chi tiêu của [soNgay] ngày gần nhất, tính đến [homNay] (mới nhất trước).
/// [anUongIds], [muaSamIds]: các danh mục chi được tính là ăn uống / mua sắm.
List<ChiTieuNgay> chiTieuCacNgay({
  required List<GiaoDich> ds,
  required List<KhoanKeHoach> khoans,
  required List<SuKien> suKiens,
  required Set<int> anUongIds,
  Set<int> muaSamIds = const {},
  required DateTime homNay,
  int soNgay = 7,
}) {
  final bang = _BangChi(ds, khoans, suKiens, anUongIds, muaSamIds);
  final ngayMai = congNgay(homNay, 1);
  DateTime denHomNay(DateTime sau) => sau.isAfter(ngayMai) ? ngayMai : sau;
  return [
    for (var i = 0; i < soNgay; i++)
      () {
        final d = congNgay(homNay, -i);
        final tuan = Ky.chua(LoaiKy.tuan, d);
        final thang = Ky.chua(LoaiKy.thang, d);
        return ChiTieuNgay(
          d,
          bang.ngay(d),
          bang.trungBinh(tuan.dau, denHomNay(tuan.sau)),
          bang.trungBinh(thang.dau, denHomNay(thang.sau)),
        );
      }(),
  ];
}

class MucTieuMoiNgay {
  /// Thu − chi của tháng tính đến nay (giao dịch đã hoàn tất).
  final int conLai;

  /// Phần dự chi của tháng chưa chi: tổng theo danh mục của max(0, dự kiến − thực tế).
  final int duChiChuaChi;

  /// Số ngày còn lại của tháng, gồm hôm nay.
  final int soNgayConLai;

  const MucTieuMoiNgay(this.conLai, this.duChiChuaChi, this.soNgayConLai);

  int get duocTieu => conLai - duChiChuaChi;

  /// Số tiền trung bình được tiêu mỗi ngày còn lại (âm nghĩa là đã thiếu).
  int get moiNgay => soNgayConLai <= 0 ? duocTieu : (duocTieu / soNgayConLai).floor();
}

/// (Tiền còn lại của tháng − dự chi chưa chi của tháng) ÷ số ngày còn lại của tháng.
MucTieuMoiNgay mucTieuMoiNgay({
  required List<GiaoDich> ds,
  required List<KhoanKeHoach> khoans,
  required List<SuKien> suKiens,
  required DateTime homNay,
}) {
  final thang = Ky.chua(LoaiKy.thang, homNay);
  final conLai = tongThuChi(ds, thang.dau, thang.sau).conLai;
  final duChi = duChiTheoDanhMuc(khoans: khoans, suKiens: suKiens, ds: ds, tu: thang.dau, den: thang.sau)
      .fold<int>(0, (s, d) => s + (d.conDuoc > 0 ? d.conDuoc : 0));
  return MucTieuMoiNgay(conLai, duChi, soNgayGiua(homNay, thang.sau));
}

/// Thống kê một tuần / một tháng để so sánh các kỳ với nhau.
class ThongKeKy {
  final Ky ky;
  final int thu;
  final BaKhoanChi chi;

  /// Số ngày của kỳ được tính (kỳ bị khoảng chọn cắt ngang hoặc đang dở chỉ tính phần đã có).
  final int soNgayDaQua;

  /// Kỳ chứa hôm nay.
  final bool laKyHienTai;

  const ThongKeKy(this.ky, this.thu, this.chi, this.soNgayDaQua, {this.laKyHienTai = false});

  /// Chỉ tính một phần kỳ.
  bool get chuaTron => soNgayDaQua < ky.soNgay;

  /// Chi trung bình mỗi ngày — so được kỳ chưa trọn với kỳ đã trọn.
  int get tbNgay => soNgayDaQua <= 0 ? 0 : (chi.tong / soNgayDaQua).round();
}

/// Các tuần / tháng giao với khoảng [tu, den] (gồm cả ngày [den], không quá [homNay]), cũ nhất trước.
/// Kỳ ở hai đầu khoảng chỉ tính phần nằm trong khoảng.
List<ThongKeKy> soSanhCacKy({
  required List<GiaoDich> ds,
  required List<KhoanKeHoach> khoans,
  required List<SuKien> suKiens,
  required Set<int> anUongIds,
  Set<int> muaSamIds = const {},
  required LoaiKy loai,
  required DateTime tu,
  required DateTime den,
  required DateTime homNay,
}) {
  final bang = _BangChi(ds, khoans, suKiens, anUongIds, muaSamIds);
  final sauCung = congNgay(den.isAfter(homNay) ? homNay : den, 1);
  final kq = <ThongKeKy>[];
  for (var ky = Ky.chua(loai, tu); ky.dau.isBefore(sauCung); ky = ky.tiep) {
    final a = ky.dau.isBefore(tu) ? tu : ky.dau;
    final b = ky.sau.isAfter(sauCung) ? sauCung : ky.sau;
    if (!a.isBefore(b)) continue;
    kq.add(
      ThongKeKy(
        ky,
        tongThuChi(ds, a, b).thu,
        bang.tongKhoang(a, b),
        soNgayGiua(a, b),
        laKyHienTai: ky.chua(homNay),
      ),
    );
  }
  return kq;
}

/// Chi của từng ngày trong [tu, den] (gồm cả ngày [den]), cũ nhất trước.
List<(DateTime, BaKhoanChi)> chiCacNgay({
  required List<GiaoDich> ds,
  required List<KhoanKeHoach> khoans,
  required List<SuKien> suKiens,
  required Set<int> anUongIds,
  Set<int> muaSamIds = const {},
  required DateTime tu,
  required DateTime den,
}) {
  final bang = _BangChi(ds, khoans, suKiens, anUongIds, muaSamIds);
  final n = soNgayGiua(tu, den) + 1;
  return [
    for (var i = 0; i < n; i++) (congNgay(tu, i), bang.ngay(congNgay(tu, i))),
  ];
}
