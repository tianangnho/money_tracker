// Test nâng cấp CSDL thật (SQLite qua FFI): dựng CSDL ở từng phiên bản cũ rồi mở bằng app hiện tại.
// Thêm phiên bản mới: thêm cấu trúc của bản cũ nhất còn thiếu vào _cauTrucTheoPhienBan.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:money_tracker/data/kho.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart' show Sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Cấu trúc bảng đúng như các bản app cũ đã tạo.
const _banDau = [
  '''CREATE TABLE vi (
    id INTEGER PRIMARY KEY AUTOINCREMENT, ten TEXT NOT NULL, loai TEXT NOT NULL,
    so_du_ban_dau INTEGER NOT NULL DEFAULT 0, han_muc INTEGER, ngay_sao_ke INTEGER, ngay_han_tt INTEGER,
    lai_suat_nam REAL, luu_tru INTEGER NOT NULL DEFAULT 0, ghi_chu TEXT NOT NULL DEFAULT '')''',
  '''CREATE TABLE danh_muc (
    id INTEGER PRIMARY KEY AUTOINCREMENT, ten TEXT NOT NULL, huong TEXT NOT NULL,
    bieu_tuong TEXT NOT NULL DEFAULT 'khac', mau INTEGER NOT NULL)''',
  '''CREATE TABLE giao_dich (
    id INTEGER PRIMARY KEY AUTOINCREMENT, loai TEXT NOT NULL, so_tien INTEGER NOT NULL, ngay TEXT NOT NULL,
    vi_id INTEGER NOT NULL, vi_dich_id INTEGER, phi INTEGER NOT NULL DEFAULT 0, danh_muc_id INTEGER,
    ghi_chu TEXT NOT NULL DEFAULT '', ngoai_ke_hoach INTEGER NOT NULL DEFAULT 0, no_id INTEGER,
    vai_tro_no TEXT, su_kien_id INTEGER)''',
  'CREATE INDEX idx_giao_dich_ngay ON giao_dich(ngay)',
  '''CREATE TABLE no (
    id INTEGER PRIMARY KEY AUTOINCREMENT, ten TEXT NOT NULL, loai TEXT NOT NULL,
    doi_tac TEXT NOT NULL DEFAULT '', so_tien_goc INTEGER NOT NULL, ngay_vay TEXT NOT NULL, han_tra TEXT,
    lai_suat_nam REAL, tra_toi_thieu INTEGER, ghi_chu TEXT NOT NULL DEFAULT '', tat_toan INTEGER NOT NULL DEFAULT 0)''',
  '''CREATE TABLE khoan_ke_hoach (
    id INTEGER PRIMARY KEY AUTOINCREMENT, ten TEXT NOT NULL, huong TEXT NOT NULL, danh_muc_id INTEGER,
    so_tien INTEGER NOT NULL, chu_ky TEXT NOT NULL, ngay_bat_dau TEXT NOT NULL, ngay_ket_thuc TEXT,
    ghi_chu TEXT NOT NULL DEFAULT '')''',
  '''CREATE TABLE su_kien (
    id INTEGER PRIMARY KEY AUTOINCREMENT, ten TEXT NOT NULL, loai TEXT NOT NULL, kieu_lich TEXT NOT NULL,
    ngay INTEGER NOT NULL, thang INTEGER NOT NULL, nam_goc INTEGER, hang_nam INTEGER NOT NULL DEFAULT 1,
    nam INTEGER, huong TEXT NOT NULL, danh_muc_id INTEGER, so_tien_du_kien INTEGER NOT NULL DEFAULT 0,
    nguoi_lien_quan TEXT NOT NULL DEFAULT '', ghi_chu TEXT NOT NULL DEFAULT '', bat INTEGER NOT NULL DEFAULT 1)''',
];

const _len3 = [
  'ALTER TABLE giao_dich ADD COLUMN khoan_id INTEGER',
  'ALTER TABLE giao_dich ADD COLUMN nguon_key TEXT',
  'ALTER TABLE giao_dich ADD COLUMN hoan_tat INTEGER NOT NULL DEFAULT 1',
  'CREATE UNIQUE INDEX idx_giao_dich_nguon_key ON giao_dich(nguon_key)',
  'ALTER TABLE khoan_ke_hoach ADD COLUMN vi_id INTEGER',
  'ALTER TABLE su_kien ADD COLUMN vi_id INTEGER',
  'CREATE TABLE muc_tieu (id INTEGER PRIMARY KEY AUTOINCREMENT, ten TEXT NOT NULL, duong_dan_anh TEXT)',
  "CREATE TABLE cai_dat (id INTEGER PRIMARY KEY CHECK (id = 1), ngon_ngu TEXT NOT NULL DEFAULT 'vi', ngay_tao_gd_den TEXT)",
];

