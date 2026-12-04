// Tổng quan → "Chi tiêu mỗi ngày": hôm nay so với trung bình tuần/tháng (tổng, ăn uống, mua sắm, ngoại lệ),
// mặt vui/buồn cho 7 ngày gần đây, và mức nên tiêu mỗi ngày cho phần còn lại của tháng.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/chi_tieu_ngay.dart';
import '../../core/dinh_dang.dart';
import '../../core/ngay.dart';
import '../../data/models.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../state/app_state.dart';
import '../../widgets/bieu_tuong.dart';
import '../../widgets/chung.dart';

/// Biểu tượng mặt: buồn khi cao hơn trung bình, vui khi thấp hơn.
class MatSoVoi extends StatelessWidget {
  final SoVoiTrungBinh soVoi;
  final String tooltip;
  final double size;
  const MatSoVoi(this.soVoi, this.tooltip, {super.key, this.size = 18});

  @override
  Widget build(BuildContext context) {
    final (icon, mau) = switch (soVoi) {
      SoVoiTrungBinh.tren => (Icons.sentiment_very_dissatisfied, mauChi),
      SoVoiTrungBinh.duoi => (Icons.sentiment_satisfied_alt, mauThu),
      SoVoiTrungBinh.bang => (Icons.sentiment_neutral, Theme.of(context).colorScheme.outline),
    };
    return Tooltip(
      message: tooltip,
      child: Icon(icon, size: size, color: mau),
    );
  }
}

String _moTa(AppLocalizations t, SoVoiTrungBinh sv, String kyTen, int tb) => switch (sv) {
  SoVoiTrungBinh.tren => t.dailyAboveAvg(kyTen, tienGon(tb)),
  SoVoiTrungBinh.duoi => t.dailyBelowAvg(kyTen, tienGon(tb)),
  SoVoiTrungBinh.bang => t.dailyEqualAvg(kyTen, tienGon(tb)),
};

class ChiTieuMoiNgayMuc extends StatelessWidget {
  const ChiTieuMoiNgayMuc({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    final h = homNay();
    Set<int> theoBieuTuong(String b) =>
        {for (final d in s.danhMucs) if (d.huong == HuongTien.chi && d.bieuTuong == b && d.id != null) d.id!};
    final ngay = chiTieuCacNgay(
      ds: s.giaoDichs,
      khoans: s.khoans,
      suKiens: s.suKiens,
      anUongIds: theoBieuTuong('an_uong'),
      muaSamIds: theoBieuTuong('mua_sam'),
      homNay: h,
    );
    final muc = mucTieuMoiNgay(ds: s.giaoDichs, khoans: s.khoans, suKiens: s.suKiens, homNay: h);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TieuDeMuc(t.dailySpendingTitle),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: _BangHomNay(ngay.first),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: _MucNenTieu(muc),
        ),
        ExpansionTile(
          title: Text(t.dailyRecentDays),
          childrenPadding: const EdgeInsets.only(bottom: 8),
          children: [
            for (final n in ngay) _DongNgay(n),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: Text(t.dailyNote, style: Theme.of(context).textTheme.bodySmall),
            ),
          ],
        ),
      ],
    );
  }
}

/// Bảng hôm nay: mỗi dòng một khoản, so với trung bình/ngày của tuần và tháng.
class _BangHomNay extends StatelessWidget {
  final ChiTieuNgay n;
  const _BangHomNay(this.n);

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final nho = Theme.of(context).textTheme.bodySmall;
    final dong = <(String, int, int, int)>[
      (t.dailyRowTotal, n.chi.tong, n.tbTuan.tong, n.tbThang.tong),
      (t.dailyRowFood, n.chi.anUong, n.tbTuan.anUong, n.tbThang.anUong),
      (t.dailyRowShopping, n.chi.muaSam, n.tbTuan.muaSam, n.tbThang.muaSam),
      (t.dailyRowUnplanned, n.chi.ngoaiLe, n.tbTuan.ngoaiLe, n.tbThang.ngoaiLe),
    ];

