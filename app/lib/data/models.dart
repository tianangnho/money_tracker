// Các lớp dữ liệu và chuyển đổi qua lại với dòng CSDL (Map).
// Số tiền luôn là int (đơn vị đồng). Ngày lưu dạng 'yyyy-MM-dd'.

import '../core/ngay.dart';

// ---------------------------------------------------------------- Ví

enum LoaiVi { tienMat, taiKhoan, theTinDung, viDienTu }

extension LoaiViTen on LoaiVi {
  String get ten => switch (this) {
    LoaiVi.tienMat => 'Tiền mặt',
    LoaiVi.taiKhoan => 'Tài khoản ngân hàng',
    LoaiVi.theTinDung => 'Thẻ tín dụng',
    LoaiVi.viDienTu => 'Ví điện tử',
  };
  bool get laThe => this == LoaiVi.theTinDung;
}

class Vi {
  final int? id;
  final String ten;
  final LoaiVi loai;

  /// Số dư lúc bắt đầu dùng app. Thẻ tín dụng: số âm = dư nợ ban đầu.
  final int soDuBanDau;
  final int? hanMuc;
  final int? ngaySaoKe;
  final int? ngayHanThanhToan;
  final double? laiSuatNam;
  final bool luuTru;
  final String ghiChu;

  const Vi({
    this.id,
    required this.ten,
    required this.loai,
    this.soDuBanDau = 0,
    this.hanMuc,
    this.ngaySaoKe,
    this.ngayHanThanhToan,
    this.laiSuatNam,
    this.luuTru = false,
    this.ghiChu = '',
  });

  Map<String, Object?> toMap() => {
    'ten': ten,
    'loai': loai.name,
    'so_du_ban_dau': soDuBanDau,
    'han_muc': hanMuc,
    'ngay_sao_ke': ngaySaoKe,
    'ngay_han_tt': ngayHanThanhToan,
    'lai_suat_nam': laiSuatNam,
    'luu_tru': luuTru ? 1 : 0,
    'ghi_chu': ghiChu,
  };

  factory Vi.fromMap(Map<String, Object?> m) => Vi(
    id: m['id'] as int?,
    ten: m['ten'] as String,
    loai: LoaiVi.values.byName(m['loai'] as String),
    soDuBanDau: m['so_du_ban_dau'] as int? ?? 0,
    hanMuc: m['han_muc'] as int?,
    ngaySaoKe: m['ngay_sao_ke'] as int?,
    ngayHanThanhToan: m['ngay_han_tt'] as int?,
    laiSuatNam: (m['lai_suat_nam'] as num?)?.toDouble(),
    luuTru: (m['luu_tru'] as int? ?? 0) == 1,
    ghiChu: m['ghi_chu'] as String? ?? '',
  );
}

// ---------------------------------------------------------------- Danh mục

enum HuongTien { thu, chi }

extension HuongTienTen on HuongTien {
  String get ten => this == HuongTien.thu ? 'Thu' : 'Chi';
}

class DanhMuc {
  final int? id;
  final String ten;
  final HuongTien huong;

  /// Khoá biểu tượng trong bảng `bieuTuongDanhMuc` (widgets/bieu_tuong.dart).
  final String bieuTuong;

  /// Màu ARGB.
  final int mau;

  const DanhMuc({this.id, required this.ten, required this.huong, this.bieuTuong = 'khac', this.mau = 0xFF607D8B});

  Map<String, Object?> toMap() => {'ten': ten, 'huong': huong.name, 'bieu_tuong': bieuTuong, 'mau': mau};

  factory DanhMuc.fromMap(Map<String, Object?> m) => DanhMuc(
    id: m['id'] as int?,
    ten: m['ten'] as String,
    huong: HuongTien.values.byName(m['huong'] as String),
    bieuTuong: m['bieu_tuong'] as String? ?? 'khac',
    mau: m['mau'] as int? ?? 0xFF607D8B,
  );
}

// ---------------------------------------------------------------- Giao dịch

enum LoaiGiaoDich { thu, chi, chuyen, dieuChinh }

