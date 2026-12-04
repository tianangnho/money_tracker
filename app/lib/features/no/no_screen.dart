// Nợ: mình nợ (đi vay) / nợ mình (cho vay). Ghi trả nợ, vay thêm từ ví nào.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/dinh_dang.dart';
import '../../core/ngay.dart';
import '../../core/so_du_vi.dart';
import '../../data/models.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../state/app_state.dart';
import '../../widgets/bieu_tuong.dart';
import '../../widgets/chung.dart';
import '../giao_dich/giao_dich_screen.dart';

class NoScreen extends StatelessWidget {
  const NoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(t.debtScreenTitle),
          bottom: TabBar(
            tabs: [
              Tab(text: t.debtTabOwe),
              Tab(text: t.debtTabOwed),
            ],
          ),
        ),
        floatingActionButton: Builder(
          builder: (c) => FloatingActionButton(
            heroTag: null,
            tooltip: t.addDebtTooltip,
            onPressed: () {
              final tab = DefaultTabController.of(c).index;
              Navigator.push(
                c,
                MaterialPageRoute(builder: (_) => NoForm(loai: tab == 0 ? LoaiNo.diVay : LoaiNo.choVay)),
              );
            },
            child: const Icon(Icons.add),
          ),
        ),
        body: const TabBarView(children: [_DanhSachNo(LoaiNo.diVay), _DanhSachNo(LoaiNo.choVay)]),
      ),
    );
  }
}

class _DanhSachNo extends StatelessWidget {
  final LoaiNo loai;
  const _DanhSachNo(this.loai);

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    final ds = s.nos.where((n) => n.loai == loai).toList()
      ..sort((a, b) {
        if (a.tatToan != b.tatToan) return a.tatToan ? 1 : -1;
        final ha = a.hanTra ?? DateTime(9999), hb = b.hanTra ?? DateTime(9999);
        return ha.compareTo(hb);
      });
    final tong = ds.where((n) => !n.tatToan).fold<int>(0, (t, n) => t + s.conNoCua(n));
    final laVay = loai == LoaiNo.diVay;
    if (ds.isEmpty) {
      return TrangThaiTrong(icon: Icons.handshake_outlined, noiDung: laVay ? t.debtEmptyOwe : t.debtEmptyOwed);
    }
    return ListView(
      padding: const EdgeInsets.only(bottom: 96),
      children: [
        ListTile(
          title: Text(laVay ? t.debtTotalOwe : t.debtTotalOwed),
          trailing: TextTien(tong, style: Theme.of(context).textTheme.titleLarge, mau: laVay ? mauChi : mauThu),
        ),
        for (final n in ds) _TheNo(n),
      ],
    );
  }
}

