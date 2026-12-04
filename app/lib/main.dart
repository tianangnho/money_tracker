// Money Tracker — quản lý tiền cá nhân.
// Tác giả: Hoang Nguyen <hoangmechatronics@gmail.com>, cộng tác cùng Claude (Anthropic).

import 'package:flutter/material.dart';

import 'app.dart';
import 'data/kho.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final kho = await KhoSqlite.mo();
  runApp(MoneyTrackerApp(kho: kho));
}