extension LoaiGiaoDichTen on LoaiGiaoDich {
  String get ten => switch (this) {
    LoaiGiaoDich.thu => 'Thu',
    LoaiGiaoDich.chi => 'Chi',
    LoaiGiaoDich.chuyen => 'Chuyển',
    LoaiGiaoDich.dieuChinh => 'Điều chỉnh',
  };
}

/// Vai trò của giao dịch đối với một khoản nợ.
/// - giaiNgan: tiền vay nhận về (đi vay) / tiền đưa cho mượn (cho vay) lúc tạo khoản nợ —
///   chỉ đổi số dư ví, không đổi số còn nợ (đã nằm trong số gốc).
/// - vayThem: vay thêm / cho mượn thêm — tăng số còn nợ.
/// - traNo: trả nợ (đi vay) / thu nợ về (cho vay) — giảm số còn nợ.
enum VaiTroNo { giaiNgan, vayThem, traNo }

class GiaoDich {
  final int? id;
  final LoaiGiaoDich loai;

  /// thu/chi/chuyển: số dương. Điều chỉnh: có dấu (+ tăng, − giảm).
  final int soTien;
  final DateTime ngay;
  final int viId;

  /// Chỉ dùng khi loai = chuyen.
  final int? viDichId;

  /// Phí chuyển (tính là chi), trừ thêm ở ví nguồn.
  final int phi;
  final int? danhMucId;
  final String ghiChu;
  final bool ngoaiKeHoach;
  final int? noId;
  final VaiTroNo? vaiTroNo;
  final int? suKienId;
  final int? khoanId;
  final String? nguonKey;
  final bool hoanTat;

  const GiaoDich({
    this.id,
    required this.loai,
    required this.soTien,
    required this.ngay,
    required this.viId,
    this.viDichId,
    this.phi = 0,
    this.danhMucId,
    this.ghiChu = '',
    this.ngoaiKeHoach = false,
    this.noId,
    this.vaiTroNo,
    this.suKienId,
    this.khoanId,
    this.nguonKey,
    this.hoanTat = true,
  });

  /// Có tính vào thống kê thu/chi không và đã được xác nhận là giao dịch thực tế.
  bool get tinhThuChi => hoanTat && vaiTroNo == null && (loai == LoaiGiaoDich.thu || loai == LoaiGiaoDich.chi);

  GiaoDich copyWith({bool? hoanTat}) => GiaoDich(
    id: id,
    loai: loai,
    soTien: soTien,
    ngay: ngay,
    viId: viId,
    viDichId: viDichId,
    phi: phi,
    danhMucId: danhMucId,
    ghiChu: ghiChu,
    ngoaiKeHoach: ngoaiKeHoach,
    noId: noId,
    vaiTroNo: vaiTroNo,
    suKienId: suKienId,
    khoanId: khoanId,
    nguonKey: nguonKey,
    hoanTat: hoanTat ?? this.hoanTat,
  );

  Map<String, Object?> toMap() => {
    'loai': loai.name,
    'so_tien': soTien,
    'ngay': ngayKey(ngay),
    'vi_id': viId,
    'vi_dich_id': viDichId,
    'phi': phi,
    'danh_muc_id': danhMucId,
    'ghi_chu': ghiChu,
    'ngoai_ke_hoach': ngoaiKeHoach ? 1 : 0,
    'no_id': noId,
    'vai_tro_no': vaiTroNo?.name,
    'su_kien_id': suKienId,
    'khoan_id': khoanId,
    'nguon_key': nguonKey,
    'hoan_tat': hoanTat ? 1 : 0,
  };

