import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/dinh_dang.dart';
import '../../data/models.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../l10n/nhan.dart';
import '../../state/app_state.dart';
import '../../widgets/chung.dart';

class TaiSanScreen extends StatelessWidget {
  const TaiSanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: Text(t.assetScreenTitle)),
      floatingActionButton: FloatingActionButton(
        heroTag: null,
        tooltip: t.addAssetTooltip,
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TaiSanForm())),
        child: const Icon(Icons.add),
      ),
      body: s.taiSans.isEmpty
          ? TrangThaiTrong(icon: Icons.account_balance, noiDung: t.assetEmptyState)
          : ListView(
              padding: const EdgeInsets.only(bottom: 96),
              children: [
                Card(
                  margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: ListTile(
                    title: Text(t.assetTotalValueTitle),
                    subtitle: Text(t.assetTotalValueSubtitle),
                    trailing: TextTien(s.tongTaiSanTichLuyVnd, style: Theme.of(context).textTheme.titleLarge),
                  ),
                ),
                for (final loai in LoaiTaiSan.values)
                  if (s.taiSanTheoLoai(loai).isNotEmpty) ...[
                    TieuDeMuc(tenLoaiTaiSan(context, loai)),
                    for (final ts in s.taiSanTheoLoai(loai))
                      Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        child: ListTile(
                          leading: CircleAvatar(child: Icon(_bieuTuong(loai))),
                          title: Text(ts.ten),
                          subtitle: Text(
                            loai == LoaiTaiSan.tienMat
                                ? tenLoaiTaiSan(context, loai)
                                : '${_soLuong(ts.soLuong)} ${ts.donVi} × ${tien(ts.giaMoiDonViVnd)}/${ts.donVi}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: TextTien(ts.giaTriVnd, style: const TextStyle(fontWeight: FontWeight.bold)),
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TaiSanForm(sua: ts))),
                        ),
                      ),
                  ],
              ],
            ),
    );
  }

  static String _soLuong(double n) => n == n.roundToDouble() ? n.toStringAsFixed(0) : n.toString();

  static IconData _bieuTuong(LoaiTaiSan loai) => switch (loai) {
    LoaiTaiSan.vang => Icons.workspace_premium_outlined,
    LoaiTaiSan.usd => Icons.currency_exchange,
    LoaiTaiSan.datDai => Icons.landscape_outlined,
    LoaiTaiSan.chungKhoan => Icons.show_chart,
    LoaiTaiSan.tienMat => Icons.payments_outlined,
  };
}

class TaiSanForm extends StatefulWidget {
  final TaiSan? sua;
  final LoaiTaiSan? loai;
  const TaiSanForm({super.key, this.sua, this.loai});

  @override
  State<TaiSanForm> createState() => _TaiSanFormState();
}

class _TaiSanFormState extends State<TaiSanForm> {
  late final _ten = TextEditingController(text: widget.sua?.ten ?? '');
  late final _soLuong = TextEditingController(text: widget.sua?.soLuong.toString() ?? '');
  late final _donVi = TextEditingController(text: widget.sua?.donVi ?? '');
  late LoaiTaiSan _loai = widget.sua?.loai ?? widget.loai ?? LoaiTaiSan.vang;
  int? _giaMoiDonVi;

  @override
  void initState() {
    super.initState();
    _giaMoiDonVi = widget.sua?.giaMoiDonViVnd;
    if (_donVi.text.isEmpty) _donVi.text = _loai.donViMacDinh;
  }

  @override
  void dispose() {
    _ten.dispose();
    _soLuong.dispose();
    _donVi.dispose();
    super.dispose();
  }

  double? _docSoLuong() => double.tryParse(_soLuong.text.trim().replaceAll(',', '.'));

  bool get _laTienMat => _loai == LoaiTaiSan.tienMat;

  Future<void> _luu() async {
    final t = AppLocalizations.of(context);
    // Tiền mặt chỉ nhập số tiền: lưu thành 1 × số tiền.
    final soLuong = _laTienMat ? 1.0 : _docSoLuong();
    if (_ten.text.trim().isEmpty || soLuong == null || soLuong <= 0 || _giaMoiDonVi == null || _giaMoiDonVi! <= 0) {
      thongBao(context, t.errAssetFields);
      return;
    }
    await context.read<AppState>().luuTaiSan(
      TaiSan(
        id: widget.sua?.id,
        ten: _ten.text.trim(),
        loai: _loai,
        soLuong: soLuong,
        donVi: _laTienMat || _donVi.text.trim().isEmpty ? _loai.donViMacDinh : _donVi.text.trim(),
        giaMoiDonViVnd: _giaMoiDonVi!,
      ),
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final donViCu = _loai.donViMacDinh;
    final giaTri = (_laTienMat ? 1 : (_docSoLuong() ?? 0)) * (_giaMoiDonVi ?? 0);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.sua == null ? t.assetFormTitleAdd : t.assetFormTitleEdit),
        actions: [
          if (widget.sua != null)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: t.assetDeleteTooltip,
              onPressed: () async {
                if (!await xacNhan(context, t.confirmDeleteAsset(widget.sua!.ten))) return;
                if (!context.mounted) return;
                await context.read<AppState>().xoaTaiSan(widget.sua!);
                if (context.mounted) Navigator.pop(context);
              },
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<LoaiTaiSan>(
            initialValue: _loai,
            decoration: InputDecoration(labelText: t.assetTypeLabel, border: const OutlineInputBorder()),
            items: [
              for (final l in LoaiTaiSan.values) DropdownMenuItem(value: l, child: Text(tenLoaiTaiSan(context, l))),
            ],
            onChanged: (v) => setState(() {
              if (_donVi.text == _loai.donViMacDinh) _donVi.text = (v ?? _loai).donViMacDinh;
              _loai = v ?? _loai;
            }),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _ten,
            decoration: InputDecoration(
              labelText: t.assetNameLabel,
              hintText: t.assetNameHint,
              border: const OutlineInputBorder(),
            ),
          ),
          if (!_laTienMat) ...[
            const SizedBox(height: 12),
            TextField(
              controller: _soLuong,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: t.quantityLabel, border: const OutlineInputBorder()),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _donVi,
              decoration: InputDecoration(
                labelText: t.unitLabel,
                hintText: donViCu,
                border: const OutlineInputBorder(),
              ),
            ),
          ],
          const SizedBox(height: 12),
          ONhapTien(
            nhan: _laTienMat
                ? t.cashAmountLabel
                : (_loai == LoaiTaiSan.usd ? t.exchangeRateLabel : t.pricePerUnitLabel),
            giaTri: _giaMoiDonVi,
            onChanged: (v) => setState(() => _giaMoiDonVi = v),
          ),
          if (!_laTienMat) ...[
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                title: Text(t.convertedValueTitle),
                subtitle: Text(
                  '${TaiSanScreen._soLuong(_docSoLuong() ?? 0)} ${_donVi.text.isEmpty ? donViCu : _donVi.text} × ${tien(_giaMoiDonVi ?? 0)}',
                ),
                trailing: TextTien(giaTri.round(), style: Theme.of(context).textTheme.titleMedium),
              ),
            ),
          ],
          const SizedBox(height: 16),
          FilledButton.icon(onPressed: _luu, icon: const Icon(Icons.check), label: Text(t.commonSave)),
        ],
      ),
    );
  }
}
