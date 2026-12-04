// Thêm / sửa giao dịch: Chi | Thu | Chuyển | Điều chỉnh.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/dinh_dang.dart';
import '../../core/ngay.dart';
import '../../core/so_du_vi.dart';
import '../../data/models.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../l10n/nhan.dart';
import '../../state/app_state.dart';
import '../../widgets/bieu_tuong.dart';
import '../../widgets/chung.dart';

class GiaoDichForm extends StatefulWidget {
  final GiaoDich? sua;
  final LoaiGiaoDich loai;
  final int? viId;
  final int? viDichId;
  final int? soTien;
  final int? danhMucId;
  final int? suKienId;
  final String? ghiChu;
  final DateTime? ngay;

  const GiaoDichForm({
    super.key,
    this.sua,
    this.loai = LoaiGiaoDich.chi,
    this.viId,
    this.viDichId,
    this.soTien,
    this.danhMucId,
    this.suKienId,
    this.ghiChu,
    this.ngay,
  });

  @override
  State<GiaoDichForm> createState() => _GiaoDichFormState();
}

class _GiaoDichFormState extends State<GiaoDichForm> {
  late LoaiGiaoDich _loai;
  int? _soTien;
  int? _viId;
  int? _viDichId;
  int? _phi;
  int? _danhMucId;
  late DateTime _ngay;
  late final TextEditingController _ghiChu;
  bool _ngoaiKeHoach = false;
  int? _suKienId;

  /// Số dư thực tế nhập khi điều chỉnh (thẻ: dư nợ thực tế).
  int? _soDuThucTe;

  GiaoDich? get _sua => widget.sua;
  bool get _laGiaoDichNo => _sua?.vaiTroNo != null;

  @override
  void initState() {
    super.initState();
    final s = context.read<AppState>();
    final g = _sua;
    _loai = g?.loai ?? widget.loai;
    _soTien = g?.soTien ?? widget.soTien;
    _viId = g?.viId ?? widget.viId ?? (s.viDangDung.isEmpty ? null : s.viDangDung.first.id);
    _viDichId = g?.viDichId ?? widget.viDichId;
    _phi = (g?.phi ?? 0) == 0 ? null : g!.phi;
    _danhMucId = g?.danhMucId ?? widget.danhMucId;
    _ngay = g?.ngay ?? widget.ngay ?? homNay();
    _ghiChu = TextEditingController(text: g?.ghiChu ?? widget.ghiChu ?? '');
    _ngoaiKeHoach = g?.ngoaiKeHoach ?? false;
    _suKienId = g?.suKienId ?? widget.suKienId;
    if (g != null && g.loai == LoaiGiaoDich.dieuChinh) {
      final goc = _soDuGoc(s);
      final thucTe = goc + g.soTien;
      _soDuThucTe = s.vi(g.viId)?.loai.laThe == true ? -thucTe : thucTe;
    }
  }

  @override
  void dispose() {
    _ghiChu.dispose();
    super.dispose();
  }

  /// Số dư ví (không tính giao dịch đang sửa).
  int _soDuGoc(AppState s) {
    if (_viId == null) return 0;
    return soDuCacVi(s.vis, s.giaoDichs, boQuaId: _sua?.id)[_viId] ?? 0;
  }

  int? _chenhLech(AppState s) {
    if (_soDuThucTe == null || _viId == null) return null;
    final laThe = s.vi(_viId)?.loai.laThe == true;
    final thucTe = laThe ? -_soDuThucTe! : _soDuThucTe!;
    return thucTe - _soDuGoc(s);
  }