  factory GiaoDich.fromMap(Map<String, Object?> m) => GiaoDich(
    id: m['id'] as int?,
    loai: LoaiGiaoDich.values.byName(m['loai'] as String),
    soTien: m['so_tien'] as int,
    ngay: docNgay(m['ngay'] as String),
    viId: m['vi_id'] as int,
    viDichId: m['vi_dich_id'] as int?,
    phi: m['phi'] as int? ?? 0,
    danhMucId: m['danh_muc_id'] as int?,
    ghiChu: m['ghi_chu'] as String? ?? '',
    ngoaiKeHoach: (m['ngoai_ke_hoach'] as int? ?? 0) == 1,
    noId: m['no_id'] as int?,
    vaiTroNo: m['vai_tro_no'] == null ? null : VaiTroNo.values.byName(m['vai_tro_no'] as String),
    suKienId: m['su_kien_id'] as int?,
    khoanId: m['khoan_id'] as int?,
    nguonKey: m['nguon_key'] as String?,
    hoanTat: (m['hoan_tat'] as int? ?? 1) == 1,
  );
}

// ---------------------------------------------------------------- Nợ

enum LoaiNo { diVay, choVay }

extension LoaiNoTen on LoaiNo {
  String get ten => this == LoaiNo.diVay ? 'Mình nợ (đi vay)' : 'Nợ mình (cho vay)';
}

class No {
  final int? id;
  final String ten;
  final LoaiNo loai;
  final String doiTac;
  final int soTienGoc;
  final DateTime ngayVay;
  final DateTime? hanTra;
  final double? laiSuatNam;

  /// Số tiền trả tối thiểu mỗi tháng (dùng cho dự báo).
  final int? traToiThieu;
  final String ghiChu;
  final bool tatToan;

  const No({
    this.id,
    required this.ten,
    required this.loai,
    this.doiTac = '',
    required this.soTienGoc,
    required this.ngayVay,
    this.hanTra,
    this.laiSuatNam,
    this.traToiThieu,
    this.ghiChu = '',
    this.tatToan = false,
  });

  No copyWith({bool? tatToan}) => No(
    id: id,
    ten: ten,
    loai: loai,
    doiTac: doiTac,
    soTienGoc: soTienGoc,
    ngayVay: ngayVay,
    hanTra: hanTra,
    laiSuatNam: laiSuatNam,
    traToiThieu: traToiThieu,
    ghiChu: ghiChu,
    tatToan: tatToan ?? this.tatToan,
  );

  Map<String, Object?> toMap() => {
    'ten': ten,
    'loai': loai.name,
    'doi_tac': doiTac,
    'so_tien_goc': soTienGoc,
    'ngay_vay': ngayKey(ngayVay),
    'han_tra': hanTra == null ? null : ngayKey(hanTra!),
    'lai_suat_nam': laiSuatNam,
    'tra_toi_thieu': traToiThieu,
    'ghi_chu': ghiChu,
    'tat_toan': tatToan ? 1 : 0,
  };

  factory No.fromMap(Map<String, Object?> m) => No(
    id: m['id'] as int?,
    ten: m['ten'] as String,
    loai: LoaiNo.values.byName(m['loai'] as String),
    doiTac: m['doi_tac'] as String? ?? '',
    soTienGoc: m['so_tien_goc'] as int,
    ngayVay: docNgay(m['ngay_vay'] as String),
    hanTra: docNgayNull(m['han_tra']),
    laiSuatNam: (m['lai_suat_nam'] as num?)?.toDouble(),
    traToiThieu: m['tra_toi_thieu'] as int?,
    ghiChu: m['ghi_chu'] as String? ?? '',
    tatToan: (m['tat_toan'] as int? ?? 0) == 1,
  );
}

// ---------------------------------------------------------------- Khoản kế hoạch

enum ChuKy { ngay, tuan, thang, quy, nam, motLan }

extension ChuKyTen on ChuKy {
  String get ten => switch (this) {
    ChuKy.ngay => 'Hằng ngày',
    ChuKy.tuan => 'Hằng tuần',
    ChuKy.thang => 'Hằng tháng',
    ChuKy.quy => 'Hằng quý',
    ChuKy.nam => 'Hằng năm',
    ChuKy.motLan => 'Một lần',
  };
}

