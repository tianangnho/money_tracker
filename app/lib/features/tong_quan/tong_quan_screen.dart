import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/dinh_dang.dart';
import '../../core/lan_phat_sinh.dart';
import '../../core/ngay.dart';
import '../../core/thoi_gian.dart';
import '../../core/thong_ke.dart';
import '../../data/models.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../l10n/nhan.dart';
import '../../state/app_state.dart';
import '../../widgets/bieu_do.dart';
import '../../widgets/bieu_tuong.dart';
import '../../widgets/chung.dart';
import '../cai_dat/cai_dat_screen.dart';
import '../cai_dat/tro_giup_screen.dart';
import '../no/no_screen.dart';
import '../vi/vi_screen.dart';
import 'chi_cac_ngay_widget.dart';
import 'chi_tieu_ngay_widget.dart';
import 'muc_tieu_widget.dart';
import 'so_sanh_ky_widget.dart';

class TongQuanScreen extends StatefulWidget {
  const TongQuanScreen({super.key});

  @override
  State<TongQuanScreen> createState() => _TongQuanScreenState();
}

class _TongQuanScreenState extends State<TongQuanScreen> {
  Ky _ky = Ky.hienTai(LoaiKy.thang);

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    final thuChi = tongThuChi(s.giaoDichs, _ky.dau, _ky.sau);
    final kyTruoc = _ky.truoc;
    final thuChiTruoc = tongThuChi(s.giaoDichs, kyTruoc.dau, kyTruoc.sau);

    return Scaffold(
      appBar: AppBar(
        title: Text(t.overviewTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            tooltip: t.helpTitle,
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TroGiupScreen())),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: t.settingsTitle,
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CaiDatScreen())),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 96),
        children: [
          const MucTieuMuc(),
          const _CacVi(),
          const ChiTieuMoiNgayMuc(),
          const ChiCacNgayMuc(),
          const SoSanhKyMuc(),

          // ---------------- Chọn kỳ + tổng thu chi
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: ChonKy(ky: _ky, onChanged: (k) => setState(() => _ky = k)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(child: _oTong(context, t.txnTypeIncome, thuChi.thu, mauThu, thuChiTruoc.thu)),
                Expanded(child: _oTong(context, t.txnTypeExpense, thuChi.chi, mauChi, thuChiTruoc.chi)),
                Expanded(
                  child: _oTong(context, t.rowRemaining, thuChi.conLai, thuChi.conLai >= 0 ? mauThu : mauChi, null),
                ),
              ],
            ),
          ),
          if (_ky.loai != LoaiKy.ngay) ...[
            TieuDeMuc(t.incomeExpenseChartTitle),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 16, 0),
              child: BieuDoThuChi(
                duLieu: thuChiTheoKyCon(s.giaoDichs, _ky),
                nhan: [for (final k in _ky.cacKyCon) k.nhanNgan],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 16, top: 4),
              child: ChuThich([(t.txnTypeIncome, mauThu), (t.txnTypeExpense, mauChi)]),
            ),
          ],
          TieuDeMuc(t.byCategoryTitle),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: BieuDoTron(nhanGiua: t.totalExpenseLabel, lat: _latChi(context, s)),
          ),
          _SapToi(),
        ],
      ),
    );
  }

  List<LatBieuDo> _latChi(BuildContext context, AppState s) {
    final t = AppLocalizations.of(context);
    final m = theoDanhMuc(s.giaoDichs, _ky.dau, _ky.sau, HuongTien.chi);
    return [
      for (final e in gopKhac(m))
        if (e.key == -1)
          LatBieuDo(t.otherCategory, e.value, const Color(0xFF9E9E9E))
        else if (e.key == null)
          LatBieuDo(t.transferFeeCategory, e.value, const Color(0xFF78909C), icon: Icons.swap_horiz)
        else
          LatBieuDo(
            s.danhMuc(e.key)?.ten ?? '?',
            e.value,
            Color(s.danhMuc(e.key)?.mau ?? 0xFF9E9E9E),
            icon: iconDanhMuc(s.danhMuc(e.key)),
          ),
    ];
  }

  Widget _oTong(BuildContext context, String nhan, int tien, Color mau, int? truoc) {
    final t = AppLocalizations.of(context);
    String? soSanh;
    if (truoc != null && truoc > 0) {
      final p = (tien - truoc) / truoc;
      soSanh = t.vsPreviousPeriod(p >= 0 ? '▲' : '▼', phanTram(p.abs()));
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(nhan),
            Text(
              tienGon(tien),
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: mau),
            ),
            if (soSanh != null) Text(soSanh, style: const TextStyle(fontSize: 10)),
          ],
        ),
      ),
    );
  }
}

