// Kế hoạch thu chi và các khoản nợ của gia đình, lấy từ idea2.md (03/12/2026).
// Chỉ được ghi vào CSDL khi người dùng bấm "Nạp kế hoạch gia đình" trong Cài đặt.
//
// Cách đưa lịch vào app:
// - Khoản đều hằng tháng: chu kỳ "Hằng tháng" từ 01/12/2026.
// - Học phí Hấu đổi mức theo tháng: mỗi tháng đóng là một khoản "Hằng năm" riêng
//   (tháng 3, 9, 12: 13.447.000 đ; tháng 1, 2, 4, 5, 10, 11: 2.612.000 đ; tháng 6–8 chưa có số).
// - ILA 30.000.000 đ mỗi 9 tháng: app chưa có chu kỳ 9 tháng nên ghi từng kỳ "Một lần"
//   theo đúng lịch trong idea2.md (03/2027 → 06/2032).
// - Ngày trong tháng chưa rõ nên tạm để ngày 1; người dùng sửa lại trong app nếu cần.
// - Bill ngân hàng 16.600.000 đ là khoản chi hằng tháng riêng, KHÔNG gắn với khoản nợ 1,47 tỷ
//   (chưa xác nhận); lãi suất/lịch trả nợ chưa rõ thì để trống, không đoán.

import 'models.dart';

/// Danh mục cần có thêm (tạo nếu chưa có): tên -> (hướng, biểu tượng, màu).
const danhMucGiaDinh = <DanhMuc>[
  DanhMuc(ten: 'Gia đình', huong: HuongTien.chi, bieuTuong: 'ngoai_giao', mau: 0xFF5D4037),
  DanhMuc(ten: 'Trả ngân hàng', huong: HuongTien.chi, bieuTuong: 'lai', mau: 0xFF37474F),
];

/// Một khoản kế hoạch, danh mục ghi theo tên để tra id lúc nạp.
class KhoanMau {
  final String ten;
  final HuongTien huong;
  final String danhMuc;
  final int soTien;
  final ChuKy chuKy;
  final DateTime batDau;
  final String ghiChu;
  const KhoanMau(this.ten, this.huong, this.danhMuc, this.soTien, this.chuKy, this.batDau, {this.ghiChu = ''});
}

const _ghiNgay = 'Ngày trong tháng tạm để ngày 1, sửa lại nếu cần.';

final khoanGiaDinh = <KhoanMau>[
  // ---------------- Thu
  KhoanMau('Lương', HuongTien.thu, 'Lương', 40000000, ChuKy.thang, DateTime(2026, 12, 1), ghiChu: _ghiNgay),
  KhoanMau(
    'Thưởng tháng 3',
    HuongTien.thu,
    'Thưởng',
    80000000,
    ChuKy.nam,
    DateTime(2027, 3, 1),
    ghiChu: 'Ước tính khoảng 80 triệu mỗi năm.',
  ),

  // ---------------- Hóa đơn hằng tháng
  KhoanMau('Hóa đơn điện', HuongTien.chi, 'Điện nước, mạng', 1000000, ChuKy.thang, DateTime(2026, 12, 1)),
  KhoanMau('Hóa đơn nước', HuongTien.chi, 'Điện nước, mạng', 450000, ChuKy.thang, DateTime(2026, 12, 1)),
  KhoanMau('Hóa đơn Internet', HuongTien.chi, 'Điện nước, mạng', 200000, ChuKy.thang, DateTime(2026, 12, 1)),
  KhoanMau('Hóa đơn rác', HuongTien.chi, 'Điện nước, mạng', 100000, ChuKy.thang, DateTime(2026, 12, 1)),
  KhoanMau('Ứng trước cho ông bà ngoại', HuongTien.chi, 'Gia đình', 850000, ChuKy.thang, DateTime(2026, 12, 1)),
  KhoanMau(
    'Bill ngân hàng',
    HuongTien.chi,
    'Trả ngân hàng',
    16600000,
    ChuKy.thang,
    DateTime(2026, 12, 1),
    ghiChu: 'Chưa xác nhận là tiền trả khoản nợ ngân hàng 1,47 tỷ; chưa tách gốc/lãi.',
  ),

  // ---------------- Học phí Hấu: mỗi tháng đóng một khoản hằng năm
  for (final t in const [3, 9, 12])
    KhoanMau('Học phí Hấu – tháng $t', HuongTien.chi, 'Giáo dục', 13447000, ChuKy.nam, _lanToiCuaThang(t)),
  for (final t in const [1, 2, 4, 5, 10, 11])
    KhoanMau('Học phí Hấu – tháng $t', HuongTien.chi, 'Giáo dục', 2612000, ChuKy.nam, _lanToiCuaThang(t)),

  // ---------------- ILA: 30 triệu mỗi 9 tháng, từ 03/2027
  for (var i = 0; i < 8; i++)
    KhoanMau(
      'ILA (3 khóa) – kỳ ${i + 1}',
      HuongTien.chi,
      'Giáo dục',
      30000000,
      ChuKy.motLan,
      DateTime(2027, 3 + 9 * i, 1),
      ghiChu: 'Mỗi 9 tháng đóng một lần.',
    ),
];

/// Ngày 1 của tháng [thang] gần nhất kể từ 12/2026 (tháng 12 -> 12/2026, các tháng khác -> 2027).
DateTime _lanToiCuaThang(int thang) => thang == 12 ? DateTime(2026, 12, 1) : DateTime(2027, thang, 1);

final noGiaDinh = <No>[
  No(
    ten: 'Nợ ông bà nội',
    loai: LoaiNo.diVay,
    doiTac: 'Ông bà nội',
    soTienGoc: 400000000,
    ngayVay: DateTime(2026, 12, 1),
    hanTra: DateTime(2032, 4, 30),
    laiSuatNam: 0,
    ghiChu: '3 JSC. Không lãi, đáo hạn 4/2032. Ngày vay chưa rõ.',
  ),
  No(
    ten: 'Nợ ông bà ngoại',
    loai: LoaiNo.diVay,
    doiTac: 'Ông bà ngoại',
    soTienGoc: 130000000,
    ngayVay: DateTime(2026, 12, 1),
    ghiChu: '1 bốn số. Lãi suất và hạn trả chưa rõ. Ngày vay chưa rõ.',
  ),
  No(
    ten: 'Nợ ngân hàng',
    loai: LoaiNo.diVay,
    doiTac: 'Ngân hàng',
    soTienGoc: 1470000000,
    ngayVay: DateTime(2026, 12, 1),
    hanTra: DateTime(2047, 12, 31),
    ghiChu: 'Đáo hạn năm 2047 (ngày cụ thể chưa rõ). Lãi suất chưa rõ. Ngày vay chưa rõ.',
  ),
];
