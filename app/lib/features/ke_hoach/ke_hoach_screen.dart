// Kế hoạch: Dự chi (dự kiến vs thực tế theo kỳ) | Khoản kế hoạch (lương, thưởng, lì xì, chi định kỳ) | Sự kiện.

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
import '../../widgets/bieu_tuong.dart';
import '../../widgets/chung.dart';
import '../su_kien/su_kien_screen.dart';

class KeHoachScreen extends StatelessWidget {
  const KeHoachScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(t.planScreenTitle),
          bottom: TabBar(
            tabs: [
              Tab(text: t.planTabBudget),
              Tab(text: t.planTabExpected),
              Tab(text: t.planTabEvents),
            ],
          ),
        ),
        body: const TabBarView(children: [_DuChi(), _DanhSachKhoan(), SuKienTab()]),
      ),
    );
  }
}

// ---------------------------------------------------------------- Dự chi

class _DuChi extends StatefulWidget {
  const _DuChi();

  @override
  State<_DuChi> createState() => _DuChiState();
}

class _DuChiState extends State<_DuChi> {
  Ky _ky = Ky.hienTai(LoaiKy.thang);

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    final dong = duChiTheoDanhMuc(khoans: s.khoans, suKiens: s.suKiens, ds: s.giaoDichs, tu: _ky.dau, den: _ky.sau);
    final thuDK = tongDuKien(s.khoans, s.suKiens, _ky.dau, _ky.sau, HuongTien.thu);
    final chiDK = tongDuKien(s.khoans, s.suKiens, _ky.dau, _ky.sau, HuongTien.chi);
    final thucTe = tongThuChi(s.giaoDichs, _ky.dau, _ky.sau);
    final h = homNay();
    final soNgayCon = _ky.laHienTai ? soNgayGiua(h, _ky.sau) : 0;
    final conDuocChi = chiDK - thucTe.chi;

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: ChonKy(
            ky: _ky,
            cacLoai: const [LoaiKy.ngay, LoaiKy.tuan, LoaiKy.thang, LoaiKy.nam],
            onChanged: (k) => setState(() => _ky = k),
          ),
        ),
        Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Table(
              columnWidths: const {0: FlexColumnWidth(1.2)},
              children: [
                TableRow(
                  children: [
                    const Text(''),
                    Text(t.colExpected, textAlign: TextAlign.right),
                    Text(t.colActual, textAlign: TextAlign.right),
                  ],
                ),
                TableRow(
                  children: [
                    Text(t.txnTypeIncome),
                    Text(tienGon(thuDK), textAlign: TextAlign.right),
                    Text(
                      tienGon(thucTe.thu),
                      textAlign: TextAlign.right,
                      style: const TextStyle(color: mauThu),
                    ),
                  ],
                ),
                TableRow(
                  children: [
                    Text(t.txnTypeExpense),
                    Text(tienGon(chiDK), textAlign: TextAlign.right),
                    Text(
                      tienGon(thucTe.chi),
                      textAlign: TextAlign.right,
                      style: const TextStyle(color: mauChi),
                    ),
                  ],
                ),
                TableRow(
                  children: [
                    Text(t.rowRemaining),
                    Text(tienGon(thuDK - chiDK), textAlign: TextAlign.right),
                    Text(
                      tienGon(thucTe.conLai),
                      textAlign: TextAlign.right,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (_ky.laHienTai && chiDK > 0 && soNgayCon > 0)
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            color: conDuocChi >= 0
                ? Theme.of(context).colorScheme.secondaryContainer
                : Theme.of(context).colorScheme.errorContainer,
            child: ListTile(
              leading: const Icon(Icons.savings_outlined),
              title: Text(
                conDuocChi >= 0
                    ? t.dailyBudgetLeft(tien((conDuocChi / soNgayCon).floor()))
                    : t.overspent(tien(-conDuocChi)),
              ),
              subtitle: Text(t.daysLeftInPeriod(soNgayCon.toString(), tien(conDuocChi))),
            ),
          ),
        TieuDeMuc(t.byCategoryTitle),
        if (dong.isEmpty) TrangThaiTrong(icon: Icons.event_note, noiDung: t.budgetEmptyState),
        for (final d in dong) _dongDuChi(context, s, d),
      ],
    );
  }

  Widget _dongDuChi(BuildContext context, AppState s, DongDuChi d) {
    final t = AppLocalizations.of(context);
    final dm = s.danhMuc(d.danhMucId);
    final ten = d.danhMucId == null ? t.categoryUncategorizedFee : (dm?.ten ?? '?');
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(iconDanhMuc(dm), size: 18, color: dm == null ? null : Color(dm.mau)),
              const SizedBox(width: 8),
              Expanded(child: Text(ten)),
              Text('${tienGon(d.thucTe)} / ${d.duKien == 0 ? '—' : tienGon(d.duKien)}'),
            ],
          ),
          const SizedBox(height: 4),
          if (d.duKien > 0)
            ThanhTienDo(d.tiLe)
          else
            Text(t.outOfPlanTitle, style: Theme.of(context).textTheme.bodySmall!.copyWith(color: Colors.orange)),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- Danh sách khoản kế hoạch

