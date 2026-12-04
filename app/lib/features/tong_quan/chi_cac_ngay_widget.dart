// Tổng quan → "Chi tiêu các ngày": biểu đồ cột chồng chi từng ngày (ăn uống, mua sắm, khác)
// với đường trung bình; người dùng chọn ngày bắt đầu – kết thúc hoặc bấm nhanh tháng này / tháng trước.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/chi_tieu_ngay.dart';
import '../../core/dinh_dang.dart';
import '../../core/ngay.dart';
import '../../data/models.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../state/app_state.dart';
import '../../widgets/bieu_do.dart';
import '../../widgets/chung.dart';

const _mauAnUong = Color(0xFFE65100);
const _mauMuaSam = Color(0xFFAD1457);
const _mauKhac = Color(0xFF78909C);

/// Khoảng dài nhất (ngày) để cột còn đọc được.
const soNgayToiDa = 93;

class ChiCacNgayMuc extends StatefulWidget {
  const ChiCacNgayMuc({super.key});

  @override
  State<ChiCacNgayMuc> createState() => _ChiCacNgayMucState();
}

class _ChiCacNgayMucState extends State<ChiCacNgayMuc> {
  late DateTime _tu;
  late DateTime _den;
  bool _daRutNgan = false;

  @override
  void initState() {
    super.initState();
    _thangNay();
  }

  void _thangNay() {
    final h = homNay();
    _tu = dauThang(h);
    _den = h;
    _daRutNgan = false;
  }

  void _thangTruoc() {
    final dau = dauThang(congThang(dauThang(homNay()), -1));
    _tu = dau;
    _den = congNgay(congThang(dau, 1), -1);
    _daRutNgan = false;
  }

  /// Đặt khoảng mới: tự đổi chỗ nếu bắt đầu sau kết thúc, giới hạn [soNgayToiDa] ngày.
  void _datKhoang(DateTime tu, DateTime den) {
    if (tu.isAfter(den)) (tu, den) = (den, tu);
    _daRutNgan = soNgayGiua(tu, den) + 1 > soNgayToiDa;
    if (_daRutNgan) tu = congNgay(den, -(soNgayToiDa - 1));
    _tu = tu;
    _den = den;
  }

  Future<void> _chon(bool batDau) async {
    final d = await chonNgay(context, batDau ? _tu : _den);
    if (d == null || !mounted) return;
    setState(() => batDau ? _datKhoang(chiNgay(d), _den) : _datKhoang(_tu, chiNgay(d)));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    Set<int> theoBieuTuong(String b) =>
        {for (final d in s.danhMucs) if (d.huong == HuongTien.chi && d.bieuTuong == b && d.id != null) d.id!};
    final ngay = chiCacNgay(
      ds: s.giaoDichs,
      khoans: s.khoans,
      suKiens: s.suKiens,
      anUongIds: theoBieuTuong('an_uong'),
      muaSamIds: theoBieuTuong('mua_sam'),
      tu: _tu,
      den: _den,
    );
    final tong = ngay.fold<int>(0, (s, e) => s + e.$2.tong);
    final tb = ngay.isEmpty ? 0 : (tong / ngay.length).round();
    final caoNhat = ngay.isEmpty ? null : ngay.reduce((a, b) => b.$2.tong > a.$2.tong ? b : a);
    final h = homNay();
    final laThangNay = _tu == dauThang(h) && _den == h;
    final dauThangTruoc = dauThang(congThang(dauThang(h), -1));
    final laThangTruoc = _tu == dauThangTruoc && _den == congNgay(congThang(dauThangTruoc, 1), -1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TieuDeMuc(t.dayChartTitle),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              OutlinedButton.icon(
                icon: const Icon(Icons.event, size: 18),
                label: Text('${t.dayChartFrom} ${hienNgay(_tu)}'),
                onPressed: () => _chon(true),
              ),
              OutlinedButton.icon(
                icon: const Icon(Icons.event, size: 18),
                label: Text('${t.dayChartTo} ${hienNgay(_den)}'),
                onPressed: () => _chon(false),
              ),
              ChoiceChip(
                label: Text(t.dayChartThisMonth),
                selected: laThangNay,
                onSelected: (_) => setState(_thangNay),
              ),
              ChoiceChip(
                label: Text(t.dayChartLastMonth),
                selected: laThangTruoc,
                onSelected: (_) => setState(_thangTruoc),
              ),
            ],
          ),
        ),
        if (_daRutNgan)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: Text(
              t.dayChartRangeLimited(soNgayToiDa.toString()),
              style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.error),
            ),
          ),
        const SizedBox(height: 8),
        if (tong == 0)
          SizedBox(height: 60, child: Center(child: Text(t.dayChartNoData)))
        else ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 16, 0),
            child: BieuDoCotChong(
              phan: [
                PhanCot(t.dailyRowFood, _mauAnUong),
                PhanCot(t.dailyRowShopping, _mauMuaSam),
                PhanCot(t.dayChartOther, _mauKhac),
              ],
              giaTri: [
                for (final (_, c) in ngay) [c.anUong, c.muaSam, math.max(0, c.tong - c.anUong - c.muaSam)],
              ],
              nhan: [for (final (d, _) in ngay) '${d.day}'],
              nhanDai: [for (final (d, _) in ngay) '${tenThuNgan(d)} ${hienNgayNgan(d)}'],
              trungBinh: tb,
              nhanTrungBinh: t.dayChartAvgLine(tienGon(tb)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 16, top: 4),
            child: ChuThich([
              (t.dailyRowFood, _mauAnUong),
              (t.dailyRowShopping, _mauMuaSam),
              (t.dayChartOther, _mauKhac),
              (t.dayChartAvgLine(tienGon(tb)), Theme.of(context).colorScheme.primary),
            ]),
          ),
          if (caoNhat != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
              child: Text(
                t.dayChartSummary(
                  tien(tong),
                  ngay.length.toString(),
                  tienGon(caoNhat.$2.tong),
                  hienNgayNgan(caoNhat.$1),
                ),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
        ],
      ],
    );
  }
}
