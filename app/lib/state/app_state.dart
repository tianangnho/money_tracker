// Trạng thái toàn app: giữ dữ liệu trong bộ nhớ (dữ liệu cá nhân nhỏ), ghi xuống Kho khi thay đổi.

import 'package:flutter/foundation.dart';

import '../core/lan_phat_sinh.dart';
import '../core/ngay.dart';
import '../core/so_du_vi.dart';
import '../data/du_lieu_mac_dinh.dart';
import '../data/kho.dart';
import '../data/models.dart';

class AppState extends ChangeNotifier {
  final Kho kho;
  AppState(this.kho);

  bool daTai = false;
  List<Vi> vis = [];
  List<DanhMuc> danhMucs = [];
  List<GiaoDich> giaoDichs = [];
  List<No> nos = [];
  List<KhoanKeHoach> khoans = [];
  List<SuKien> suKiens = [];
  List<MucTieu> mucTieux = [];
  List<TaiSan> taiSans = [];
  String ngonNgu = 'vi';
  int? _caiDatId;

  Map<int, int> _soDu = {};

  DateTime? _ngayTaoGdDen;

  Future<void> tai() async {
    var cauHinh = await kho.docBang(bangCaiDat);
    if (cauHinh.isEmpty) {
      await kho.them(bangCaiDat, {'ngon_ngu': ngonNgu, 'ngay_tao_gd_den': ngayKey(homNay())});
      cauHinh = await kho.docBang(bangCaiDat);
    }
    final c = cauHinh.first;
    _caiDatId = c['id'] as int;
    ngonNgu = c['ngon_ngu'] as String? ?? 'vi';
    _ngayTaoGdDen = docNgay(c['ngay_tao_gd_den'] as String? ?? ngayKey(homNay()));

    vis = (await kho.docBang(bangVi)).map(Vi.fromMap).toList();
    danhMucs = (await kho.docBang(bangDanhMuc)).map(DanhMuc.fromMap).toList();
    giaoDichs = (await kho.docBang(bangGiaoDich)).map(GiaoDich.fromMap).toList()
      ..sort((a, b) {
        final c = b.ngay.compareTo(a.ngay);
        return c != 0 ? c : (b.id ?? 0).compareTo(a.id ?? 0);
      });
    nos = (await kho.docBang(bangNo)).map(No.fromMap).toList();
    khoans = (await kho.docBang(bangKhoanKeHoach)).map(KhoanKeHoach.fromMap).toList();
    suKiens = (await kho.docBang(bangSuKien)).map(SuKien.fromMap).toList();
    mucTieux = (await kho.docBang(bangMucTieu)).map(MucTieu.fromMap).toList();
    taiSans = (await kho.docBang(bangTaiSan)).map(TaiSan.fromMap).toList();
    _soDu = soDuCacVi(vis, giaoDichs);
    daTai = true;
    notifyListeners();
  }

  Future<void> khoiDong() async {
    await tai();
    await _taoGiaoDichDenHan();
    await tai();
  }

  Future<void> _taoGiaoDichDenHan() async {
    final homNayHienTai = homNay();
    final tu = _ngayTaoGdDen == null || _ngayTaoGdDen!.isAfter(homNayHienTai) ? homNayHienTai : _ngayTaoGdDen!;
    final den = congNgay(homNayHienTai, 1);
    final daCoNguon = giaoDichs.map((g) => g.nguonKey).whereType<String>().toSet();
    for (final p in tatCaPhatSinh(khoans, suKiens, tu, den)) {
      if (p.soTien <= 0 || (p.khoanId == null && p.suKienId == null)) continue;
      final id = p.khoanId ?? p.suKienId!;
      final nguonKey = '${p.khoanId == null ? 'su_kien' : 'khoan'}:$id:${ngayKey(p.ngay)}';
      if (daCoNguon.contains(nguonKey)) continue;
      if (p.suKienId != null && giaoDichs.any((g) => g.suKienId == p.suKienId && g.ngay == p.ngay && g.hoanTat)) {
        continue;
      }
      final khoan = p.khoanId == null ? null : khoans.where((k) => k.id == p.khoanId).firstOrNull;
      final suKien = p.suKienId == null ? null : suKiens.where((s) => s.id == p.suKienId).firstOrNull;
      final viId = (khoan?.viId ?? suKien?.viId) ?? viDangDung.firstOrNull?.id;
      if (viId == null) continue;
      await kho.them(
        bangGiaoDich,
        GiaoDich(
          loai: p.huong == HuongTien.thu ? LoaiGiaoDich.thu : LoaiGiaoDich.chi,
          soTien: p.soTien,
          ngay: p.ngay,
          viId: viId,
          danhMucId: p.danhMucId,
          suKienId: p.suKienId,
          khoanId: p.khoanId,
          nguonKey: nguonKey,
          hoanTat: false,
        ).toMap(),
      );
      daCoNguon.add(nguonKey);
    }
    _ngayTaoGdDen = homNayHienTai;
    await kho.sua(bangCaiDat, _caiDatId!, {'ngon_ngu': ngonNgu, 'ngay_tao_gd_den': ngayKey(homNayHienTai)});
  }