class _DanhSachKhoan extends StatelessWidget {
  const _DanhSachKhoan();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    final h = homNay();
    final thuTB = trungBinhThang(s.khoans, s.suKiens, HuongTien.thu, h);
    final chiTB = trungBinhThang(s.khoans, s.suKiens, HuongTien.chi, h);
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        heroTag: null,
        tooltip: t.addExpectedTooltip,
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const KhoanForm())),
        child: const Icon(Icons.add),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 96),
        children: [
          Card(
            margin: const EdgeInsets.all(16),
            child: ListTile(
              title: Text(t.monthlyAverageTitle),
              subtitle: Text(t.monthlyAverageSubtitle(tien(thuTB), tien(chiTB), tien(thuTB - chiTB))),
              isThreeLine: true,
            ),
          ),
          for (final huong in HuongTien.values) ...[
            TieuDeMuc(huong == HuongTien.thu ? t.expectedIncomeTitle : t.expectedExpenseTitle),
            for (final k in s.khoans.where((k) => k.huong == huong))
              ListTile(
                leading: Icon(
                  iconDanhMuc(s.danhMuc(k.danhMucId)),
                  color: Color(s.danhMuc(k.danhMucId)?.mau ?? 0xFF757575),
                ),
                title: Text(k.ten),
                subtitle: Text(
                  [
                    tenChuKy(context, k.chuKy),
                    t.fromDate(hienNgay(k.ngayBatDau)),
                    if (k.ngayKetThuc != null) t.toDate(hienNgay(k.ngayKetThuc!)),
                  ].join(' · '),
                ),
                trailing: TextTien(k.soTien, mau: huong == HuongTien.thu ? mauThu : mauChi),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => KhoanForm(sua: k))),
              ),
            if (!s.khoans.any((k) => k.huong == huong))
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  huong == HuongTien.thu ? t.expectedIncomeExample : t.expectedExpenseExample,
                  style: TextStyle(color: Theme.of(context).colorScheme.outline),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class KhoanForm extends StatefulWidget {
  final KhoanKeHoach? sua;
  const KhoanForm({super.key, this.sua});

  @override
  State<KhoanForm> createState() => _KhoanFormState();
}

class _KhoanFormState extends State<KhoanForm> {
  late final _ten = TextEditingController(text: widget.sua?.ten ?? '');
  late final _ghiChu = TextEditingController(text: widget.sua?.ghiChu ?? '');
  late HuongTien _huong = widget.sua?.huong ?? HuongTien.chi;
  late int? _danhMucId = widget.sua?.danhMucId;
  late int? _soTien = widget.sua?.soTien;
  late ChuKy _chuKy = widget.sua?.chuKy ?? ChuKy.thang;
  late DateTime _batDau = widget.sua?.ngayBatDau ?? homNay();
  late DateTime? _ketThuc = widget.sua?.ngayKetThuc;
  int? _viId;

