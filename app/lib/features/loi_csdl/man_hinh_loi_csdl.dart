// Màn hình hiện khi không mở được CSDL — thay vì app chạy ngầm mà không lên giao diện.
// Chưa đọc được thiết lập ngôn ngữ (nằm trong CSDL) nên chữ viết song ngữ Việt / Anh.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

import '../../data/kho.dart';
import '../../thong_tin_app.dart';

class ManHinhLoiCsdl extends StatelessWidget {
  final Object loi;
  final String? thuMuc;

  /// Thử mở lại CSDL (sau khi người dùng đã khôi phục file).
  final VoidCallback thuLai;

  const ManHinhLoiCsdl({super.key, required this.loi, required this.thuMuc, required this.thuLai});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: tenApp,
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: ThemeData(colorSchemeSeed: const Color(0xFF00796B), useMaterial3: true),
      darkTheme: ThemeData(
        colorSchemeSeed: const Color(0xFF00796B),
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      home: _NoiDung(loi: loi, thuMuc: thuMuc, thuLai: thuLai),
    );
  }
}

class _NoiDung extends StatelessWidget {
  final Object loi;
  final String? thuMuc;
  final VoidCallback thuLai;
  const _NoiDung({required this.loi, required this.thuMuc, required this.thuLai});

  List<File> _banSaoLuu() {
    final dir = thuMuc == null ? null : Directory(thuMuc!);
    if (dir == null || !dir.existsSync()) return const [];
    try {
      return dir.listSync().whereType<File>().where((f) => laBanSaoLuu(f.path)).toList()
        ..sort((a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()));
    } catch (_) {
      return const [];
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final moiHon = loi is CsdlMoiHonApp;
    final bak = _banSaoLuu();
    final tieuDe = Theme.of(context).textTheme.titleMedium;

    return Scaffold(
      appBar: AppBar(title: const Text('Không mở được dữ liệu / Cannot open data')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: cs.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.error_outline, size: 36, color: cs.onErrorContainer),
                  const SizedBox(height: 8),
                  if (moiHon) ...[
                    Text(
                      'Dữ liệu được tạo bởi bản app mới hơn, hãy cập nhật app.',
                      style: TextStyle(fontWeight: FontWeight.bold, color: cs.onErrorContainer),
                    ),
                    Text(
                      'The data was created by a newer version of the app. Please update the app.',
                      style: TextStyle(color: cs.onErrorContainer),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'CSDL phiên bản ${(loi as CsdlMoiHonApp).phienBanTep}, '
                      'bản $phienBan này chỉ đọc được đến phiên bản $phienBanCsdl.',
                      style: TextStyle(color: cs.onErrorContainer),
                    ),
                  ] else ...[
                    Text(
                      'App không mở được file dữ liệu. Dữ liệu chưa bị xoá.',
                      style: TextStyle(fontWeight: FontWeight.bold, color: cs.onErrorContainer),
                    ),
                    Text(
                      'The app could not open its data file. Nothing has been deleted.',
                      style: TextStyle(color: cs.onErrorContainer),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text('Chi tiết lỗi / Error details', style: tieuDe),
          const SizedBox(height: 4),
          SelectableText('$loi', style: const TextStyle(fontFamily: 'monospace', fontSize: 12)),
          const SizedBox(height: 16),
          Text('Thư mục dữ liệu / Data folder', style: tieuDe),
          const SizedBox(height: 4),
          SelectableText(thuMuc ?? '?'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (thuMuc != null && Platform.isWindows)
                FilledButton.icon(
                  icon: const Icon(Icons.folder_open),
                  label: const Text('Mở thư mục dữ liệu / Open data folder'),
                  onPressed: () => Process.run('explorer.exe', [thuMuc!]),
                ),
              if (thuMuc != null)
                OutlinedButton.icon(
                  icon: const Icon(Icons.copy),
                  label: const Text('Chép đường dẫn / Copy path'),
                  onPressed: () => Clipboard.setData(ClipboardData(text: thuMuc!)),
                ),
              OutlinedButton.icon(
                icon: const Icon(Icons.refresh),
                label: const Text('Thử lại / Retry'),
                onPressed: thuLai,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text('Khôi phục từ bản sao lưu / Restore from a backup', style: tieuDe),
          const SizedBox(height: 4),
          if (moiHon)
            const _Dong(
              'Cách tốt nhất là cài bản app mới hơn: dữ liệu giữ nguyên. Chỉ khôi phục bản .bak nếu chấp nhận '
              'mất phần dữ liệu ghi sau thời điểm sao lưu.',
            ),
          const _Dong('1. Đóng app. / Close the app.'),
          const _Dong('2. Mở thư mục dữ liệu ở trên. / Open the data folder above.'),
          const _Dong(
            '3. Đổi tên $tenTapTinCsdl thành money_tracker.loi.db (giữ lại để kiểm tra sau). '
            '/ Rename $tenTapTinCsdl to money_tracker.loi.db (keep it for checking).',
          ),
          const _Dong(
            '4. Chọn bản .bak mới nhất (xem danh sách dưới), chép rồi đổi tên bản chép thành $tenTapTinCsdl. '
            '/ Copy the newest .bak file and rename the copy to $tenTapTinCsdl.',
          ),
          const _Dong('5. Mở lại app (hoặc bấm Thử lại). / Reopen the app (or press Retry).'),
          const SizedBox(height: 8),
          if (bak.isEmpty)
            const Text('Chưa có bản sao lưu nào. / No backup files found.')
          else
            for (final f in bak)
              ListTile(
                dense: true,
                leading: const Icon(Icons.history),
                title: Text(p.basename(f.path)),
                subtitle: Text('${f.lastModifiedSync()}'.split('.').first),
              ),
        ],
      ),
    );
  }
}

class _Dong extends StatelessWidget {
  final String text;
  const _Dong(this.text);

  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: Text(text));
}
