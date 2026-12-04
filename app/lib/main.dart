// Money Tracker — quản lý tiền cá nhân.
// Tác giả: Hoang Nguyen <hoangmechatronics@gmail.com>, cộng tác cùng Claude (Anthropic).

import 'package:flutter/material.dart';

import 'app.dart';
import 'data/kho.dart';
import 'features/loi_csdl/man_hinh_loi_csdl.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _moApp();
}

/// Mở CSDL rồi chạy app. Lỗi thì vẫn hiện giao diện (màn hình lỗi) thay vì chạy ngầm không lên gì.
Future<void> _moApp() async {
  try {
    final kho = await KhoSqlite.mo();
    runApp(MoneyTrackerApp(kho: kho));
  } catch (loi, vet) {
    debugPrint('Không mở được CSDL: $loi\n$vet');
    String? thuMuc;
    try {
      thuMuc = await KhoSqlite.thuMucMacDinh();
    } catch (_) {}
    runApp(ManHinhLoiCsdl(loi: loi, thuMuc: thuMuc, thuLai: _moApp));
  }
}
