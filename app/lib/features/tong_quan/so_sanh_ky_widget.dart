// Tổng quan → "So sánh các tuần / tháng": biểu đồ cột thu – chi, biểu đồ đường chi theo nhóm
// (tổng, ăn uống, mua sắm, ngoại lệ) và danh sách từng kỳ với % thay đổi so kỳ trước.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/chi_tieu_ngay.dart';
import '../../core/dinh_dang.dart';
import '../../core/ngay.dart';
import '../../core/thoi_gian.dart';
import '../../core/thong_ke.dart';
import '../../data/models.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../state/app_state.dart';
import '../../widgets/bieu_do.dart';
import '../../widgets/bieu_tuong.dart';
import '../../widgets/chung.dart';

const _mauAnUong = Color(0xFFE65100);
const _mauMuaSam = Color(0xFFAD1457);

class SoSanhKyMuc extends StatefulWidget {
  const SoSanhKyMuc({super.key});

  @override
  State<SoSanhKyMuc> createState() => _SoSanhKyMucState();
}

class _SoSanhKyMucState extends State<SoSanhKyMuc> {
  LoaiKy _loai = LoaiKy.tuan;

  /// Khoảng ngày đang xem, nhớ riêng cho tuần và tháng.
  final _khoang = <LoaiKy, (DateTime, DateTime)>{};
  bool _daRutNgan = false;
  static const _soKyMacDinh = {LoaiKy.tuan: 8, LoaiKy.thang: 12};
  static const _soKyToiDa = {LoaiKy.tuan: 52, LoaiKy.thang: 36};

  /// Ngày đầu của kỳ thứ [soKy] tính lùi từ kỳ chứa [d] (kỳ chứa [d] là kỳ thứ 1).
  DateTime _lui(DateTime d, int soKy) => _loai == LoaiKy.tuan
      ? congNgay(Ky.chua(LoaiKy.tuan, d).dau, -7 * (soKy - 1))
      : congThang(dauThang(d), -(soKy - 1));

  (DateTime, DateTime) _macDinh() => (_lui(homNay(), _soKyMacDinh[_loai]!), homNay());

  (DateTime, DateTime) get _tuDen => _khoang[_loai] ??= _macDinh();

  int _soKy(DateTime tu, DateTime den) => _loai == LoaiKy.tuan
      ? soNgayGiua(Ky.chua(LoaiKy.tuan, tu).dau, Ky.chua(LoaiKy.tuan, den).dau) ~/ 7 + 1
      : soThangGiua(tu, den) + 1;

  /// Đặt khoảng mới: tự đổi chỗ nếu bắt đầu sau kết thúc, giới hạn số kỳ để biểu đồ còn đọc được.
  void _datKhoang(DateTime tu, DateTime den) {
    if (tu.isAfter(den)) (tu, den) = (den, tu);
    final toiDa = _soKyToiDa[_loai]!;
    _daRutNgan = _soKy(tu, den) > toiDa;
    if (_daRutNgan) tu = _lui(den, toiDa);
    _khoang[_loai] = (tu, den);
  }

  Future<void> _chon(bool batDau) async {
    final (tu, den) = _tuDen;
    final d = await chonNgay(context, batDau ? tu : den);
    if (d == null || !mounted) return;
    setState(() => batDau ? _datKhoang(chiNgay(d), den) : _datKhoang(tu, chiNgay(d)));
  }

  String _nhanNgan(Ky k) => _loai == LoaiKy.tuan ? hienNgayNgan(k.dau) : '${k.dau.month}/${k.dau.year % 100}';

