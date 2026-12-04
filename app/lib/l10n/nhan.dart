// Nhãn hiển thị đã dịch cho các enum trong data/models.dart và core/thoi_gian.dart.
// Đặt riêng ở đây (thay vì sửa models.dart / core) để không đụng vào dữ liệu/field cốt lõi —
// chỉ ánh xạ enum -> chuỗi hiển thị theo ngôn ngữ hiện tại.

import 'package:flutter/material.dart';

import '../core/mo_phong.dart';
import '../core/thoi_gian.dart';
import '../data/models.dart';
import 'gen/app_localizations.dart';

String tenHuongTien(BuildContext context, HuongTien h) {
  final t = AppLocalizations.of(context);
  return h == HuongTien.thu ? t.txnTypeIncome : t.txnTypeExpense;
}

String tenLoaiGiaoDich(BuildContext context, LoaiGiaoDich l) {
  final t = AppLocalizations.of(context);
  return switch (l) {
    LoaiGiaoDich.thu => t.txnTypeIncome,
    LoaiGiaoDich.chi => t.txnTypeExpense,
    LoaiGiaoDich.chuyen => t.txnTypeTransfer,
    LoaiGiaoDich.dieuChinh => t.txnTypeAdjust,
  };
}

String tenLoaiVi(BuildContext context, LoaiVi l) {
  final t = AppLocalizations.of(context);
  return switch (l) {
    LoaiVi.tienMat => t.walletTypeCash,
    LoaiVi.taiKhoan => t.walletTypeAccount,
    LoaiVi.theTinDung => t.walletTypeCard,
    LoaiVi.viDienTu => t.walletTypeEwallet,
  };
}

String tenLoaiNo(BuildContext context, LoaiNo l) {
  final t = AppLocalizations.of(context);
  return l == LoaiNo.diVay ? t.debtTypeOweFull : t.debtTypeOwedFull;
}

String tenChuKy(BuildContext context, ChuKy c) {
  final t = AppLocalizations.of(context);
  return switch (c) {
    ChuKy.ngay => t.cycleDaily,
    ChuKy.tuan => t.cycleWeekly,
    ChuKy.thang => t.cycleMonthly,
    ChuKy.quy => t.cycleQuarterly,
    ChuKy.nam => t.cycleYearly,
    ChuKy.motLan => t.cycleOnce,
  };
}

String tenLoaiSuKien(BuildContext context, LoaiSuKien l) {
  final t = AppLocalizations.of(context);
  return switch (l) {
    LoaiSuKien.sinhNhat => t.eventTypeBirthday,
    LoaiSuKien.damGio => t.eventTypeMemorial,
    LoaiSuKien.cuoiHoi => t.eventTypeWedding,
    LoaiSuKien.leTet => t.eventTypeHoliday,
    LoaiSuKien.kyNiem => t.eventTypeAnniversary,
    LoaiSuKien.khac => t.otherCategory,
  };
}

String tenKieuLich(BuildContext context, KieuLich k) {
  final t = AppLocalizations.of(context);
  return k == KieuLich.duong ? t.calendarSolar : t.calendarLunar;
}

String tenLoaiTaiSan(BuildContext context, LoaiTaiSan l) {
  final t = AppLocalizations.of(context);
  return switch (l) {
    LoaiTaiSan.vang => t.assetTypeGold,
    LoaiTaiSan.usd => t.assetTypeUsd,
    LoaiTaiSan.datDai => t.assetTypeLand,
    LoaiTaiSan.chungKhoan => t.assetTypeStock,
    LoaiTaiSan.tienMat => t.assetTypeCash,
  };
}

String tenLoaiKy(BuildContext context, LoaiKy l) {
  final t = AppLocalizations.of(context);
  return switch (l) {
    LoaiKy.ngay => t.periodDay,
    LoaiKy.tuan => t.periodWeek,
    LoaiKy.thang => t.periodMonth,
    LoaiKy.quy => t.periodQuarter,
    LoaiKy.nam => t.periodYear,
  };
}

String tenChienLuoc(BuildContext context, ChienLuoc c) {
  final t = AppLocalizations.of(context);
  return c == ChienLuoc.laiCaoTruoc ? t.strategyInterestFirst : t.strategySmallDebtFirst;
}