  Future<void> _taiVaTaoGiaoDichDenHan() async {
    await tai();
    await _taoGiaoDichDenHan();
    await tai();
  }

  Future<void> doiNgonNgu(String code) async {
    if (code != 'vi' && code != 'en' || code == ngonNgu) return;
    ngonNgu = code;
    await kho.sua(bangCaiDat, _caiDatId!, {'ngon_ngu': ngonNgu, 'ngay_tao_gd_den': ngayKey(_ngayTaoGdDen ?? homNay())});
    notifyListeners();
  }

  // ------------------------------------------------------------ tra cứu

  Vi? vi(int? id) => id == null ? null : vis.where((v) => v.id == id).firstOrNull;
  DanhMuc? danhMuc(int? id) => id == null ? null : danhMucs.where((d) => d.id == id).firstOrNull;
  No? no(int? id) => id == null ? null : nos.where((n) => n.id == id).firstOrNull;
  SuKien? suKien(int? id) => id == null ? null : suKiens.where((s) => s.id == id).firstOrNull;
  TaiSan? taiSan(int? id) => id == null ? null : taiSans.where((t) => t.id == id).firstOrNull;

  List<Vi> get viDangDung => vis.where((v) => !v.luuTru).toList();
  List<DanhMuc> danhMucTheo(HuongTien h) => danhMucs.where((d) => d.huong == h).toList();

  int soDu(int viId) => _soDu[viId] ?? 0;
  TongTaiSan get tongTaiSan => tinhTongTaiSan(vis, nos, giaoDichs);
  int get tongTaiSanTichLuyVnd => taiSans.fold<int>(0, (tong, t) => tong + t.giaTriVnd);
  List<TaiSan> taiSanTheoLoai(LoaiTaiSan loai) => taiSans.where((t) => t.loai == loai).toList();
  int conNoCua(No n) => conNo(n, giaoDichs);
  List<GiaoDich> giaoDichCuaNo(int noId) => giaoDichs.where((g) => g.noId == noId).toList();
  List<GiaoDich> giaoDichCuaVi(int viId) => giaoDichs.where((g) => g.viId == viId || g.viDichId == viId).toList();
  List<GiaoDich> giaoDichCuaSuKien(int suKienId) => giaoDichs.where((g) => g.suKienId == suKienId).toList();

  DanhMuc? danhMucTheoTen(String ten) => danhMucs.where((d) => d.ten == ten).firstOrNull;

  // ------------------------------------------------------------ ghi

  Future<int> _luu(String bang, int? id, Map<String, Object?> dong) async {
    if (id == null) return kho.them(bang, dong);
    await kho.sua(bang, id, dong);
    return id;
  }

  Future<int> luuVi(Vi v) async {
    final id = await _luu(bangVi, v.id, v.toMap());
    await tai();
    return id;
  }

  /// Chỉ xoá được ví chưa có giao dịch; còn giao dịch thì nên lưu trữ (ẩn).
  Future<bool> xoaVi(Vi v) async {
    if (giaoDichCuaVi(v.id!).isNotEmpty) return false;
    await kho.xoa(bangVi, v.id!);
    await tai();
    return true;
  }

  Future<int> luuDanhMuc(DanhMuc d) async {
    final id = await _luu(bangDanhMuc, d.id, d.toMap());
    await tai();
    return id;
  }

  bool danhMucDangDung(int id) =>
      giaoDichs.any((g) => g.danhMucId == id) ||
      khoans.any((k) => k.danhMucId == id) ||
      suKiens.any((s) => s.danhMucId == id);

  Future<bool> xoaDanhMuc(DanhMuc d) async {
    if (danhMucDangDung(d.id!)) return false;
    await kho.xoa(bangDanhMuc, d.id!);
    await tai();
    return true;
  }

  Future<int> luuGiaoDich(GiaoDich g) async {
    final id = await _luu(bangGiaoDich, g.id, g.toMap());
    await _tuTatToan(g.noId);
    await tai();
    return id;
  }