/// Khoản thu/chi có dự kiến trước: lương, thưởng, lì xì, ăn uống mỗi ngày, bảo hiểm năm...
/// Ngày xảy ra tính từ [ngayBatDau] theo [chuKy] (xem core/lan_phat_sinh.dart).
class KhoanKeHoach {
  final int? id;
  final String ten;
  final HuongTien huong;
  final int? danhMucId;
  final int? viId;
  final int soTien;
  final ChuKy chuKy;
  final DateTime ngayBatDau;
  final DateTime? ngayKetThuc;
  final String ghiChu;

  const KhoanKeHoach({
    this.id,
    required this.ten,
    required this.huong,
    this.danhMucId,
    this.viId,
    required this.soTien,
    required this.chuKy,
    required this.ngayBatDau,
    this.ngayKetThuc,
    this.ghiChu = '',
  });

  Map<String, Object?> toMap() => {
    'ten': ten,
    'huong': huong.name,
    'danh_muc_id': danhMucId,
    'vi_id': viId,
    'so_tien': soTien,
    'chu_ky': chuKy.name,
    'ngay_bat_dau': ngayKey(ngayBatDau),
    'ngay_ket_thuc': ngayKetThuc == null ? null : ngayKey(ngayKetThuc!),
    'ghi_chu': ghiChu,
  };

  factory KhoanKeHoach.fromMap(Map<String, Object?> m) => KhoanKeHoach(
    id: m['id'] as int?,
    ten: m['ten'] as String,
    huong: HuongTien.values.byName(m['huong'] as String),
    danhMucId: m['danh_muc_id'] as int?,
    viId: m['vi_id'] as int?,
    soTien: m['so_tien'] as int,
    chuKy: ChuKy.values.byName(m['chu_ky'] as String),
    ngayBatDau: docNgay(m['ngay_bat_dau'] as String),
    ngayKetThuc: docNgayNull(m['ngay_ket_thuc']),
    ghiChu: m['ghi_chu'] as String? ?? '',
  );
}

// ---------------------------------------------------------------- Sự kiện

enum LoaiSuKien { sinhNhat, damGio, cuoiHoi, leTet, kyNiem, khac }

extension LoaiSuKienTen on LoaiSuKien {
  String get ten => switch (this) {
    LoaiSuKien.sinhNhat => 'Sinh nhật',
    LoaiSuKien.damGio => 'Đám giỗ',
    LoaiSuKien.cuoiHoi => 'Cưới / hiếu / hỉ',
    LoaiSuKien.leTet => 'Lễ, Tết',
    LoaiSuKien.kyNiem => 'Kỷ niệm',
    LoaiSuKien.khac => 'Khác',
  };
}

enum KieuLich { duong, am }

extension KieuLichTen on KieuLich {
  String get ten => this == KieuLich.duong ? 'Dương lịch' : 'Âm lịch';
}

class SuKien {
  final int? id;
  final String ten;
  final LoaiSuKien loai;
  final KieuLich kieuLich;
  final int ngay;
  final int thang;

  /// Năm sinh / năm mất / năm cưới — để tính "lần thứ N".
  final int? namGoc;
  final bool hangNam;

  /// Năm diễn ra (chỉ dùng khi không lặp hằng năm).
  final int? nam;
  final HuongTien huong;
  final int? danhMucId;
  final int? viId;
  final int soTienDuKien;
  final String nguoiLienQuan;
  final String ghiChu;
  final bool bat;

  const SuKien({
    this.id,
    required this.ten,
    required this.loai,
    this.kieuLich = KieuLich.duong,
    required this.ngay,
    required this.thang,
    this.namGoc,
    this.hangNam = true,
    this.nam,
    this.huong = HuongTien.chi,
    this.danhMucId,
    this.viId,
    this.soTienDuKien = 0,
    this.nguoiLienQuan = '',
    this.ghiChu = '',
    this.bat = true,
  });

  SuKien copyWith({bool? bat}) => SuKien(
    id: id,
    ten: ten,
    loai: loai,
    kieuLich: kieuLich,
    ngay: ngay,
    thang: thang,
    namGoc: namGoc,
    hangNam: hangNam,
    nam: nam,
    huong: huong,
    danhMucId: danhMucId,
    viId: viId,
    soTienDuKien: soTienDuKien,
    nguoiLienQuan: nguoiLienQuan,
    ghiChu: ghiChu,
    bat: bat ?? this.bat,
  );

