// Danh sách giao dịch theo tháng, nhóm theo ngày, lọc theo loại.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/dinh_dang.dart';
import '../../core/ngay.dart';
import '../../core/thoi_gian.dart';
import '../../data/models.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../state/app_state.dart';
import '../../widgets/bieu_tuong.dart';
import '../../widgets/chung.dart';
import 'giao_dich_form.dart';

enum _Loc { tatCa, thu, chi, chuyen, ngoaiKeHoach, no }

extension on _Loc {
  String ten(AppLocalizations t) => switch (this) {
    _Loc.tatCa => t.filterAll,
    _Loc.thu => t.txnTypeIncome,
    _Loc.chi => t.txnTypeExpense,
    _Loc.chuyen => t.filterTransferAdjust,
    _Loc.ngoaiKeHoach => t.filterOutOfPlan,
    _Loc.no => t.filterDebt,
  };

  bool hop(GiaoDich g) => switch (this) {
    _Loc.tatCa => true,
    _Loc.thu => g.loai == LoaiGiaoDich.thu && g.vaiTroNo == null,
    _Loc.chi => g.loai == LoaiGiaoDich.chi && g.vaiTroNo == null,
    _Loc.chuyen => g.loai == LoaiGiaoDich.chuyen || g.loai == LoaiGiaoDich.dieuChinh,
    _Loc.ngoaiKeHoach => g.ngoaiKeHoach,
    _Loc.no => g.noId != null,
  };
}

class GiaoDichScreen extends StatefulWidget {
  const GiaoDichScreen({super.key});

  @override
  State<GiaoDichScreen> createState() => _GiaoDichScreenState();
}

class _GiaoDichScreenState extends State<GiaoDichScreen> {
  Ky _ky = Ky.hienTai(LoaiKy.thang);
  _Loc _loc = _Loc.tatCa;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    final ds = s.giaoDichs.where((g) => _ky.chua(g.ngay) && _loc.hop(g)).toList();
    final theoNgay = <DateTime, List<GiaoDich>>{};
    for (final g in ds) {
      (theoNgay[g.ngay] ??= []).add(g);
    }
    final cacNgay = theoNgay.keys.toList()..sort((a, b) => b.compareTo(a));

    return Scaffold(
      appBar: AppBar(title: Text(t.txnScreenTitle)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ChonKy(
              ky: _ky,
              cacLoai: const [LoaiKy.tuan, LoaiKy.thang, LoaiKy.nam],
              onChanged: (k) => setState(() => _ky = k),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final l in _Loc.values)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: FilterChip(
                      label: Text(l.ten(t)),
                      selected: _loc == l,
                      onSelected: (_) => setState(() => _loc = l),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: cacNgay.isEmpty
                ? TrangThaiTrong(icon: Icons.receipt_long, noiDung: t.txnEmptyState)
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 96),
                    itemCount: cacNgay.length,
                    itemBuilder: (c, i) {
                      final ngay = cacNgay[i];
                      final dsNgay = theoNgay[ngay]!;
                      var rong = 0;
                      for (final g in dsNgay) {
                        if (g.tinhThuChi) rong += g.loai == LoaiGiaoDich.thu ? g.soTien : -g.soTien;
                      }
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(
                            color: Theme.of(context).colorScheme.surfaceContainerHighest,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                            child: Row(
                              children: [
                                Expanded(child: Text('${tenThu(ngay)}, ${hienNgay(ngay)}')),
                                if (rong != 0) TextTien(rong, coDau: true, mau: rong > 0 ? mauThu : mauChi),
                              ],
                            ),
                          ),
                          for (final g in dsNgay) DongGiaoDich(g),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

/// Một dòng giao dịch (dùng ở danh sách, chi tiết ví, chi tiết nợ).
class DongGiaoDich extends StatelessWidget {
  final GiaoDich g;
  final bool hienNgayGd;
  const DongGiaoDich(this.g, {super.key, this.hienNgayGd = false});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.read<AppState>();
    final vi = s.vi(g.viId);
    final dm = s.danhMuc(g.danhMucId);
    late final String tieuDe;
    late final IconData icon;
    late final Color mau;
    late final int soHien;
    switch (g.loai) {
      case LoaiGiaoDich.thu:
      case LoaiGiaoDich.chi:
        final laThu = g.loai == LoaiGiaoDich.thu;
        soHien = laThu ? g.soTien : -g.soTien;
        if (g.vaiTroNo != null) {
          tieuDe =
              '${switch (g.vaiTroNo!) {
                VaiTroNo.giaiNgan => laThu ? t.txnTitleReceiveLoan : t.txnTitleLend,
                VaiTroNo.vayThem => laThu ? t.txnTitleBorrowMore : t.txnTitleLendMore,
                VaiTroNo.traNo => laThu ? t.txnTitleCollectDebt : t.txnTitleRepayDebt,
              }}: ${s.no(g.noId)?.ten ?? ''}';
          icon = Icons.handshake_outlined;
          mau = mauNo;
        } else {
          tieuDe = dm?.ten ?? (laThu ? t.txnTypeIncome : t.txnTypeExpense);
          icon = iconDanhMuc(dm);
          mau = laThu ? mauThu : mauChi;
        }
      case LoaiGiaoDich.chuyen:
        tieuDe = '${vi?.ten ?? '?'} → ${s.vi(g.viDichId)?.ten ?? '?'}';
        icon = Icons.swap_horiz;
        mau = mauChuyen;
        soHien = g.soTien;
      case LoaiGiaoDich.dieuChinh:
        tieuDe = t.txnTitleAdjustBalance;
        icon = Icons.tune;
        mau = g.soTien >= 0 ? mauThu : mauChi;
        soHien = g.soTien;
    }
    final phu = [
      if (hienNgayGd) hienNgay(g.ngay),
      if (g.loai != LoaiGiaoDich.chuyen) vi?.ten ?? '',
      if (g.phi > 0) t.txnFeeSuffix(tien(g.phi)),
      if (g.ngoaiKeHoach) t.txnOutOfPlanTag,
      if (g.suKienId != null) s.suKien(g.suKienId)?.ten ?? '',
      if (g.ghiChu.isNotEmpty) g.ghiChu,
    ].where((x) => x.isNotEmpty).join(' · ');

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: (dm != null ? Color(dm.mau) : mau).withValues(alpha: 0.15),
        child: Icon(icon, color: dm != null ? Color(dm.mau) : mau, size: 20),
      ),
      title: Text(tieuDe, overflow: TextOverflow.ellipsis),
      subtitle: phu.isEmpty ? null : Text(phu, maxLines: 2, overflow: TextOverflow.ellipsis),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Tooltip(
            message: g.hoanTat ? t.txnDoneTooltip : t.txnNotDoneTooltip,
            child: Checkbox(
              value: g.hoanTat,
              visualDensity: VisualDensity.compact,
              onChanged: (v) {
                if (v != null) s.luuGiaoDich(g.copyWith(hoanTat: v));
              },
            ),
          ),
          if (g.ngoaiKeHoach) const Icon(Icons.bolt, size: 16, color: Colors.orange),
          TextTien(soHien, coDau: g.loai != LoaiGiaoDich.chuyen, mau: mau),
        ],
      ),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => GiaoDichForm(sua: g))),
    );
  }
}