  Future<void> _luu() async {
    final t = AppLocalizations.of(context);
    final s = context.read<AppState>();
    String? loi;
    if (_viId == null) loi = t.errChooseWallet;
    if (_loai == LoaiGiaoDich.dieuChinh) {
      final cl = _chenhLech(s);
      if (cl == null) loi ??= t.errEnterActualBalance;
      if (cl == 0) loi ??= t.errBalanceAlreadyMatches;
    } else {
      if (_soTien == null || _soTien! <= 0) loi ??= t.errEnterAmount;
    }
    if (_loai == LoaiGiaoDich.chuyen) {
      if (_viDichId == null) loi ??= t.errChooseDestWallet;
      if (_viDichId == _viId) loi ??= t.errSameWallet;
    }
    if ((_loai == LoaiGiaoDich.thu || _loai == LoaiGiaoDich.chi) && !_laGiaoDichNo && _danhMucId == null) {
      loi ??= t.errChooseCategory;
    }
    if (loi != null) {
      thongBao(context, loi);
      return;
    }
    final g = GiaoDich(
      id: _sua?.id,
      loai: _loai,
      soTien: _loai == LoaiGiaoDich.dieuChinh ? _chenhLech(s)! : _soTien!,
      ngay: _ngay,
      viId: _viId!,
      viDichId: _loai == LoaiGiaoDich.chuyen ? _viDichId : null,
      phi: _loai == LoaiGiaoDich.chuyen ? (_phi ?? 0) : 0,
      danhMucId: (_loai == LoaiGiaoDich.thu || _loai == LoaiGiaoDich.chi) ? _danhMucId : null,
      ghiChu: _ghiChu.text.trim(),
      ngoaiKeHoach: (_loai == LoaiGiaoDich.thu || _loai == LoaiGiaoDich.chi) && _ngoaiKeHoach,
      noId: _sua?.noId,
      vaiTroNo: _sua?.vaiTroNo,
      suKienId: _suKienId,
      khoanId: _sua?.khoanId,
      nguonKey: _sua?.nguonKey,
      hoanTat: _sua?.hoanTat ?? true,
    );
    await s.luuGiaoDich(g);
    if (mounted) Navigator.pop(context);
  }