  Map<String, Object?> toMap() => {
    'ten': ten,
    'loai': loai.name,
    'kieu_lich': kieuLich.name,
    'ngay': ngay,
    'thang': thang,
    'nam_goc': namGoc,
    'hang_nam': hangNam ? 1 : 0,
    'nam': nam,
    'huong': huong.name,
    'danh_muc_id': danhMucId,
    'vi_id': viId,
    'so_tien_du_kien': soTienDuKien,
    'nguoi_lien_quan': nguoiLienQuan,
    'ghi_chu': ghiChu,
    'bat': bat ? 1 : 0,
  };

  factory SuKien.fromMap(Map<String, Object?> m) => SuKien(
    id: m['id'] as int?,
    ten: m['ten'] as String,
    loai: LoaiSuKien.values.byName(m['loai'] as String),
    kieuLich: KieuLich.values.byName(m['kieu_lich'] as String),
    ngay: m['ngay'] as int,
    thang: m['thang'] as int,
    namGoc: m['nam_goc'] as int?,
    hangNam: (m['hang_nam'] as int? ?? 1) == 1,
    nam: m['nam'] as int?,
    huong: HuongTien.values.byName(m['huong'] as String),
    danhMucId: m['danh_muc_id'] as int?,
    viId: m['vi_id'] as int?,
    soTienDuKien: m['so_tien_du_kien'] as int? ?? 0,
    nguoiLienQuan: m['nguoi_lien_quan'] as String? ?? '',
    ghiChu: m['ghi_chu'] as String? ?? '',
    bat: (m['bat'] as int? ?? 1) == 1,
  );
}

// ---------------------------------------------------------------- Mục tiêu

class MucTieu {
  final int? id;
  final String ten;
  final String? duongDanAnh;

  const MucTieu({this.id, required this.ten, this.duongDanAnh});

  Map<String, Object?> toMap() => {'ten': ten, 'duong_dan_anh': duongDanAnh};

  factory MucTieu.fromMap(Map<String, Object?> m) =>
      MucTieu(id: m['id'] as int?, ten: m['ten'] as String, duongDanAnh: m['duong_dan_anh'] as String?);
}

// ---------------------------------------------------------------- Tài sản tích lũy

/// Tiền mặt: lưu số lượng 1 × số tiền (đơn vị ₫), giá trị đúng bằng số tiền.
enum LoaiTaiSan { vang, usd, datDai, chungKhoan, tienMat }

extension LoaiTaiSanTen on LoaiTaiSan {
  String get donViMacDinh => switch (this) {
    LoaiTaiSan.vang => 'chỉ',
    LoaiTaiSan.usd => 'USD',
    LoaiTaiSan.datDai => 'm²',
    LoaiTaiSan.chungKhoan => 'cổ phiếu',
    LoaiTaiSan.tienMat => '₫',
  };
}

class TaiSan {
  final int? id;
  final String ten;
  final LoaiTaiSan loai;
  final double soLuong;
  final String donVi;
  final int giaMoiDonViVnd;

  const TaiSan({
    this.id,
    required this.ten,
    required this.loai,
    required this.soLuong,
    required this.donVi,
    required this.giaMoiDonViVnd,
  });

  int get giaTriVnd => (soLuong * giaMoiDonViVnd).round();

  Map<String, Object?> toMap() => {
    'ten': ten,
    'loai': loai.name,
    'so_luong': soLuong,
    'don_vi': donVi,
    'gia_moi_don_vi_vnd': giaMoiDonViVnd,
  };

  factory TaiSan.fromMap(Map<String, Object?> m) => TaiSan(
    id: m['id'] as int?,
    ten: m['ten'] as String,
    loai: LoaiTaiSan.values.byName(m['loai'] as String),
    soLuong: (m['so_luong'] as num).toDouble(),
    donVi: m['don_vi'] as String,
    giaMoiDonViVnd: m['gia_moi_don_vi_vnd'] as int,
  );
}