  @override
  void initState() {
    super.initState();
    final s = context.read<AppState>();
    _viId = widget.sua?.viId ?? s.viDangDung.firstOrNull?.id;
  }

  @override
  void dispose() {
    _ten.dispose();
    _ghiChu.dispose();
    super.dispose();
  }

  Future<void> _luu() async {
    final t = AppLocalizations.of(context);
    if (_soTien == null || _soTien! <= 0 || _danhMucId == null) {
      thongBao(context, t.errEnterAmountAndCategory);
      return;
    }
    final s = context.read<AppState>();
    final ten = _ten.text.trim().isEmpty ? (s.danhMuc(_danhMucId)?.ten ?? t.planDefaultName) : _ten.text.trim();
    await s.luuKhoan(
      KhoanKeHoach(
        id: widget.sua?.id,
        ten: ten,
        huong: _huong,
        danhMucId: _danhMucId,
        viId: _viId,
        soTien: _soTien!,
        chuKy: _chuKy,
        ngayBatDau: _batDau,
        ngayKetThuc: _ketThuc,
        ghiChu: _ghiChu.text.trim(),
      ),
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.sua == null ? t.planFormTitleAdd : t.planFormTitleEdit),
        actions: [
          if (widget.sua != null)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: t.commonDelete,
              onPressed: () async {
                if (!await xacNhan(context, t.confirmDeletePlan(widget.sua!.ten))) return;
                if (!context.mounted) return;
                await context.read<AppState>().xoaKhoan(widget.sua!);
                if (context.mounted) Navigator.pop(context);
              },
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<HuongTien>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: HuongTien.thu, label: Text(t.txnTypeIncome)),
              ButtonSegment(value: HuongTien.chi, label: Text(t.txnTypeExpense)),
            ],
            selected: {_huong},
            onSelectionChanged: (v) => setState(() {
              _huong = v.first;
              _danhMucId = null;
            }),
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
            controller: _ten,
            decoration: InputDecoration(
              labelText: t.nameOptionalHint,
              hintText: t.nameExampleSalary,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          ONhapTien(nhan: t.amountPerOccurrence, giaTri: _soTien, onChanged: (v) => _soTien = v),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            initialValue: _viId,
            decoration: InputDecoration(labelText: t.walletToUse, border: const OutlineInputBorder()),
            items: [for (final v in s.viDangDung) DropdownMenuItem(value: v.id, child: Text(v.ten))],
            onChanged: (v) => setState(() => _viId = v),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<ChuKy>(
            initialValue: _chuKy,
            decoration: InputDecoration(labelText: t.cycleLabel, border: const OutlineInputBorder()),
            items: [for (final c in ChuKy.values) DropdownMenuItem(value: c, child: Text(tenChuKy(context, c)))],
            onChanged: (c) => setState(() => _chuKy = c ?? _chuKy),
          ),
          DongChonNgay(
            nhan: _chuKy == ChuKy.motLan ? t.dateLabel : t.startFromLabel,
            ngay: _batDau,
            onChanged: (d) => setState(() => _batDau = d ?? _batDau),
          ),
          if (_chuKy != ChuKy.motLan)
            DongChonNgay(
              nhan: t.endOptionalLabel,
              ngay: _ketThuc,
              choXoa: true,
              onChanged: (d) => setState(() => _ketThuc = d),
            ),
          TextField(
            controller: _ghiChu,
            decoration: InputDecoration(labelText: t.commonNote, border: const OutlineInputBorder()),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(onPressed: _luu, icon: const Icon(Icons.check), label: Text(t.commonSave)),
        ],
      ),
    );
  }
}