    Widget oTb(int homNay, int tb, String kyTen) {
      final sv = soVoi(homNay, tb);
      return Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(tienGon(tb)),
            ),
          ),
          const SizedBox(width: 4),
          MatSoVoi(sv, _moTa(t, sv, kyTen, tb)),
        ],
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: Table(
          columnWidths: const {0: FlexColumnWidth(1.3), 1: FlexColumnWidth(), 2: FlexColumnWidth(), 3: FlexColumnWidth()},
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          children: [
            TableRow(
              children: [
                const SizedBox.shrink(),
                Text(t.dailyColToday, style: nho, textAlign: TextAlign.end),
                Text(t.dailyColWeekAvg, style: nho, textAlign: TextAlign.end),
                Text(t.dailyColMonthAvg, style: nho, textAlign: TextAlign.end),
              ],
            ),
            for (final (i, (nhan, homNay, tbTuan, tbThang)) in dong.indexed)
              TableRow(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(nhan, style: i == 0 ? const TextStyle(fontWeight: FontWeight.bold) : null),
                  ),
                  Text(
                    tienGon(homNay),
                    textAlign: TextAlign.end,
                    style: TextStyle(fontWeight: FontWeight.bold, color: homNay > 0 ? mauChi : null),
                  ),
                  oTb(homNay, tbTuan, t.dailyPeriodWeek),
                  oTb(homNay, tbThang, t.dailyPeriodMonth),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// (Còn lại tháng này − dự chi chưa chi) ÷ số ngày còn lại.
class _MucNenTieu extends StatelessWidget {
  final MucTieuMoiNgay m;
  const _MucNenTieu(this.m);

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final thieu = m.duocTieu < 0;
    Widget dong(String nhan, String giaTri, {Color? mau, bool dam = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(child: Text(nhan)),
          Text(giaTri, style: TextStyle(color: mau, fontWeight: dam ? FontWeight.bold : null)),
        ],
      ),
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(t.allowanceTitle, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 6),
            dong(t.allowanceLeftThisMonth, tien(m.conLai)),
            dong(t.allowancePlannedUnspent, '− ${tien(m.duChiChuaChi)}'),
            const Divider(height: 10),
            dong(t.allowanceFreeToSpend, tien(m.duocTieu), mau: thieu ? mauChi : mauThu, dam: true),
            const SizedBox(height: 6),
            Text(
              thieu ? t.allowanceOver(tien(-m.duocTieu)) : t.allowancePerDay(tien(m.moiNgay), m.soNgayConLai.toString()),
              style: TextStyle(fontWeight: FontWeight.bold, color: thieu ? mauChi : null),
            ),
          ],
        ),
      ),
    );
  }
}

/// Một ngày trong 7 ngày gần đây: số chi + mặt so với trung bình tuần và tháng.
class _DongNgay extends StatelessWidget {
  final ChiTieuNgay n;
  const _DongNgay(this.n);

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final nho = Theme.of(context).textTheme.bodySmall;
    return ListTile(
      dense: true,
      title: Text('${tenThuNgan(n.ngay)} ${hienNgayNgan(n.ngay)}  ·  ${tienGon(n.chi.tong)}'),
      subtitle: Text(t.dailyDayDetail(tienGon(n.chi.anUong), tienGon(n.chi.muaSam), tienGon(n.chi.ngoaiLe))),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(t.dailyWeekShort, style: nho),
          MatSoVoi(n.soVoiTuan, _moTa(t, n.soVoiTuan, t.dailyPeriodWeek, n.tbTuan.tong), size: 22),
          const SizedBox(width: 8),
          Text(t.dailyMonthShort, style: nho),
          MatSoVoi(n.soVoiThang, _moTa(t, n.soVoiThang, t.dailyPeriodMonth, n.tbThang.tong), size: 22),
        ],
      ),
    );
  }
}
