import 'dart:convert';
import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart' show getDatabasesPath;

const _loaiAnhMucTieu = XTypeGroup(label: 'Ảnh', extensions: ['jpg', 'jpeg', 'png', 'webp', 'gif']);

// Windows: hộp chọn ảnh của hệ điều hành (System.Windows.Forms.OpenFileDialog) gọi qua PowerShell.
// Cố ý không dùng plugin file_selector trên Windows: plugin native bắt buộc bật Developer Mode (symlink).
// Android vẫn dùng file_selector như cũ.
const _kichBanChonAnh = r'''
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
Add-Type -AssemblyName System.Windows.Forms
$owner = New-Object System.Windows.Forms.Form
$owner.TopMost = $true
$d = New-Object System.Windows.Forms.OpenFileDialog
$d.Title = 'Chọn hình / Choose image'
$d.Filter = 'Ảnh / Images (*.jpg;*.jpeg;*.png;*.webp;*.gif)|*.jpg;*.jpeg;*.png;*.webp;*.gif'
if ($d.ShowDialog($owner) -eq [System.Windows.Forms.DialogResult]::OK) { Write-Output $d.FileName }
''';

/// Mở hộp chọn ảnh, trả về đường dẫn file đã chọn (null nếu huỷ hoặc nền tảng chưa hỗ trợ).
Future<String?> _chonTapTinAnh() async {
  if (!Platform.isWindows) {
    final chon = await openFile(acceptedTypeGroups: [_loaiAnhMucTieu]);
    return chon?.path;
  }
  // -EncodedCommand nhận Base64 của chuỗi UTF-16LE, tránh lỗi dấu nháy và tiếng Việt.
  final bytes = <int>[
    for (final u in _kichBanChonAnh.codeUnits) ...[u & 0xFF, u >> 8],
  ];
  final kq = await Process.run('powershell.exe', [
    '-NoProfile',
    '-NonInteractive',
    '-STA',
    '-WindowStyle',
    'Hidden',
    '-EncodedCommand',
    base64.encode(bytes),
  ], stdoutEncoding: utf8);
  if (kq.exitCode != 0) return null;
  final duongDan = (kq.stdout as String).trim();
  return duongDan.isEmpty ? null : duongDan;
}

/// Thư mục lưu ảnh mục tiêu, cạnh file CSDL (Windows: %APPDATA%\QuanLyTien; Android: thư mục databases của app).
/// Cố ý không dùng path_provider để bản Windows không phải kéo thêm plugin native (cần symlink).
Future<String> _thuMucAnhMucTieu() async {
  final goc = Platform.isWindows
      ? p.join(Platform.environment['APPDATA'] ?? '.', 'QuanLyTien')
      : await getDatabasesPath();
  return p.join(goc, 'muc_tieu');
}

Future<String?> chonVaLuuAnhMucTieu() async {
  final chon = await _chonTapTinAnh();
  if (chon == null) return null;

  final thuMuc = Directory(await _thuMucAnhMucTieu());
  await thuMuc.create(recursive: true);

  var phanMoRong = p.extension(chon).toLowerCase();
  if (!['.jpg', '.jpeg', '.png', '.webp', '.gif'].contains(phanMoRong)) phanMoRong = '.img';
  final dich = p.join(thuMuc.path, 'muc_tieu_${DateTime.now().microsecondsSinceEpoch}$phanMoRong');
  await File(chon).copy(dich);
  return dich;
}

Future<void> xoaAnhMucTieu(String? duongDan) async {
  if (duongDan == null || duongDan.isEmpty) return;
  final thuMuc = p.normalize(p.absolute(await _thuMucAnhMucTieu()));
  final tapTin = p.normalize(p.absolute(duongDan));
  if (!p.isWithin(thuMuc, tapTin)) return;
  final f = File(tapTin);
  if (await f.exists()) await f.delete();
}
