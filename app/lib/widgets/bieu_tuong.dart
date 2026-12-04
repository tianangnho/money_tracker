// Biểu tượng cho danh mục và ví. Dùng bảng hằng (const) để Flutter còn "tree-shake" font icon khi build APK.

import 'package:flutter/material.dart';

import '../data/models.dart';

const bieuTuongDanhMuc = <String, IconData>{
  'luong': Icons.payments,
  'thuong': Icons.card_giftcard,
  'li_xi': Icons.redeem,
  'lam_them': Icons.work_outline,
  'lai': Icons.percent,
  'an_uong': Icons.restaurant,
  'di_lai': Icons.directions_car,
  'nha_cua': Icons.home,
  'dien_nuoc': Icons.bolt,
  'mua_sam': Icons.shopping_bag,
  'suc_khoe': Icons.medical_services,
  'giao_duc': Icons.school,
  'ngoai_giao': Icons.diversity_3,
  'giai_tri': Icons.sports_esports,
  'bao_hiem': Icons.health_and_safety,
  'con_cai': Icons.child_care,
  'thu_cung': Icons.pets,
  'du_lich': Icons.flight,
  'dien_thoai': Icons.smartphone,
  'cafe': Icons.local_cafe,
  'khac': Icons.category,
};

const mauGoiY = <int>[
  0xFFE65100,
  0xFF1565C0,
  0xFF2E7D32,
  0xFFAD1457,
  0xFF6D4C41,
  0xFF00838F,
  0xFF8E24AA,
  0xFFC62828,
  0xFF283593,
  0xFF7CB342,
  0xFF455A64,
  0xFF757575,
];

IconData iconDanhMuc(DanhMuc? d) => bieuTuongDanhMuc[d?.bieuTuong] ?? Icons.category;

IconData iconVi(LoaiVi loai) => switch (loai) {
  LoaiVi.tienMat => Icons.payments_outlined,
  LoaiVi.taiKhoan => Icons.account_balance,
  LoaiVi.theTinDung => Icons.credit_card,
  LoaiVi.viDienTu => Icons.account_balance_wallet,
};

IconData iconSuKien(LoaiSuKien loai) => switch (loai) {
  LoaiSuKien.sinhNhat => Icons.cake,
  LoaiSuKien.damGio => Icons.local_florist,
  LoaiSuKien.cuoiHoi => Icons.favorite,
  LoaiSuKien.leTet => Icons.celebration,
  LoaiSuKien.kyNiem => Icons.event,
  LoaiSuKien.khac => Icons.event_note,
};

// Màu có nghĩa cố định trong toàn app.
const mauThu = Color(0xFF2E7D32);
const mauChi = Color(0xFFC62828);
const mauNo = Color(0xFF6A1B9A);
const mauChuyen = Color(0xFF1565C0);