  Future<void> xoaGiaoDich(GiaoDich g) async {
    await kho.xoa(bangGiaoDich, g.id!);
    await tai();
  }

  Future<int> luuNo(No n) async {
    final id = await _luu(bangNo, n.id, n.toMap());
    await tai();
    return id;
  }

  /// Xoá khoản nợ cùng mọi giao dịch gắn với nó (giải ngân, trả nợ...).
  Future<void> xoaNo(No n) async {
    await kho.xoaTheo(bangGiaoDich, 'no_id', n.id!);
    await kho.xoa(bangNo, n.id!);
    await tai();
  }

  /// Khi đã trả hết thì tự đánh dấu tất toán; vay thêm thì mở lại.
  Future<void> _tuTatToan(int? noId) async {
    if (noId == null) return;
    final dsMoi = (await kho.docBang(bangGiaoDich)).map(GiaoDich.fromMap).toList();
    final n = no(noId);
    if (n == null) return;
    final con = conNo(n, dsMoi);
    final tatToan = con <= 0;
    if (tatToan != n.tatToan) await kho.sua(bangNo, noId, n.copyWith(tatToan: tatToan).toMap());
  }

  Future<int> luuMucTieu(MucTieu m) async {
    final id = await _luu(bangMucTieu, m.id, m.toMap());
    await tai();
    return id;
  }

  Future<void> xoaMucTieu(MucTieu m) async {
    await kho.xoa(bangMucTieu, m.id!);
    await tai();
  }

  Future<int> luuTaiSan(TaiSan t) async {
    final id = await _luu(bangTaiSan, t.id, t.toMap());
    await tai();
    return id;
  }

  Future<void> xoaTaiSan(TaiSan t) async {
    await kho.xoa(bangTaiSan, t.id!);
    await tai();
  }

  Future<int> luuKhoan(KhoanKeHoach k) async {
    final id = await _luu(bangKhoanKeHoach, k.id, k.toMap());
    await _taiVaTaoGiaoDichDenHan();
    return id;
  }

  Future<void> xoaKhoan(KhoanKeHoach k) async {
    await kho.xoa(bangKhoanKeHoach, k.id!);
    await tai();
  }

  Future<int> luuSuKien(SuKien s) async {
    final id = await _luu(bangSuKien, s.id, s.toMap());
    await _taiVaTaoGiaoDichDenHan();
    return id;
  }

  Future<void> xoaSuKien(SuKien s) async {
    await kho.xoa(bangSuKien, s.id!);
    await tai();
  }

  /// Nạp kế hoạch thu chi + các khoản nợ của gia đình (idea2.md).
  /// Bỏ qua khoản đã có cùng tên nên bấm nhiều lần cũng không bị trùng.
  /// Trả về (số khoản kế hoạch, số khoản nợ) vừa thêm.
  Future<(int, int)> napKeHoachGiaDinh() async {
    final kq = await napKeHoachGiaDinhVaoKho(kho);
    await _taiVaTaoGiaoDichDenHan();
    return kq;
  }

  // ------------------------------------------------------------ dữ liệu, sao lưu

  Future<List<String>> dsBanSaoLuu() => kho.dsBanSaoLuu();

  Future<int> xoaBanSaoLuu() => kho.xoaBanSaoLuu();

  /// Sao lưu rồi xoá toàn bộ dữ liệu, quay về như mới cài (giữ ngôn ngữ đang chọn).
  /// Trả về đường dẫn bản sao lưu.
  Future<String?> datLaiDuLieu() async {
    final bak = await kho.datLai();
    await khoiDong();
    return bak;
  }

  /// Thêm bộ lễ Tết mẫu (bỏ qua cái đã có cùng tên).
  Future<int> themSuKienMau() async {
    final daCo = suKiens.map((s) => s.ten).toSet();
    final dmLiXi = danhMucTheoTen('Lì xì Tết')?.id;
    final dmNgoaiGiao = danhMucTheoTen('Ngoại giao, hiếu hỉ')?.id;
    var dem = 0;
    for (final s in suKienMau) {
      if (daCo.contains(s.ten)) continue;
      final dm = s.ten.contains('Nguyên Đán') ? dmLiXi : dmNgoaiGiao;
      final moi = SuKien(ten: s.ten, loai: s.loai, kieuLich: s.kieuLich, ngay: s.ngay, thang: s.thang, danhMucId: dm);
      await kho.them(bangSuKien, moi.toMap());
      dem++;
    }
    await tai();
    return dem;
  }
}