class _TheNo extends StatelessWidget {
  final No no;
  const _TheNo(this.no);

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.read<AppState>();
    final con = s.conNoCua(no);
    final daTraTien = daTra(no, s.giaoDichs);
    final tongPhai = con + daTraTien;
    final h = homNay();
    final quaHan = !no.tatToan && no.hanTra != null && no.hanTra!.isBefore(h);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => NoChiTiet(noId: no.id!))),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      no.ten,
                      style: Theme.of(context).textTheme.titleMedium!
                          .copyWith(decoration: no.tatToan ? TextDecoration.lineThrough : null),
                    ),
                  ),
                  if (no.tatToan) Chip(label: Text(t.debtSettled), visualDensity: VisualDensity.compact),
                  if (quaHan)
                    Chip(
                      label: Text(t.debtOverdue, style: const TextStyle(color: mauChi)),
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
              if (no.doiTac.isNotEmpty) Text(no.doiTac),
              const SizedBox(height: 8),
              ThanhTienDo(tongPhai == 0 ? 1 : daTraTien / tongPhai),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      no.loai == LoaiNo.diVay
                          ? t.debtPaidProgressOwe(tienGon(daTraTien), tienGon(tongPhai))
                          : t.debtPaidProgressOwed(tienGon(daTraTien), tienGon(tongPhai)),
                    ),
                  ),
                  Text('${t.debtRemainingLabel} ', style: Theme.of(context).textTheme.bodySmall),
                  TextTien(
                    con,
                    mau: no.loai == LoaiNo.diVay ? mauChi : mauThu,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              if (no.hanTra != null || no.laiSuatNam != null)
                Text(
                  [
                    if (no.hanTra != null) t.debtDueDate(hienNgay(no.hanTra!)),
                    if (no.laiSuatNam != null) t.debtInterestRate((no.laiSuatNam! * 100).toStringAsFixed(1)),
                    if (no.traToiThieu != null) t.debtMinPayment(tienGon(no.traToiThieu!)),
                  ].join(' · '),
                  style: Theme.of(context).textTheme.bodySmall!.copyWith(color: quaHan ? mauChi : null),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- Form

class NoForm extends StatefulWidget {
  final No? sua;
  final LoaiNo loai;
  const NoForm({super.key, this.sua, this.loai = LoaiNo.diVay});

  @override
  State<NoForm> createState() => _NoFormState();
}

class _NoFormState extends State<NoForm> {
  late final _ten = TextEditingController(text: widget.sua?.ten ?? '');
  late final _doiTac = TextEditingController(text: widget.sua?.doiTac ?? '');
  late final _ghiChu = TextEditingController(text: widget.sua?.ghiChu ?? '');
  late final _lai = TextEditingController(
    text: widget.sua?.laiSuatNam == null ? '' : (widget.sua!.laiSuatNam! * 100).toString(),
  );
  late LoaiNo _loai = widget.sua?.loai ?? widget.loai;
  late int? _goc = widget.sua?.soTienGoc;
  late int? _traToiThieu = widget.sua?.traToiThieu;
  late DateTime _ngayVay = widget.sua?.ngayVay ?? homNay();
  late DateTime? _hanTra = widget.sua?.hanTra;
  bool _ghiVaoVi = false;
  int? _viId;

  @override
  void initState() {
    super.initState();
    final s = context.read<AppState>();
    _viId =
        s.viDangDung.where((v) => v.loai == LoaiVi.taiKhoan).firstOrNull?.id ??
        (s.viDangDung.isEmpty ? null : s.viDangDung.first.id);
  }

  @override
  void dispose() {
    for (final c in [_ten, _doiTac, _ghiChu, _lai]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _luu() async {
    final t = AppLocalizations.of(context);
    if (_ten.text.trim().isEmpty || _goc == null || _goc! <= 0) {
      thongBao(context, t.errEnterNameAndPrincipal);
      return;
    }
    final s = context.read<AppState>();
    final lai = double.tryParse(_lai.text.replaceAll(',', '.'));
    final n = No(
      id: widget.sua?.id,
      ten: _ten.text.trim(),
      loai: _loai,
      doiTac: _doiTac.text.trim(),
      soTienGoc: _goc!,
      ngayVay: _ngayVay,
      hanTra: _hanTra,
      laiSuatNam: lai == null ? null : lai / 100,
      traToiThieu: _traToiThieu,
      ghiChu: _ghiChu.text.trim(),
      tatToan: widget.sua?.tatToan ?? false,
    );
    final id = await s.luuNo(n);
    if (widget.sua == null && _ghiVaoVi && _viId != null) {
      await s.luuGiaoDich(
        GiaoDich(
          loai: _loai == LoaiNo.diVay ? LoaiGiaoDich.thu : LoaiGiaoDich.chi,
          soTien: _goc!,
          ngay: _ngayVay,
          viId: _viId!,
          noId: id,
          vaiTroNo: VaiTroNo.giaiNgan,
          ghiChu: n.ten,
        ),
      );
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    final laVay = _loai == LoaiNo.diVay;
    return Scaffold(
      appBar: AppBar(title: Text(widget.sua == null ? t.debtFormTitleAdd : t.debtFormTitleEdit)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<LoaiNo>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: LoaiNo.diVay, label: Text(t.debtTypeOwe)),
              ButtonSegment(value: LoaiNo.choVay, label: Text(t.debtTypeOwed)),
            ],
            selected: {_loai},
            onSelectionChanged: widget.sua == null ? (v) => setState(() => _loai = v.first) : null,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _ten,
            decoration: InputDecoration(
              labelText: t.debtNameLabel,
              hintText: laVay ? t.debtNameHintOwe : t.debtNameHintOwed,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _doiTac,
            decoration: InputDecoration(
              labelText: laVay ? t.debtPartnerOwe : t.debtPartnerOwed,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          ONhapTien(nhan: t.principalAmount, giaTri: _goc, onChanged: (v) => _goc = v),
          DongChonNgay(
            nhan: laVay ? t.loanDate : t.lendDate,
            ngay: _ngayVay,
            onChanged: (d) => setState(() => _ngayVay = d ?? _ngayVay),
          ),
          DongChonNgay(
            nhan: t.dueDateLabel,
            ngay: _hanTra,
            choXoa: true,
            onChanged: (d) => setState(() => _hanTra = d),
          ),
          TextField(
            controller: _lai,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: t.interestRateLabel,
              suffixText: t.perYearSuffix,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          ONhapTien(nhan: t.minMonthlyPayment, giaTri: _traToiThieu, onChanged: (v) => _traToiThieu = v),
          const SizedBox(height: 12),
          TextField(
            controller: _ghiChu,
            decoration: InputDecoration(labelText: t.commonNote, border: const OutlineInputBorder()),
          ),
          if (widget.sua == null) ...[
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(laVay ? t.loanAlreadyInWallet : t.lendFromWallet),
              subtitle: Text(t.autoRecordTxnSubtitle),
              value: _ghiVaoVi,
              onChanged: (v) => setState(() => _ghiVaoVi = v),
            ),
            if (_ghiVaoVi)
              DropdownButtonFormField<int>(
                initialValue: _viId,
                decoration: InputDecoration(labelText: t.walletLabel, border: const OutlineInputBorder()),
                items: [for (final v in s.viDangDung) DropdownMenuItem(value: v.id, child: Text(v.ten))],
                onChanged: (v) => setState(() => _viId = v),
              ),
          ],
          const SizedBox(height: 16),
          FilledButton.icon(onPressed: _luu, icon: const Icon(Icons.check), label: Text(t.commonSave)),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- Chi tiết

class NoChiTiet extends StatelessWidget {
  final int noId;
  const NoChiTiet({super.key, required this.noId});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    final n = s.no(noId);
    if (n == null) return const Scaffold();
    final laVay = n.loai == LoaiNo.diVay;
    final con = s.conNoCua(n);
    final ds = s.giaoDichCuaNo(noId);
    return Scaffold(
      appBar: AppBar(
        title: Text(n.ten),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => NoForm(sua: n))),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: t.commonDelete,
            onPressed: () async {
              if (!await xacNhan(context, t.confirmDeleteDebt(n.ten, ds.length.toString()))) return;
              if (!context.mounted) return;
              await context.read<AppState>().xoaNo(n);
              if (context.mounted) Navigator.pop(context);
            },
          ),
        ],
      ),
      body: ListView(
        children: [
          Card(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(laVay ? t.debtDetailRemainingOwe : t.debtDetailRemainingOwed),
                  TextTien(con, style: Theme.of(context).textTheme.headlineMedium, mau: laVay ? mauChi : mauThu),
                  const SizedBox(height: 4),
                  Text(
                    laVay
                        ? t.debtPrincipalPaidOwe(tien(n.soTienGoc), tien(daTra(n, s.giaoDichs)))
                        : t.debtPrincipalPaidOwed(tien(n.soTienGoc), tien(daTra(n, s.giaoDichs))),
                  ),
                  if (n.doiTac.isNotEmpty) Text(laVay ? t.debtLenderLine(n.doiTac) : t.debtBorrowerLine(n.doiTac)),
                  if (n.hanTra != null) Text(t.debtDueLine(hienNgay(n.hanTra!))),
                  if (n.laiSuatNam != null) Text(t.debtInterestLine((n.laiSuatNam! * 100).toStringAsFixed(2))),
                  if (n.ghiChu.isNotEmpty) Text(n.ghiChu),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  icon: const Icon(Icons.payments_outlined),
                  label: Text(laVay ? t.recordRepay : t.recordCollect),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => GhiTraNo(no: n, vaiTro: VaiTroNo.traNo, goiY: con),
                    ),
                  ),
                ),
                FilledButton.tonalIcon(
                  icon: const Icon(Icons.add),
                  label: Text(laVay ? t.txnTitleBorrowMore : t.txnTitleLendMore),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => GhiTraNo(no: n, vaiTro: VaiTroNo.vayThem),
                    ),
                  ),
                ),
              ],
            ),
          ),
          TieuDeMuc(t.historyTitle),
          if (ds.isEmpty) TrangThaiTrong(icon: Icons.history, noiDung: t.debtNoPaymentYet),
          for (final g in ds) DongGiaoDich(g, hienNgayGd: true),
        ],
      ),
    );
  }
}