/// Sự kiện, hạn nợ, hạn trả thẻ trong 30 ngày tới.
class _SapToi extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    final h = homNay();
    final den = congNgay(h, 31);
    final suKien = phatSinhSuKien(s.suKiens, h, den);
    final noDenHan = s.nos.where((n) => !n.tatToan && n.hanTra != null && n.hanTra!.isBefore(den)).toList()
      ..sort((a, b) => a.hanTra!.compareTo(b.hanTra!));
    final theDenHan = <(Vi, DateTime)>[];
    for (final v in s.viDangDung.where((v) => v.loai.laThe && v.ngayHanThanhToan != null && s.soDu(v.id!) < 0)) {
      var d = DateTime(h.year, h.month, v.ngayHanThanhToan!.clamp(1, soNgayTrongThang(h.year, h.month)));
      if (d.isBefore(h)) d = congThang(d, 1, ngayGoc: v.ngayHanThanhToan);
      if (d.isBefore(den)) theDenHan.add((v, d));
    }
    if (suKien.isEmpty && noDenHan.isEmpty && theDenHan.isEmpty) return const SizedBox.shrink();
    final tongSuKien = suKien.where((p) => p.huong == HuongTien.chi).fold<int>(0, (t, p) => t + p.soTien);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TieuDeMuc(
          t.upcoming30DaysTitle,
          trailing: tongSuKien > 0 ? Text('${t.eventsApprox(tienGon(tongSuKien))}  ') : null,
        ),
        for (final n in noDenHan)
          ListTile(
            leading: Icon(Icons.warning_amber, color: n.hanTra!.isBefore(h) ? mauChi : Colors.orange),
            title: Text(t.dueRepayment(n.ten)),
            subtitle: Text('${hienNgay(n.hanTra!)}${n.hanTra!.isBefore(h) ? t.overdueTag : ''}'),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => NoChiTiet(noId: n.id!))),
          ),
        for (final (v, d) in theDenHan)
          ListTile(
            leading: const Icon(Icons.credit_card, color: mauNo),
            title: Text(t.cardPaymentDue(v.ten)),
            subtitle: Text(hienNgay(d)),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ViChiTiet(viId: v.id!))),
          ),
        for (final p in suKien)
          ListTile(
            leading: Icon(iconSuKien(s.suKien(p.suKienId)?.loai ?? LoaiSuKien.khac)),
            title: Text('${p.ten}${p.lanThu != null && p.lanThu! > 0 ? t.occurrenceIndex(p.lanThu.toString()) : ''}'),
            subtitle: Text(
              '${tenThuNgan(p.ngay)} ${hienNgay(p.ngay)}${p.ngayAm != null ? '  (${p.ngayAm!.ngan})' : ''}',
            ),
            trailing: p.soTien > 0 ? Text(tienGon(p.soTien)) : null,
          ),
      ],
    );
  }
}

/// Hàng thẻ ví (tiền mặt, tài khoản ngân hàng, thẻ tín dụng, ví điện tử...) cuộn ngang, kèm thẻ "Thêm ví".
class _CacVi extends StatelessWidget {
  const _CacVi();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    final ds = s.viDangDung;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TieuDeMuc(
          t.walletScreenTitle,
          trailing: TextButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ViListScreen())),
            child: Text(t.viewAllButton),
          ),
        ),
        SizedBox(
          height: 124,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              for (final v in ds) _theVi(context, v, s.soDu(v.id!)),
              SizedBox(
                width: 112,
                child: Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ViForm())),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.add_circle_outline, size: 32),
                        const SizedBox(height: 6),
                        Text(t.addWalletTooltip, textAlign: TextAlign.center),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _theVi(BuildContext context, Vi v, int soDu) {
    final mau = v.loai.laThe ? mauNo : (soDu < 0 ? mauChi : null);
    return SizedBox(
      width: 168,
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ViChiTiet(viId: v.id!))),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(iconVi(v.loai), size: 20, color: mau),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        tenLoaiVi(context, v.loai),
                        style: Theme.of(context).textTheme.bodySmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(v.ten, maxLines: 1, overflow: TextOverflow.ellipsis),
                const Spacer(),
                // Thẻ tín dụng hiện dư nợ (số dương, màu nợ) giống màn hình danh sách ví.
                TextTien(
                  v.loai.laThe ? -soDu : soDu,
                  mau: mau,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