  Future<void> _xoa() async {
    final t = AppLocalizations.of(context);
    if (!await xacNhan(context, t.txnDeleteConfirm)) return;
    if (!mounted) return;
    await context.read<AppState>().xoaGiaoDich(_sua!);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    final huong = _loai == LoaiGiaoDich.thu ? HuongTien.thu : HuongTien.chi;
    final viChon = [
      ...s.viDangDung,
      for (final id in [_viId, _viDichId])
        if (id != null && s.vi(id) != null && s.vi(id)!.luuTru) s.vi(id)!,
    ];
    final suKien = s.suKien(_suKienId);

    return Scaffold(
      appBar: AppBar(
        title: Text(_sua == null ? t.txnFormTitleAdd : t.txnFormTitleEdit),
        actions: [
          if (_sua != null)
            IconButton(icon: const Icon(Icons.delete_outline), tooltip: t.commonDelete, onPressed: _xoa),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (!_laGiaoDichNo)
            SegmentedButton<LoaiGiaoDich>(
              showSelectedIcon: false,
              segments: [
                for (final l in LoaiGiaoDich.values) ButtonSegment(value: l, label: Text(tenLoaiGiaoDich(context, l))),
              ],
              selected: {_loai},
              onSelectionChanged: (v) => setState(() {
                if ((_loai == LoaiGiaoDich.thu) != (v.first == LoaiGiaoDich.thu)) _danhMucId = null;
                _loai = v.first;
              }),
            )
          else
            Card(
              child: ListTile(
                leading: const Icon(Icons.handshake_outlined),
                title: Text(s.no(_sua!.noId)?.ten ?? t.debtRoleFallback),
                subtitle: Text(switch (_sua!.vaiTroNo!) {
                  VaiTroNo.giaiNgan => t.debtRoleDisbursement,
                  VaiTroNo.vayThem => t.debtRoleMore,
                  VaiTroNo.traNo => t.debtRoleRepay,
                }),
              ),
            ),
          if (suKien != null)
            Card(
              child: ListTile(
                leading: Icon(iconSuKien(suKien.loai)),
                title: Text(t.txnForEvent(suKien.ten)),
                trailing: IconButton(
                  icon: const Icon(Icons.link_off),
                  tooltip: t.unlinkEventTooltip,
                  onPressed: () => setState(() => _suKienId = null),
                ),
              ),
            ),
          const SizedBox(height: 16),

          // ---------------- Số tiền
          if (_loai == LoaiGiaoDich.dieuChinh) ...[
            _dropdownVi(context, t.walletToAdjust, _viId, viChon, (v) => setState(() => _viId = v)),
            const SizedBox(height: 12),
            Text(
              t.balanceInAppLabel(
                s.vi(_viId)?.loai.laThe == true ? t.debtBalanceValue(tien(-_soDuGoc(s))) : tien(_soDuGoc(s)),
              ),
            ),
            const SizedBox(height: 12),
            ONhapTien(
              nhan: s.vi(_viId)?.loai.laThe == true ? t.actualDebtLabel : t.actualBalanceLabel,
              giaTri: _soDuThucTe,
              autofocus: _sua == null,
              lon: true,
              onChanged: (v) => setState(() => _soDuThucTe = v),
            ),
            if (_chenhLech(s) != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  t.diffWillRecord(tienCoDau(_chenhLech(s)!)),
                  style: TextStyle(fontWeight: FontWeight.bold, color: _chenhLech(s)! >= 0 ? mauThu : mauChi),
                ),
              ),
          ] else ...[
            ONhapTien(
              nhan: t.amountLabel,
              giaTri: _soTien,
              autofocus: _sua == null && widget.soTien == null,
              lon: true,
              onChanged: (v) => _soTien = v,
            ),
            const SizedBox(height: 16),
            if (_loai == LoaiGiaoDich.chuyen) ...[
              _dropdownVi(context, t.fromWallet, _viId, viChon, (v) => setState(() => _viId = v)),
              const SizedBox(height: 12),
              _dropdownVi(context, t.toWallet, _viDichId, viChon, (v) => setState(() => _viDichId = v)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  ActionChip(
                    avatar: const Icon(Icons.atm, size: 18),
                    label: Text(t.quickAtm),
                    onPressed: () => setState(() {
                      _viId = s.viDangDung.where((v) => v.loai == LoaiVi.taiKhoan).firstOrNull?.id ?? _viId;
                      _viDichId = s.viDangDung.where((v) => v.loai == LoaiVi.tienMat).firstOrNull?.id ?? _viDichId;
                    }),
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.credit_score, size: 18),
                    label: Text(t.quickPayCard),
                    onPressed: () => setState(() {
                      _viId = s.viDangDung.where((v) => v.loai == LoaiVi.taiKhoan).firstOrNull?.id ?? _viId;
                      _viDichId = s.viDangDung.where((v) => v.loai.laThe).firstOrNull?.id ?? _viDichId;
                    }),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ONhapTien(nhan: t.transferFee, giaTri: _phi, onChanged: (v) => _phi = v),
            ] else
              _dropdownVi(
                context,
                _loai == LoaiGiaoDich.thu ? t.incomeToWallet : t.expenseFromWallet,
                _viId,
                viChon,
                (v) => setState(() => _viId = v),
              ),
          ],

          // ---------------- Danh mục
          if ((_loai == LoaiGiaoDich.thu || _loai == LoaiGiaoDich.chi) && !_laGiaoDichNo) ...[
            const SizedBox(height: 16),
            Text(t.categoryLabel, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final d in s.danhMucTheo(huong))
                  ChoiceChip(
                    avatar: Icon(iconDanhMuc(d), size: 18, color: Color(d.mau)),
                    label: Text(d.ten),
                    selected: _danhMucId == d.id,
                    onSelected: (_) => setState(() => _danhMucId = d.id),
                  ),
              ],
            ),
          ],

          const SizedBox(height: 8),
          DongChonNgay(nhan: t.dateLabel, ngay: _ngay, onChanged: (d) => setState(() => _ngay = d ?? _ngay)),
          TextField(
            controller: _ghiChu,
            decoration: InputDecoration(labelText: t.commonNote, border: const OutlineInputBorder()),
            maxLines: 2,
          ),
          if ((_loai == LoaiGiaoDich.thu || _loai == LoaiGiaoDich.chi) && !_laGiaoDichNo)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(t.outOfPlanTitle),
              subtitle: Text(t.outOfPlanSubtitle),
              value: _ngoaiKeHoach,
              onChanged: (v) => setState(() => _ngoaiKeHoach = v),
            ),
          const SizedBox(height: 16),
          FilledButton.icon(onPressed: _luu, icon: const Icon(Icons.check), label: Text(t.commonSave)),
        ],
      ),
    );
  }

  Widget _dropdownVi(BuildContext context, String nhan, int? giaTri, List<Vi> ds, ValueChanged<int?> onChanged) {
    final t = AppLocalizations.of(context);
    final s = context.read<AppState>();
    return DropdownButtonFormField<int>(
      key: ValueKey('$nhan-$giaTri'),
      initialValue: ds.any((v) => v.id == giaTri) ? giaTri : null,
      isExpanded: true,
      decoration: InputDecoration(labelText: nhan, border: const OutlineInputBorder()),
      items: [
        for (final v in ds)
          DropdownMenuItem(
            value: v.id,
            child: Row(
              children: [
                Icon(iconVi(v.loai), size: 18),
                const SizedBox(width: 8),
                Flexible(child: Text(v.ten, overflow: TextOverflow.ellipsis)),
                const SizedBox(width: 8),
                Text(
                  v.loai.laThe ? t.walletDebtSuffix(tienGon(-s.soDu(v.id!))) : tienGon(s.soDu(v.id!)),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
      ],
      onChanged: onChanged,
    );
  }
}