/// Ghi trả nợ / thu nợ / vay thêm, chọn ví. Tiền lãi (nếu có) ghi thành khoản chi/thu riêng.
class GhiTraNo extends StatefulWidget {
  final No no;
  final VaiTroNo vaiTro;
  final int? goiY;
  const GhiTraNo({super.key, required this.no, required this.vaiTro, this.goiY});

  @override
  State<GhiTraNo> createState() => _GhiTraNoState();
}

class _GhiTraNoState extends State<GhiTraNo> {
  int? _goc;
  int? _lai;
  int? _viId;
  DateTime _ngay = homNay();
  final _ghiChu = TextEditingController();

  @override
  void initState() {
    super.initState();
    final s = context.read<AppState>();
    _viId =
        s.viDangDung.where((v) => v.loai == LoaiVi.taiKhoan).firstOrNull?.id ??
        (s.viDangDung.isEmpty ? null : s.viDangDung.first.id);
  }

  @override
  void dispose() {
    _ghiChu.dispose();
    super.dispose();
  }

  bool get _laVay => widget.no.loai == LoaiNo.diVay;
  bool get _laTra => widget.vaiTro == VaiTroNo.traNo;

  /// Tiền đi ra khỏi ví: trả nợ (đi vay) hoặc cho mượn thêm (cho vay).
  bool get _tienRa => _laVay == _laTra;

