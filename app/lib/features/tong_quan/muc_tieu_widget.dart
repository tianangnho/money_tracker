import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../state/app_state.dart';
import '../../widgets/chung.dart';
import 'anh_co_san.dart';
import 'goal_image_service.dart';

class MucTieuMuc extends StatelessWidget {
  const MucTieuMuc({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final ds = context.watch<AppState>().mucTieux;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(t.goalSectionTitle, style: Theme.of(context).textTheme.titleLarge)),
              FilledButton.tonalIcon(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MucTieuForm())),
                icon: const Icon(Icons.add),
                label: Text(t.addGoalButton),
              ),
            ],
          ),
          const SizedBox(height: 4),
          if (ds.isEmpty)
            Card(
              child: Padding(padding: const EdgeInsets.all(16), child: Text(t.goalEmptyState)),
            )
          else
            for (final m in ds)
              Card(
                margin: const EdgeInsets.symmetric(vertical: 4),
                child: ListTile(
                  leading: AnhMucTieu(path: m.duongDanAnh, kichThuoc: 56),
                  title: Text(m.ten, maxLines: 2, overflow: TextOverflow.ellipsis),
                  trailing: Wrap(
                    spacing: 0,
                    children: [
                      IconButton(
                        tooltip: t.editGoalTooltip,
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () =>
                            Navigator.push(context, MaterialPageRoute(builder: (_) => MucTieuForm(sua: m))),
                      ),
                      IconButton(
                        tooltip: t.deleteGoalTooltip,
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () async {
                          if (!await xacNhan(context, t.confirmDeleteGoal(m.ten))) return;
                          if (!context.mounted) return;
                          await context.read<AppState>().xoaMucTieu(m);
                          await xoaAnhMucTieu(m.duongDanAnh);
                        },
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

class MucTieuForm extends StatefulWidget {
  final MucTieu? sua;
  const MucTieuForm({super.key, this.sua});

  @override
  State<MucTieuForm> createState() => _MucTieuFormState();
}

class _MucTieuFormState extends State<MucTieuForm> {
  late final _ten = TextEditingController(text: widget.sua?.ten ?? '');
  String? _duongDanAnh;
  bool _anhMoi = false;
  bool _daLuu = false;
  List<String> _dsAnh = const [];

  @override
  void initState() {
    super.initState();
    _duongDanAnh = widget.sua?.duongDanAnh;
    dsAnhCoSan().then((ds) {
      if (mounted) setState(() => _dsAnh = ds);
    });
  }

  /// Nút < (buoc = -1) và > (buoc = 1): đổi sang hình có sẵn trước / sau trong assets/images.
  void _doiAnh(int buoc) {
    if (_dsAnh.isEmpty) return;
    final hienTai = assetCua(_duongDanAnh) ?? (_duongDanAnh == null ? anhMacDinh : null);
    var i = hienTai == null ? -1 : _dsAnh.indexOf(hienTai);
    // Đang dùng hình tự chọn: > về hình đầu, < về hình cuối.
    if (i < 0) i = buoc > 0 ? -1 : 0;
    final moi = _dsAnh[(i + buoc) % _dsAnh.length];
    if (_anhMoi) unawaited(xoaAnhMucTieu(_duongDanAnh));
    setState(() {
      _duongDanAnh = maAnhCoSan(moi);
      _anhMoi = false;
    });
  }

  @override
  void dispose() {
    _ten.dispose();
    if (_anhMoi && !_daLuu) unawaited(xoaAnhMucTieu(_duongDanAnh));
    super.dispose();
  }

  Future<void> _chonAnh() async {
    final path = await chonVaLuuAnhMucTieu();
    if (path == null) return;
    if (!mounted) {
      unawaited(xoaAnhMucTieu(path));
      return;
    }
    if (_anhMoi) unawaited(xoaAnhMucTieu(_duongDanAnh));
    setState(() {
      _duongDanAnh = path;
      _anhMoi = true;
    });
  }

  Future<void> _luu() async {
    final t = AppLocalizations.of(context);
    if (_ten.text.trim().isEmpty) {
      thongBao(context, t.errEnterGoalName);
      return;
    }
    await context.read<AppState>().luuMucTieu(
      MucTieu(id: widget.sua?.id, ten: _ten.text.trim(), duongDanAnh: _duongDanAnh),
    );
    _daLuu = true;
    if (widget.sua?.duongDanAnh != _duongDanAnh) {
      await xoaAnhMucTieu(widget.sua?.duongDanAnh);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(widget.sua == null ? t.goalFormTitleAdd : t.goalFormTitleEdit)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton.filledTonal(
                tooltip: t.previousImageTooltip,
                icon: const Icon(Icons.chevron_left),
                onPressed: _dsAnh.isEmpty ? null : () => _doiAnh(-1),
              ),
              const SizedBox(width: 12),
              AnhMucTieu(path: _duongDanAnh, kichThuoc: 144),
              const SizedBox(width: 12),
              IconButton.filledTonal(
                tooltip: t.nextImageTooltip,
                icon: const Icon(Icons.chevron_right),
                onPressed: _dsAnh.isEmpty ? null : () => _doiAnh(1),
              ),
            ],
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _chonAnh,
            icon: const Icon(Icons.image_outlined),
            label: Text(t.chooseImageButton),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _ten,
            autofocus: true,
            decoration: InputDecoration(
              labelText: t.goalNameLabel,
              hintText: t.goalNameHint,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(onPressed: _luu, icon: const Icon(Icons.check), label: Text(t.commonSave)),
        ],
      ),
    );
  }
}
