// Ví: danh sách, thêm/sửa (tiền mặt, tài khoản, thẻ tín dụng, ví điện tử), chi tiết + lịch sử.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/dinh_dang.dart';
import '../../data/models.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../l10n/nhan.dart';
import '../../state/app_state.dart';
import '../../widgets/bieu_tuong.dart';
import '../../widgets/chung.dart';
import '../giao_dich/giao_dich_form.dart';
import '../giao_dich/giao_dich_screen.dart';

class ViListScreen extends StatelessWidget {
  const ViListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: Text(t.walletScreenTitle)),
      floatingActionButton: FloatingActionButton(
        heroTag: null,
        tooltip: t.addWalletTooltip,
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ViForm())),
        child: const Icon(Icons.add),
      ),
      body: ListView(
        children: [
          for (final v in s.vis)
            ListTile(
              leading: Icon(iconVi(v.loai)),
              title: Text(v.ten + (v.luuTru ? t.walletArchivedSuffix : '')),
              subtitle: Text(tenLoaiVi(context, v.loai)),
              trailing: v.loai.laThe ? TextTien(-s.soDu(v.id!), mau: mauNo) : TextTien(s.soDu(v.id!)),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ViChiTiet(viId: v.id!))),
            ),
        ],
      ),
    );
  }
}

class ViForm extends StatefulWidget {
  final Vi? sua;
  const ViForm({super.key, this.sua});

  @override
  State<ViForm> createState() => _ViFormState();
}

class _ViFormState extends State<ViForm> {
  late final TextEditingController _ten = TextEditingController(text: widget.sua?.ten ?? '');
  late final TextEditingController _ghiChu = TextEditingController(text: widget.sua?.ghiChu ?? '');
  late LoaiVi _loai = widget.sua?.loai ?? LoaiVi.taiKhoan;

  /// Người dùng nhập số dương; thẻ tín dụng lưu số âm (dư nợ).
  late int? _soDu = widget.sua == null
      ? null
      : (widget.sua!.loai.laThe ? -widget.sua!.soDuBanDau : widget.sua!.soDuBanDau);
  late int? _hanMuc = widget.sua?.hanMuc;
  late int? _ngaySaoKe = widget.sua?.ngaySaoKe;
  late int? _ngayHan = widget.sua?.ngayHanThanhToan;
  late final TextEditingController _lai = TextEditingController(
    text: widget.sua?.laiSuatNam == null ? '' : (widget.sua!.laiSuatNam! * 100).toString(),
  );
  late bool _luuTru = widget.sua?.luuTru ?? false;

  @override
  void dispose() {
    _ten.dispose();
    _ghiChu.dispose();
    _lai.dispose();
    super.dispose();
  }

  Future<void> _luu() async {
    final t = AppLocalizations.of(context);
    if (_ten.text.trim().isEmpty) {
      thongBao(context, t.errEnterWalletName);
      return;
    }
    final laThe = _loai.laThe;
    final lai = double.tryParse(_lai.text.replaceAll(',', '.'));
    final v = Vi(
      id: widget.sua?.id,
      ten: _ten.text.trim(),
      loai: _loai,
      soDuBanDau: laThe ? -(_soDu ?? 0) : (_soDu ?? 0),
      hanMuc: laThe ? _hanMuc : null,
      ngaySaoKe: laThe ? _ngaySaoKe : null,
      ngayHanThanhToan: laThe ? _ngayHan : null,
      laiSuatNam: laThe && lai != null ? lai / 100 : null,
      luuTru: _luuTru,
      ghiChu: _ghiChu.text.trim(),
    );
    await context.read<AppState>().luuVi(v);
    if (mounted) Navigator.pop(context);
  }

  Future<void> _xoa() async {
    final t = AppLocalizations.of(context);
    final s = context.read<AppState>();
    if (s.giaoDichCuaVi(widget.sua!.id!).isNotEmpty) {
      thongBao(context, t.walletHasTxnCannotDelete);
      return;
    }
    if (!await xacNhan(context, t.confirmDeleteWallet(widget.sua!.ten))) return;
    await s.xoaVi(widget.sua!);
    if (mounted) {
      Navigator.of(context)
        ..pop()
        ..pop();
    }
  }