  Future<void> _luu() async {
    final t = AppLocalizations.of(context);
    if (_viId == null || ((_goc ?? 0) <= 0 && (_lai ?? 0) <= 0)) {
      thongBao(context, t.errEnterAmount);
      return;
    }
    final s = context.read<AppState>();
    final loai = _tienRa ? LoaiGiaoDich.chi : LoaiGiaoDich.thu;
    if ((_goc ?? 0) > 0) {
      await s.luuGiaoDich(
        GiaoDich(
          loai: loai,
          soTien: _goc!,
          ngay: _ngay,
          viId: _viId!,
          noId: widget.no.id,
          vaiTroNo: widget.vaiTro,
          ghiChu: _ghiChu.text.trim(),
        ),
      );
    }
    if ((_lai ?? 0) > 0) {
      final dm = _laVay ? s.danhMucTheoTen('Lãi & phí') : s.danhMucTheoTen('Tiền lãi');
      await s.luuGiaoDich(
        GiaoDich(
          loai: _laVay ? LoaiGiaoDich.chi : LoaiGiaoDich.thu,
          soTien: _lai!,
          ngay: _ngay,
          viId: _viId!,
          danhMucId: dm?.id,
          noId: widget.no.id,
          ghiChu: t.interestNote(widget.no.ten),
        ),
      );
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    final tieuDe = _laTra
        ? (_laVay ? t.recordRepay : t.recordCollect)
        : (_laVay ? t.txnTitleBorrowMore : t.txnTitleLendMore);
    return Scaffold(
      appBar: AppBar(title: Text('$tieuDe: ${widget.no.ten}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ONhapTien(
            nhan: _laTra ? t.principalLabel : t.amountLabel,
            giaTri: null,
            autofocus: true,
            lon: true,
            goiY: _laTra && widget.goiY != null ? t.amountSuggestionRemaining(tien(widget.goiY!)) : null,
            onChanged: (v) => _goc = v,
          ),
          if (_laTra && widget.no.laiSuatNam != null) ...[
            const SizedBox(height: 12),
            ONhapTien(nhan: t.interestLabelOptional, giaTri: null, onChanged: (v) => _lai = v),
          ],
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            initialValue: _viId,
            decoration: InputDecoration(
              labelText: _tienRa ? t.payFromWallet : t.receiveIntoWallet,
              border: const OutlineInputBorder(),
            ),
            items: [
              for (final v in s.viDangDung)
                DropdownMenuItem(
                  value: v.id,
                  child: Row(children: [Icon(iconVi(v.loai), size: 18), const SizedBox(width: 8), Text(v.ten)]),
                ),
            ],
            onChanged: (v) => setState(() => _viId = v),
          ),
          DongChonNgay(nhan: t.dateLabel, ngay: _ngay, onChanged: (d) => setState(() => _ngay = d ?? _ngay)),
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
