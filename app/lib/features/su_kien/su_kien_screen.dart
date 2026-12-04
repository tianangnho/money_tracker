// Sự kiện trong năm: sinh nhật, đám giỗ (âm lịch), cưới hỏi, lễ Tết, kỷ niệm.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/dinh_dang.dart';
import '../../core/lan_phat_sinh.dart';
import '../../core/lich_am.dart';
import '../../core/ngay.dart';
import '../../data/models.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../l10n/nhan.dart';
import '../../state/app_state.dart';
import '../../widgets/bieu_tuong.dart';
import '../../widgets/chung.dart';
import '../giao_dich/giao_dich_form.dart';

class SuKienTab extends StatelessWidget {
  const SuKienTab({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    final h = homNay();
    final den = DateTime(h.year + 1, h.month, h.day);
    final ds = phatSinhSuKien(s.suKiens, h, den);
    final theoThang = <DateTime, List<LanPhatSinh>>{};
    for (final p in ds) {
      (theoThang[dauThang(p.ngay)] ??= []).add(p);
    }
    final tat = s.suKiens.where((x) => !x.bat).toList();
    final daQua = phatSinhSuKien(s.suKiens, congNgay(h, -30), h)
        .where(
          (p) =>
              p.soTien > 0 &&
              p.huong == HuongTien.chi &&
              s.giaoDichCuaSuKien(p.suKienId!).every((g) => soNgayGiua(g.ngay, p.ngay).abs() > 15),
        )
        .toList();

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        heroTag: null,
        tooltip: t.addEventTooltip,
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SuKienForm())),
        child: const Icon(Icons.add),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 96),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(
              children: [
                Expanded(child: Text(t.todayDateHeader(hienNgay(h), duongSangAm(h).ngan))),
                TextButton.icon(
                  icon: const Icon(Icons.playlist_add),
                  label: Text(t.addSampleTetButton),
                  onPressed: () async {
                    final n = await context.read<AppState>().themSuKienMau();
                    if (context.mounted) {
                      thongBao(context, n == 0 ? t.sampleTetAlreadyAdded : t.sampleTetAdded(n.toString()));
                    }
                  },
                ),
              ],
            ),
          ),
          if (daQua.isNotEmpty) ...[
            TieuDeMuc(t.pastUnrecordedTitle),
            for (final p in daQua) _dongSuKien(context, t, s, p, choGhi: true),
          ],
          if (ds.isEmpty) TrangThaiTrong(icon: Icons.cake_outlined, noiDung: t.eventEmptyState),
          for (final e in theoThang.entries) ...[
            TieuDeMuc(
              t.monthHeader(e.key.month.toString(), e.key.year.toString()),
              trailing: Text(
                '${t.expectedAmount(tienGon(e.value.where((p) => p.huong == HuongTien.chi).fold<int>(0, (t, p) => t + p.soTien)))}  ',
              ),
            ),
            for (final p in e.value) _dongSuKien(context, t, s, p, choGhi: soNgayGiua(h, p.ngay) <= 7),
          ],
          if (tat.isNotEmpty) ...[
            TieuDeMuc(t.disabledEventsTitle),
            for (final x in tat)
              ListTile(
                leading: Icon(iconSuKien(x.loai), color: Theme.of(context).colorScheme.outline),
                title: Text(x.ten),
                subtitle: Text('${tenKieuLich(context, x.kieuLich)} ${x.ngay}/${x.thang}'),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SuKienForm(sua: x))),
              ),
          ],
        ],
      ),
    );
  }

  Widget _dongSuKien(BuildContext context, AppLocalizations t, AppState s, LanPhatSinh p, {bool choGhi = false}) {
    final sk = s.suKien(p.suKienId)!;
    final conNgay = soNgayGiua(homNay(), p.ngay);
    return ListTile(
      leading: Icon(iconSuKien(sk.loai)),
      title: Text('${p.ten}${p.lanThu != null && p.lanThu! > 0 ? t.occurrenceIndex(p.lanThu.toString()) : ''}'),
      subtitle: Text(
        [
          '${tenThuNgan(p.ngay)} ${hienNgay(p.ngay)}',
          if (p.ngayAm != null) p.ngayAm!.ngan,
          if (conNgay == 0) t.todayTag else if (conNgay > 0) t.daysLeft(conNgay.toString()),
          if (sk.nguoiLienQuan.isNotEmpty) sk.nguoiLienQuan,
        ].join(' · '),
      ),
      trailing: choGhi
          ? FilledButton.tonal(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => GiaoDichForm(
                    loai: sk.huong == HuongTien.thu ? LoaiGiaoDich.thu : LoaiGiaoDich.chi,
                    soTien: p.soTien > 0 ? p.soTien : null,
                    danhMucId: sk.danhMucId,
                    suKienId: sk.id,
                    ghiChu: p.ten,
                    ngay: p.ngay.isAfter(homNay()) ? homNay() : p.ngay,
                  ),
                ),
              ),
              child: Text(sk.huong == HuongTien.thu ? t.recordIncomeButton : t.recordExpenseButton),
            )
          : (p.soTien > 0 ? Text(tienGon(p.soTien)) : null),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SuKienForm(sua: sk))),
    );
  }
}