const _len4 = [
  '''CREATE TABLE tai_san (id INTEGER PRIMARY KEY AUTOINCREMENT, ten TEXT NOT NULL, loai TEXT NOT NULL,
    so_luong REAL NOT NULL, don_vi TEXT NOT NULL, gia_moi_don_vi_vnd INTEGER NOT NULL)''',
];

List<String> _cauTrucTheoPhienBan(int v) => [
  ..._banDau,
  if (v >= 3) ..._len3,
  if (v >= 4) ..._len4,
];

/// Cột phải có sau khi nâng cấp xong.
const _cotPhaiCo = {
  'giao_dich': ['khoan_id', 'nguon_key', 'hoan_tat'],
  'khoan_ke_hoach': ['vi_id'],
  'su_kien': ['vi_id'],
  'muc_tieu': ['ten', 'duong_dan_anh'],
  'cai_dat': ['ngon_ngu', 'ngay_tao_gd_den'],
  'tai_san': ['gia_moi_don_vi_vnd'],
};

late Directory _tmp;

String get _duongDan => p.join(_tmp.path, tenTapTinCsdl);

/// Dựng CSDL có cấu trúc của bản [cauTruc] nhưng ghi user_version = [ghiPhienBan].
Future<void> _dung({required int cauTruc, int? ghiPhienBan, bool coKhoan = true}) async {
  final db = await databaseFactoryFfi.openDatabase(_duongDan);
  for (final sql in _cauTrucTheoPhienBan(cauTruc)) {
    await db.execute(sql);
  }
  await db.insert('vi', {'ten': 'Ví cũ', 'loai': 'tien_mat', 'so_du_ban_dau': 500});
  await db.insert('giao_dich', {'loai': 'chi', 'so_tien': 30000, 'ngay': '2026-01-02', 'vi_id': 1});
  if (coKhoan) {
    await db.insert('khoan_ke_hoach', {
      'ten': 'Khoản riêng',
      'huong': 'chi',
      'so_tien': 1000,
      'chu_ky': 'thang',
      'ngay_bat_dau': '2026-01-01',
    });
  }
  await db.execute('PRAGMA user_version = ${ghiPhienBan ?? cauTruc}');
  await db.close();
}

Future<T> _doc<T>(Future<T> Function(Database db) f) async {
  final db = await databaseFactoryFfi.openDatabase(_duongDan);
  try {
    return await f(db);
  } finally {
    await db.close();
  }
}

Future<void> _kiemTraBanMoiNhat() async {
  await _doc((db) async {
    expect(Sqflite.firstIntValue(await db.rawQuery('PRAGMA user_version')), phienBanCsdl);
    for (final e in _cotPhaiCo.entries) {
      final cot = (await db.rawQuery('PRAGMA table_info(${e.key})')).map((r) => r['name']).toSet();
      expect(cot, containsAll(e.value), reason: e.key);
    }
  });
}

List<String> _bak() => _tmp.listSync().map((f) => p.basename(f.path)).where((t) => t.endsWith('.bak')).toList();