  Widget _chonNgayTrongThang(BuildContext context, String nhan, int? giaTri, ValueChanged<int?> onChanged) {
    final t = AppLocalizations.of(context);
    return DropdownButtonFormField<int>(
      initialValue: giaTri,
      decoration: InputDecoration(labelText: nhan, border: const OutlineInputBorder()),
      items: [for (var i = 1; i <= 31; i++) DropdownMenuItem(value: i, child: Text(t.dayOrdinal(i.toString())))],
      onChanged: onChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final laThe = _loai.laThe;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.sua == null ? t.walletFormTitleAdd : t.walletFormTitleEdit),
        actions: [
          if (widget.sua != null)
            IconButton(icon: const Icon(Icons.delete_outline), tooltip: t.commonDelete, onPressed: _xoa),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<LoaiVi>(
            initialValue: _loai,
            isExpanded: true,
            decoration: InputDecoration(labelText: t.walletTypeLabel, border: const OutlineInputBorder()),
            items: [
              for (final l in LoaiVi.values)
                DropdownMenuItem(
                  value: l,
                  child: Row(
                    children: [
                      Icon(iconVi(l), size: 18),
                      const SizedBox(width: 8),
                      Expanded(child: Text(tenLoaiVi(context, l), overflow: TextOverflow.ellipsis)),
                    ],
                  ),
                ),
            ],
            onChanged: (l) => setState(() => _loai = l ?? _loai),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _ten,
            decoration: InputDecoration(
              labelText: t.walletNameLabel,
              hintText: laThe ? t.walletNameHintCard : t.walletNameHintAccount,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          ONhapTien(
            nhan: laThe ? t.currentDebtLabel : t.currentBalanceLabel,
            giaTri: _soDu,
            onChanged: (v) => _soDu = v,
          ),
          if (laThe) ...[
            const SizedBox(height: 12),
            ONhapTien(nhan: t.creditLimitLabel, giaTri: _hanMuc, onChanged: (v) => _hanMuc = v),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _chonNgayTrongThang(
                    context,
                    t.statementDateLabel,
                    _ngaySaoKe,
                    (v) => setState(() => _ngaySaoKe = v),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _chonNgayTrongThang(
                    context,
                    t.paymentDueDateLabel,
                    _ngayHan,
                    (v) => setState(() => _ngayHan = v),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _lai,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: t.cardInterestRateLabel,
                suffixText: t.perYearSuffix,
                border: const OutlineInputBorder(),
              ),
            ),
          ],
          const SizedBox(height: 12),
          TextField(
            controller: _ghiChu,
            decoration: InputDecoration(labelText: t.commonNote, border: const OutlineInputBorder()),
          ),
          if (widget.sua != null)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(t.archiveTitle),
              subtitle: Text(t.archiveSubtitle),
              value: _luuTru,
              onChanged: (v) => setState(() => _luuTru = v),
            ),
          const SizedBox(height: 16),
          FilledButton.icon(onPressed: _luu, icon: const Icon(Icons.check), label: Text(t.commonSave)),
        ],
      ),
    );
  }
}

class ViChiTiet extends StatelessWidget {
  final int viId;
  const ViChiTiet({super.key, required this.viId});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    final v = s.vi(viId);
    if (v == null) return const Scaffold();
    final soDu = s.soDu(viId);
    final ds = s.giaoDichCuaVi(viId);
    return Scaffold(
      appBar: AppBar(
        title: Text(v.ten),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: t.walletEditTooltip,
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ViForm(sua: v))),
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
                  Text(v.loai.laThe ? t.cardDebtLabel : t.balanceLabel),
                  TextTien(
                    v.loai.laThe ? -soDu : soDu,
                    style: Theme.of(context).textTheme.headlineMedium,
                    mau: v.loai.laThe ? mauNo : null,
                  ),
                  if (v.loai.laThe && v.hanMuc != null) ...[
                    const SizedBox(height: 8),
                    ThanhTienDo(v.hanMuc! == 0 ? 0 : -soDu / v.hanMuc!),
                    const SizedBox(height: 4),
                    Text(t.creditLimitLine(tien(v.hanMuc!), tien(v.hanMuc! + soDu))),
                  ],
                  if (v.loai.laThe && (v.ngaySaoKe != null || v.ngayHanThanhToan != null))
                    Text(
                      [
                        if (v.ngaySaoKe != null) t.statementDay(v.ngaySaoKe.toString()),
                        if (v.ngayHanThanhToan != null) t.paymentDueDay(v.ngayHanThanhToan.toString()),
                        if (v.laiSuatNam != null) t.interestPerYear((v.laiSuatNam! * 100).toStringAsFixed(1)),
                      ].join(' · '),
                    ),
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
                FilledButton.tonalIcon(
                  icon: const Icon(Icons.swap_horiz),
                  label: Text(v.loai.laThe ? t.payCardButton : t.transferMoneyButton),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => v.loai.laThe
                          ? GiaoDichForm(
                              loai: LoaiGiaoDich.chuyen,
                              viId: s.viDangDung.where((x) => x.loai == LoaiVi.taiKhoan).firstOrNull?.id,
                              viDichId: viId,
                              soTien: soDu < 0 ? -soDu : null,
                            )
                          : GiaoDichForm(loai: LoaiGiaoDich.chuyen, viId: viId),
                    ),
                  ),
                ),
                FilledButton.tonalIcon(
                  icon: const Icon(Icons.tune),
                  label: Text(t.adjustBalanceButton),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => GiaoDichForm(loai: LoaiGiaoDich.dieuChinh, viId: viId),
                    ),
                  ),
                ),
              ],
            ),
          ),
          TieuDeMuc(t.historyTitle),
          if (ds.isEmpty) TrangThaiTrong(icon: Icons.history, noiDung: t.walletHistoryEmpty),
          for (final g in ds) DongGiaoDich(g, hienNgayGd: true),
        ],
      ),
    );
  }
}