  String _nhanDai(Ky k) =>
      _loai == LoaiKy.tuan ? '${hienNgayNgan(k.dau)} – ${hienNgayNgan(k.cuoi)}' : hienThang(k.dau);

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    Set<int> theoBieuTuong(String b) =>
        {for (final d in s.danhMucs) if (d.huong == HuongTien.chi && d.bieuTuong == b && d.id != null) d.id!};
    final ky = soSanhCacKy(
      ds: s.giaoDichs,
      khoans: s.khoans,
      suKiens: s.suKiens,
      anUongIds: theoBieuTuong('an_uong'),
      muaSamIds: theoBieuTuong('mua_sam'),
      loai: _loai,
      tu: _tuDen.$1,
      den: _tuDen.$2,
      homNay: homNay(),
    );
    final laMacDinh = _tuDen == _macDinh();
    final nhom = [
      (t.dailyRowTotal, mauChi, (ThongKeKy k) => k.chi.tong),
      (t.dailyRowFood, _mauAnUong, (ThongKeKy k) => k.chi.anUong),
      (t.dailyRowShopping, _mauMuaSam, (ThongKeKy k) => k.chi.muaSam),
      (t.dailyRowUnplanned, mauNo, (ThongKeKy k) => k.chi.ngoaiLe),
    ];
    final nho = Theme.of(context).textTheme.bodySmall;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TieuDeMuc(t.compareTitle),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SegmentedButton<LoaiKy>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: LoaiKy.tuan, label: Text(t.periodWeek)),
              ButtonSegment(value: LoaiKy.thang, label: Text(t.periodMonth)),
            ],
            selected: {_loai},
            onSelectionChanged: (v) => setState(() {
              _loai = v.first;
              _daRutNgan = false;
            }),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              OutlinedButton.icon(
                icon: const Icon(Icons.event, size: 18),
                label: Text('${t.dayChartFrom} ${hienNgay(_tuDen.$1)}'),
                onPressed: () => _chon(true),
              ),
              OutlinedButton.icon(
                icon: const Icon(Icons.event, size: 18),
                label: Text('${t.dayChartTo} ${hienNgay(_tuDen.$2)}'),
                onPressed: () => _chon(false),
              ),
              ChoiceChip(
                label: Text(_nhanSoKy(t, _soKyMacDinh[_loai]!)),
                selected: laMacDinh,
                onSelected: (_) => setState(() {
                  _khoang[_loai] = _macDinh();
                  _daRutNgan = false;
                }),
              ),
            ],
          ),
        ),
        if (_daRutNgan)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: Text(
              _loai == LoaiKy.tuan
                  ? t.compareRangeLimitedWeeks(_soKyToiDa[_loai].toString())
                  : t.compareRangeLimitedMonths(_soKyToiDa[_loai].toString()),
              style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.error),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Text(t.compareColumnTitle, style: Theme.of(context).textTheme.titleSmall),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 16, 0),
          child: BieuDoThuChi(
            duLieu: [for (final k in ky) TongThuChi(k.thu, k.chi.tong)],
            nhan: [for (final k in ky) _nhanNgan(k.ky)],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 16, top: 4),
          child: ChuThich([(t.txnTypeIncome, mauThu), (t.txnTypeExpense, mauChi)]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Text(t.compareLineTitle, style: Theme.of(context).textTheme.titleSmall),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 16, 0),
          child: BieuDoDuong(
            chieuCao: 200,
            duong: [
              for (final (i, (ten, mau, lay)) in nhom.indexed)
                DuongBieuDo(ten, [for (final k in ky) lay(k).toDouble()], mau, netDut: i > 0),
            ],
            nhanX: (i) => i >= 0 && i < ky.length ? _nhanNgan(ky[i].ky) : '',
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 16, top: 4),
          child: ChuThich([for (final (ten, mau, _) in nhom) (ten, mau)]),
        ),
        const SizedBox(height: 8),
        for (var i = ky.length - 1; i >= 0; i--)
          ListTile(
            dense: true,
            title: Text(
              '${_nhanDai(ky[i].ky)}'
              '${ky[i].laKyHienTai ? ' (${t.compareSoFar})' : (ky[i].chuaTron ? ' (${t.comparePartial})' : '')}',
            ),
            subtitle: Text(
              t.dailyDayDetail(tienGon(ky[i].chi.anUong), tienGon(ky[i].chi.muaSam), tienGon(ky[i].chi.ngoaiLe)),
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(tienGon(ky[i].chi.tong), style: const TextStyle(fontWeight: FontWeight.bold, color: mauChi)),
                Text(t.compareAvgPerDay(tienGon(ky[i].tbNgay)), style: nho),
                if (i > 0 && ky[i - 1].tbNgay > 0) _thayDoi(context, ky[i].tbNgay, ky[i - 1].tbNgay),
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Text(t.compareNote, style: nho),
        ),
      ],
    );
  }

  String _nhanSoKy(AppLocalizations t, int n) =>
      _loai == LoaiKy.tuan ? t.compareNWeeks(n.toString()) : t.compareNMonths(n.toString());

  /// % thay đổi chi trung bình/ngày so kỳ trước: tăng màu đỏ, giảm màu xanh.
  Widget _thayDoi(BuildContext context, int nay, int truoc) {
    final t = AppLocalizations.of(context);
    final p = (nay - truoc) / truoc;
    return Text(
      t.vsPreviousPeriod(p >= 0 ? '▲' : '▼', phanTram(p.abs())),
      style: TextStyle(fontSize: 10, color: p > 0 ? mauChi : mauThu),
    );
  }
}