void main() {
  sqfliteFfiInit();

  setUp(() => _tmp = Directory.systemTemp.createTempSync('mt_nang_cap_'));
  tearDown(() => _tmp.deleteSync(recursive: true));

  for (final v in [1, 2, 3]) {
    test('nâng từ bản $v lên $phienBanCsdl: giữ dữ liệu, có bản sao lưu v$v', () async {
      await _dung(cauTruc: v);
      final kho = await KhoSqlite.mo(thuMuc: _tmp.path);
      final gd = await kho.docBang(bangGiaoDich);
      expect(gd, hasLength(1));
      expect(gd.first['so_tien'], 30000);
      expect(gd.first['hoan_tat'], 1, reason: 'giao dịch cũ coi như đã hoàn tất');
      expect((await kho.docBang(bangVi)).single['ten'], 'Ví cũ');
      // Đã có khoản kế hoạch riêng → không nạp kế hoạch gia đình chồng lên.
      expect(await kho.docBang(bangKhoanKeHoach), hasLength(1));
      await kho.dong();

      expect(_bak(), ['money_tracker.v$v.bak']);
      await _kiemTraBanMoiNhat();
    });
  }

  test('bản 1 chưa có khoản kế hoạch: nạp kế hoạch gia đình một lần', () async {
    await _dung(cauTruc: 1, coKhoan: false);
    final kho = await KhoSqlite.mo(thuMuc: _tmp.path);
    expect((await kho.docBang(bangKhoanKeHoach)).length, greaterThan(1));
    await kho.dong();
  });

  test('bản $phienBanCsdl mở lại không sao lưu, không đổi gì', () async {
    await _dung(cauTruc: phienBanCsdl);
    final kho = await KhoSqlite.mo(thuMuc: _tmp.path);
    expect(await kho.docBang(bangGiaoDich), hasLength(1));
    await kho.dong();
    expect(_bak(), isEmpty);
    await _kiemTraBanMoiNhat();
  });

  test('cấu trúc bản $phienBanCsdl nhưng user_version ghi sai = 1 vẫn mở được', () async {
    await _dung(cauTruc: phienBanCsdl, ghiPhienBan: 1);
    final kho = await KhoSqlite.mo(thuMuc: _tmp.path);
    expect(await kho.docBang(bangGiaoDich), hasLength(1));
    await kho.dong();
    await _kiemTraBanMoiNhat();
  });

  test('CSDL mới: có danh mục, ví mặc định; mở lần hai không lỗi', () async {
    var kho = await KhoSqlite.mo(thuMuc: _tmp.path);
    expect(await kho.docBang(bangDanhMuc), isNotEmpty);
    expect(await kho.docBang(bangVi), isNotEmpty);
    await kho.them(bangGiaoDich, {'loai': 'chi', 'so_tien': 1, 'ngay': '2026-01-01', 'vi_id': 1, 'nguon_key': 'a'});
    await kho.dong();
    kho = await KhoSqlite.mo(thuMuc: _tmp.path);
    expect(await kho.docBang(bangGiaoDich), hasLength(1));
    // nguon_key vẫn là duy nhất.
    await expectLater(
      kho.them(bangGiaoDich, {'loai': 'chi', 'so_tien': 1, 'ngay': '2026-01-01', 'vi_id': 1, 'nguon_key': 'a'}),
      throwsA(anything),
    );
    await kho.dong();
    expect(_bak(), isEmpty);
    await _kiemTraBanMoiNhat();
  });

  test('CSDL mới hơn app: báo CsdlMoiHonApp, không sửa file', () async {
    await _dung(cauTruc: phienBanCsdl, ghiPhienBan: phienBanCsdl + 1);
    await expectLater(
      KhoSqlite.mo(thuMuc: _tmp.path),
      throwsA(isA<CsdlMoiHonApp>().having((e) => e.phienBanTep, 'phienBanTep', phienBanCsdl + 1)),
    );
    expect(await _doc((db) async => Sqflite.firstIntValue(await db.rawQuery('PRAGMA user_version'))), phienBanCsdl + 1);
    expect(_bak(), isEmpty);
  });

  test('đặt lại: sao lưu trước, xoá dữ liệu, có lại mặc định; xoá bản sao lưu cũ', () async {
    await _dung(cauTruc: 1);
    final kho = await KhoSqlite.mo(thuMuc: _tmp.path);
    final bak = await kho.datLai();
    expect(bak, isNotNull);
    expect(File(bak!).existsSync(), isTrue);
    expect(await kho.docBang(bangGiaoDich), isEmpty);
    expect((await kho.docBang(bangVi)).map((v) => v['ten']), isNot(contains('Ví cũ')));
    expect(await kho.docBang(bangDanhMuc), isNotEmpty);
    // Bản sao lưu trước khi đặt lại vẫn còn dữ liệu cũ.
    final cu = await databaseFactoryFfi.openDatabase(bak, options: OpenDatabaseOptions(readOnly: true));
    expect(await cu.query('giao_dich'), hasLength(1));
    await cu.close();

    expect(await kho.dsBanSaoLuu(), hasLength(2)); // v1 + trước đặt lại
    expect(await kho.xoaBanSaoLuu(), 2);
    expect(await kho.dsBanSaoLuu(), isEmpty);
    expect(File(_duongDan).existsSync(), isTrue);
    await kho.dong();
  });
}
