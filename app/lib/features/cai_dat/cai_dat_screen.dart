// Cài đặt: ví, danh mục, nạp kế hoạch gia đình, ngôn ngữ, dữ liệu (sao lưu, đặt lại), trợ giúp, giới thiệu.

import 'dart:io' show Platform, Process;

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:provider/provider.dart';

import '../../data/models.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../state/app_state.dart';
import '../../thong_tin_app.dart';
import '../../widgets/bieu_tuong.dart';
import '../../widgets/chung.dart';
import '../vi/vi_screen.dart';
import 'tro_giup_screen.dart';

class CaiDatScreen extends StatelessWidget {
  const CaiDatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: Text(t.settingsTitle)),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.account_balance_wallet_outlined),
            title: Text(t.settingsWalletTitle),
            subtitle: Text(t.settingsWalletSubtitle),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ViListScreen())),
          ),
          ListTile(
            leading: const Icon(Icons.category_outlined),
            title: Text(t.settingsCategoryTitle),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DanhMucScreen())),
          ),
          ListTile(
            leading: const Icon(Icons.family_restroom),
            title: Text(t.settingsFamilyPlanTitle),
            subtitle: Text(t.settingsFamilyPlanSubtitle),
            onTap: () => _napKeHoachGiaDinh(context),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.language_outlined),
            title: Text(t.settingsLanguageTitle),
            trailing: SegmentedButton<String>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: 'vi', label: Text(t.settingsLanguageVi)),
                ButtonSegment(value: 'en', label: Text(t.settingsLanguageEn)),
              ],
              selected: {s.ngonNgu},
              onSelectionChanged: (v) => s.doiNgonNgu(v.first),
            ),
          ),
          const Divider(),
          const _MucDuLieu(),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.help_outline),
            title: Text(t.settingsHelpTitle),
            subtitle: Text(t.settingsHelpSubtitle),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TroGiupScreen())),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(t.settingsAboutTitle),
            subtitle: Text('$tenApp $phienBan'),
            onTap: () => showAboutDialog(
              context: context,
              applicationName: tenApp,
              applicationVersion: phienBan,
              applicationIcon: const Icon(Icons.savings, size: 40),
              children: [
                Text(t.aboutAuthorLine(tacGia)),
                const Text(emailTacGia),
                const SizedBox(height: 8),
                Text('$congTac.'),
                const SizedBox(height: 8),
                Text(t.aboutDataLocalOnly),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _napKeHoachGiaDinh(BuildContext context) async {
    final t = AppLocalizations.of(context);
    final dongY = await xacNhan(context, t.familyPlanConfirmBody, dongY: t.familyPlanConfirmButton);
    if (!dongY || !context.mounted) return;
    final (soKhoan, soNo) = await context.read<AppState>().napKeHoachGiaDinh();
    if (!context.mounted) return;
    thongBao(
      context,
      soKhoan + soNo == 0 ? t.familyPlanNothingAdded : t.familyPlanAddedResult(soKhoan.toString(), soNo.toString()),
    );
  }
}

/// Thư mục dữ liệu, xoá bản sao lưu cũ, đặt lại dữ liệu hiện tại.
class _MucDuLieu extends StatefulWidget {
  const _MucDuLieu();

  @override
  State<_MucDuLieu> createState() => _MucDuLieuState();
}

class _MucDuLieuState extends State<_MucDuLieu> {
  late Future<List<String>> _banSaoLuu;

  @override
  void initState() {
    super.initState();
    _banSaoLuu = context.read<AppState>().dsBanSaoLuu();
  }

  void _taiLai() {
    final moi = context.read<AppState>().dsBanSaoLuu();
    setState(() {
      _banSaoLuu = moi;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.read<AppState>();
    final thuMuc = s.kho.thuMucDuLieu;
    final mauLoi = Theme.of(context).colorScheme.error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TieuDeMuc(t.settingsDataHeader),
        if (thuMuc != null)
          ListTile(
            leading: const Icon(Icons.folder_outlined),
            title: Text(t.settingsDataFolderTitle),
            subtitle: SelectableText(thuMuc),
            trailing: Platform.isWindows
                ? IconButton(
                    icon: const Icon(Icons.open_in_new),
                    tooltip: t.settingsDataFolderTitle,
                    onPressed: () => Process.run('explorer.exe', [thuMuc]),
                  )
                : null,
          ),
        FutureBuilder<List<String>>(
          future: _banSaoLuu,
          builder: (context, snap) {
            final ds = snap.data ?? const <String>[];
            return ListTile(
              leading: const Icon(Icons.delete_sweep_outlined),
              title: Text(t.settingsDeleteBackupsTitle),
              subtitle: Text(ds.isEmpty ? t.noBackups : t.settingsBackupCount(ds.length.toString())),
              enabled: ds.isNotEmpty,
              onTap: () => _xoaBanSaoLuu(ds.length),
            );
          },
        ),
        ListTile(
          leading: Icon(Icons.restart_alt, color: mauLoi),
          title: Text(t.settingsResetTitle, style: TextStyle(color: mauLoi)),
          subtitle: Text(t.settingsResetSubtitle),
          onTap: _datLai,
        ),
      ],
    );
  }

  Future<void> _xoaBanSaoLuu(int soBan) async {
    final t = AppLocalizations.of(context);
    final dongY = await xacNhan(
      context,
      t.deleteBackupsConfirmBody(soBan.toString()),
      tieuDe: t.deleteBackupsConfirmTitle,
      dongY: t.deleteBackupsConfirmButton,
      nguyHiem: true,
    );
    if (!dongY || !mounted) return;
    final daXoa = await context.read<AppState>().xoaBanSaoLuu();
    if (!mounted) return;
    _taiLai();
    thongBao(context, t.deleteBackupsDone(daXoa.toString()));
  }

  Future<void> _datLai() async {
    final t = AppLocalizations.of(context);
    final dongY = await xacNhan(
      context,
      t.resetConfirmBody,
      tieuDe: t.resetConfirmTitle,
      dongY: t.resetConfirmButton,
      nguyHiem: true,
    );
    if (!dongY || !mounted) return;
    final bak = await context.read<AppState>().datLaiDuLieu();
    if (!mounted) return;
    _taiLai();
    thongBao(context, bak == null ? t.resetDoneNoBackup : t.resetDone(p.basename(bak)));
  }
}

class DanhMucScreen extends StatelessWidget {
  const DanhMucScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(t.categoryTitle),
          bottom: TabBar(
            tabs: [
              Tab(text: t.txnTypeExpense),
              Tab(text: t.txnTypeIncome),
            ],
          ),
        ),
        floatingActionButton: Builder(
          builder: (c) => FloatingActionButton(
            heroTag: null,
            tooltip: t.categoryAddTooltip,
            onPressed: () => _sua(c, null, DefaultTabController.of(c).index == 0 ? HuongTien.chi : HuongTien.thu),
            child: const Icon(Icons.add),
          ),
        ),
        body: TabBarView(
          children: [
            for (final h in [HuongTien.chi, HuongTien.thu])
              ListView(
                padding: const EdgeInsets.only(bottom: 96),
                children: [
                  for (final d in s.danhMucTheo(h))
                    ListTile(
                      leading: Icon(iconDanhMuc(d), color: Color(d.mau)),
                      title: Text(d.ten),
                      onTap: () => _sua(context, d, h),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _sua(BuildContext context, DanhMuc? d, HuongTien huong) async {
    final t = AppLocalizations.of(context);
    final ten = TextEditingController(text: d?.ten ?? '');
    var bieuTuong = d?.bieuTuong ?? 'khac';
    var mau = d?.mau ?? mauGoiY.first;
    final s = context.read<AppState>();
    await showDialog<void>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setState) => AlertDialog(
          title: Text(
            d == null
                ? (huong == HuongTien.chi ? t.categoryAddTitleExpense : t.categoryAddTitleIncome)
                : t.categoryEditTitle,
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: ten,
                  autofocus: d == null,
                  decoration: InputDecoration(labelText: t.fieldName),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    for (final e in bieuTuongDanhMuc.entries)
                      IconButton(
                        isSelected: bieuTuong == e.key,
                        icon: Icon(e.value, color: Color(mau)),
                        style: IconButton.styleFrom(
                          backgroundColor: bieuTuong == e.key ? Color(mau).withValues(alpha: 0.2) : null,
                        ),
                        onPressed: () => setState(() => bieuTuong = e.key),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final m in mauGoiY)
                      GestureDetector(
                        onTap: () => setState(() => mau = m),
                        child: CircleAvatar(
                          radius: 14,
                          backgroundColor: Color(m),
                          child: mau == m ? const Icon(Icons.check, size: 16, color: Colors.white) : null,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            if (d != null)
              TextButton(
                onPressed: () async {
                  final ok = await s.xoaDanhMuc(d);
                  if (!c.mounted) return;
                  Navigator.pop(c);
                  if (!ok && context.mounted) thongBao(context, t.categoryInUse);
                },
                child: Text(t.commonDelete),
              ),
            TextButton(onPressed: () => Navigator.pop(c), child: Text(t.commonCancel)),
            FilledButton(
              onPressed: () async {
                if (ten.text.trim().isEmpty) return;
                await s.luuDanhMuc(
                  DanhMuc(id: d?.id, ten: ten.text.trim(), huong: huong, bieuTuong: bieuTuong, mau: mau),
                );
                if (c.mounted) Navigator.pop(c);
              },
              child: Text(t.commonSave),
            ),
          ],
        ),
      ),
    );
    ten.dispose();
  }
}