class SuKienForm extends StatefulWidget {
  final SuKien? sua;
  const SuKienForm({super.key, this.sua});

  @override
  State<SuKienForm> createState() => _SuKienFormState();
}

class _SuKienFormState extends State<SuKienForm> {
  late final _ten = TextEditingController(text: widget.sua?.ten ?? '');
  late final _nguoi = TextEditingController(text: widget.sua?.nguoiLienQuan ?? '');
  late final _ghiChu = TextEditingController(text: widget.sua?.ghiChu ?? '');
  late final _namGoc = TextEditingController(text: widget.sua?.namGoc?.toString() ?? '');
  late LoaiSuKien _loai = widget.sua?.loai ?? LoaiSuKien.sinhNhat;
  late KieuLich _lich = widget.sua?.kieuLich ?? KieuLich.duong;
  late int _ngay = widget.sua?.ngay ?? homNay().day;
  late int _thang = widget.sua?.thang ?? homNay().month;
  late bool _hangNam = widget.sua?.hangNam ?? true;
  late int _nam = widget.sua?.nam ?? homNay().year;
  late HuongTien _huong = widget.sua?.huong ?? HuongTien.chi;
  late int? _danhMucId = widget.sua?.danhMucId;
  int? _viId;
  late int? _soTien = widget.sua?.soTienDuKien;
  late bool _bat = widget.sua?.bat ?? true;

  @override
  void initState() {
    super.initState();
    final s = context.read<AppState>();
    _danhMucId ??= s.danhMucTheoTen('Ngoại giao, hiếu hỉ')?.id;
    _viId = widget.sua?.viId ?? s.viDangDung.firstOrNull?.id;
  }

