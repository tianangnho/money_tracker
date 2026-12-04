// Dữ liệu có sẵn khi mở app lần đầu: danh mục, ví, bộ sự kiện lễ Tết mẫu.

import 'models.dart';

const danhMucMacDinh = <DanhMuc>[
  // Thu
  DanhMuc(ten: 'Lương', huong: HuongTien.thu, bieuTuong: 'luong', mau: 0xFF2E7D32),
  DanhMuc(ten: 'Thưởng', huong: HuongTien.thu, bieuTuong: 'thuong', mau: 0xFF00897B),
  DanhMuc(ten: 'Lì xì nhận', huong: HuongTien.thu, bieuTuong: 'li_xi', mau: 0xFFD81B60),
  DanhMuc(ten: 'Làm thêm', huong: HuongTien.thu, bieuTuong: 'lam_them', mau: 0xFF5E35B1),
  DanhMuc(ten: 'Tiền lãi', huong: HuongTien.thu, bieuTuong: 'lai', mau: 0xFF1E88E5),
  DanhMuc(ten: 'Thu khác', huong: HuongTien.thu, bieuTuong: 'khac', mau: 0xFF757575),
  // Chi
  DanhMuc(ten: 'Ăn uống', huong: HuongTien.chi, bieuTuong: 'an_uong', mau: 0xFFE65100),
  DanhMuc(ten: 'Đi lại', huong: HuongTien.chi, bieuTuong: 'di_lai', mau: 0xFF1565C0),
  DanhMuc(ten: 'Nhà cửa', huong: HuongTien.chi, bieuTuong: 'nha_cua', mau: 0xFF6D4C41),
  DanhMuc(ten: 'Điện nước, mạng', huong: HuongTien.chi, bieuTuong: 'dien_nuoc', mau: 0xFF00838F),
  DanhMuc(ten: 'Mua sắm', huong: HuongTien.chi, bieuTuong: 'mua_sam', mau: 0xFFAD1457),
  DanhMuc(ten: 'Sức khoẻ', huong: HuongTien.chi, bieuTuong: 'suc_khoe', mau: 0xFFC62828),
  DanhMuc(ten: 'Giáo dục', huong: HuongTien.chi, bieuTuong: 'giao_duc', mau: 0xFF283593),
  DanhMuc(ten: 'Ngoại giao, hiếu hỉ', huong: HuongTien.chi, bieuTuong: 'ngoai_giao', mau: 0xFF8E24AA),
  DanhMuc(ten: 'Lì xì Tết', huong: HuongTien.chi, bieuTuong: 'li_xi', mau: 0xFFD32F2F),
  DanhMuc(ten: 'Giải trí', huong: HuongTien.chi, bieuTuong: 'giai_tri', mau: 0xFF7CB342),
  DanhMuc(ten: 'Bảo hiểm', huong: HuongTien.chi, bieuTuong: 'bao_hiem', mau: 0xFF455A64),
  DanhMuc(ten: 'Lãi & phí', huong: HuongTien.chi, bieuTuong: 'lai', mau: 0xFF4E342E),
  DanhMuc(ten: 'Chi khác', huong: HuongTien.chi, bieuTuong: 'khac', mau: 0xFF757575),
];

const viMacDinh = <Vi>[
  Vi(ten: 'Tiền mặt', loai: LoaiVi.tienMat),
  Vi(ten: 'Tài khoản ngân hàng', loai: LoaiVi.taiKhoan),
];

/// Bộ lễ Tết mẫu (người dùng bấm "Thêm lễ Tết mẫu"). Số tiền để 0, tự sửa sau.
const suKienMau = <SuKien>[
  SuKien(ten: 'Tết Dương lịch', loai: LoaiSuKien.leTet, ngay: 1, thang: 1),
  SuKien(ten: 'Ông Công ông Táo', loai: LoaiSuKien.leTet, kieuLich: KieuLich.am, ngay: 23, thang: 12),
  SuKien(ten: 'Tết Nguyên Đán (lì xì)', loai: LoaiSuKien.leTet, kieuLich: KieuLich.am, ngay: 1, thang: 1),
  SuKien(ten: 'Ngày Quốc tế Phụ nữ 8/3', loai: LoaiSuKien.leTet, ngay: 8, thang: 3),
  SuKien(ten: 'Giỗ Tổ Hùng Vương', loai: LoaiSuKien.leTet, kieuLich: KieuLich.am, ngay: 10, thang: 3),
  SuKien(ten: 'Lễ Vu Lan', loai: LoaiSuKien.leTet, kieuLich: KieuLich.am, ngay: 15, thang: 7),
  SuKien(ten: 'Tết Trung thu', loai: LoaiSuKien.leTet, kieuLich: KieuLich.am, ngay: 15, thang: 8),
  SuKien(ten: 'Ngày Phụ nữ Việt Nam 20/10', loai: LoaiSuKien.leTet, ngay: 20, thang: 10),
  SuKien(ten: 'Ngày Nhà giáo 20/11', loai: LoaiSuKien.leTet, ngay: 20, thang: 11),
  SuKien(ten: 'Giáng sinh', loai: LoaiSuKien.leTet, ngay: 24, thang: 12),
];