  @override
  void dispose() {
    for (final c in [_ten, _nguoi, _ghiChu, _namGoc]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _luu() async {
    final t = AppLocalizations.of(context);
    if (_ten.text.trim().isEmpty) {
      thongBao(context, t.errEnterEventName);
      return;
    }
    await context.read<AppState>().luuSuKien(
      SuKien(
        id: widget.sua?.id,
        ten: _ten.text.trim(),
        loai: _loai,
        kieuLich: _lich,
        ngay: _ngay,
        thang: _thang,
        namGoc: int.tryParse(_namGoc.text.trim()),
        hangNam: _hangNam,
        nam: _hangNam ? null : _nam,
        huong: _huong,
        danhMucId: _danhMucId,
        viId: _viId,
        soTienDuKien: _soTien ?? 0,
        nguoiLienQuan: _nguoi.text.trim(),
        ghiChu: _ghiChu.text.trim(),
        bat: _bat,
      ),
    );
    if (mounted) Navigator.pop(context);
  }

  /// Gợi ý: năm gần nhất đã chi cho sự kiện này.
  String? _goiYNamTruoc(BuildContext context, AppState s) {
    if (widget.sua?.id == null) return null;
    final ds = s.giaoDichCuaSuKien(widget.sua!.id!);
    if (ds.isEmpty) return null;
    final t = AppLocalizations.of(context);
    final namGanNhat = ds.map((g) => g.ngay.year).reduce((a, b) => a > b ? a : b);
    final tong = ds.where((g) => g.ngay.year == namGanNhat).fold<int>(0, (t, g) => t + g.soTien);
    return _huong == HuongTien.thu
        ? t.lastYearReceived(namGanNhat.toString(), tien(tong))
        : t.lastYearSpent(namGanNhat.toString(), tien(tong));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    final soNgayToiDa = _lich == KieuLich.am ? 30 : 31;
    if (_ngay > soNgayToiDa) _ngay = soNgayToiDa;
    String? xemTruoc;
    if (_lich == KieuLich.am) {
      final y = _hangNam ? homNay().year : _nam;
      final d = amSangDuongAnToan(_ngay, _thang, y);
      if (d != null) xemTruoc = t.lunarFallsOn(y.toString(), tenThu(d), hienNgay(d));
    }
    final goiY = _goiYNamTruoc(context, s);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.sua == null ? t.eventFormTitleAdd : t.eventFormTitleEdit),
        actions: [
          if (widget.sua != null)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: t.commonDelete,
              onPressed: () async {
                if (!await xacNhan(context, t.confirmDeleteEvent(widget.sua!.ten))) return;
                if (!context.mounted) return;
                await context.read<AppState>().xoaSuKien(widget.sua!);
                if (context.mounted) Navigator.pop(context);
              },
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<LoaiSuKien>(
            initialValue: _loai,
            decoration: InputDecoration(labelText: t.eventTypeLabel, border: const OutlineInputBorder()),
            items: [
              for (final l in LoaiSuKien.values)
                DropdownMenuItem(
                  value: l,
                  child: Row(
                    children: [
                      Icon(iconSuKien(l), size: 18),
                      const SizedBox(width: 8),
                      Text(tenLoaiSuKien(context, l)),
                    ],
                  ),
                ),
            ],
            onChanged: (l) => setState(() {
              _loai = l ?? _loai;
              if (_loai == LoaiSuKien.damGio) _lich = KieuLich.am;
              if (_loai == LoaiSuKien.cuoiHoi) _hangNam = false;
            }),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _ten,
            decoration: InputDecoration(
              labelText: t.fieldName,
              hintText: t.eventNameHint,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _nguoi,
            decoration: InputDecoration(labelText: t.relatedPersonLabel, border: const OutlineInputBorder()),
          ),
          const SizedBox(height: 12),
          SegmentedButton<KieuLich>(
            showSelectedIcon: false,
            segments: [for (final k in KieuLich.values) ButtonSegment(value: k, label: Text(tenKieuLich(context, k)))],
            selected: {_lich},
            onSelectionChanged: (v) => setState(() => _lich = v.first),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<int>(
                  key: ValueKey('ngay-$_lich'),
                  initialValue: _ngay,
                  decoration: InputDecoration(labelText: t.dateLabel, border: const OutlineInputBorder()),
                  items: [for (var i = 1; i <= soNgayToiDa; i++) DropdownMenuItem(value: i, child: Text('$i'))],
                  onChanged: (v) => setState(() => _ngay = v ?? _ngay),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<int>(
                  initialValue: _thang,
                  decoration: InputDecoration(labelText: t.periodMonth, border: const OutlineInputBorder()),
                  items: [
                    for (var i = 1; i <= 12; i++)
                      DropdownMenuItem(value: i, child: Text(_lich == KieuLich.am && i == 12 ? t.lunarDecember : '$i')),
                  ],
                  onChanged: (v) => setState(() => _thang = v ?? _thang),
                ),
              ),
            ],
          ),
          if (xemTruoc != null) Padding(padding: const EdgeInsets.only(top: 6), child: Text(xemTruoc)),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(t.repeatYearlyTitle),
            value: _hangNam,
            onChanged: (v) => setState(() => _hangNam = v),
          ),
          if (!_hangNam)
            DropdownButtonFormField<int>(
              initialValue: _nam,
              decoration: InputDecoration(labelText: t.periodYear, border: const OutlineInputBorder()),
              items: [
                for (var y = homNay().year - 1; y <= homNay().year + 10; y++)
                  DropdownMenuItem(value: y, child: Text('$y')),
              ],
              onChanged: (v) => setState(() => _nam = v ?? _nam),
            )
          else
            TextField(
              controller: _namGoc,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: switch (_loai) {
                  LoaiSuKien.sinhNhat => t.birthYearOptional,
                  LoaiSuKien.damGio => t.deathYearLunar,
                  LoaiSuKien.kyNiem => t.startYearOptional,
                  _ => t.originYearOptional,
                },
                border: const OutlineInputBorder(),
              ),
            ),
          const SizedBox(height: 12),
          SegmentedButton<HuongTien>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: HuongTien.chi, label: Text(t.mustPayLabel)),
              ButtonSegment(value: HuongTien.thu, label: Text(t.willReceiveLabel)),
            ],
            selected: {_huong},
            onSelectionChanged: (v) => setState(() {
              _huong = v.first;
              _danhMucId = null;
            }),
          ),
          const SizedBox(height: 12),
          ONhapTien(nhan: t.expectedAmountLabel, giaTri: _soTien, goiY: goiY, onChanged: (v) => _soTien = v),
          if (goiY != null && _soTien != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text(goiY)),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            initialValue: _viId,
            decoration: InputDecoration(labelText: t.walletToUse, border: const OutlineInputBorder()),
            items: [for (final v in s.viDangDung) DropdownMenuItem(value: v.id, child: Text(v.ten))],
            onChanged: (v) => setState(() => _viId = v),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final d in s.danhMucTheo(_huong))
                ChoiceChip(
                  avatar: Icon(iconDanhMuc(d), size: 18, color: Color(d.mau)),
                  label: Text(d.ten),
                  selected: _danhMucId == d.id,
                  onSelected: (_) => setState(() => _danhMucId = d.id),
                ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _ghiChu,
            decoration: InputDecoration(labelText: t.commonNote, border: const OutlineInputBorder()),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(t.enabledTitle),
            subtitle: Text(t.enabledSubtitle),
            value: _bat,
            onChanged: (v) => setState(() => _bat = v),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(onPressed: _luu, icon: const Icon(Icons.check), label: Text(t.commonSave)),
        ],
      ),
    );
  }
}
