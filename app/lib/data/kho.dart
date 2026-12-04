// Kho lưu trữ: giao diện chung + bản SQLite (chạy trên máy) + bản bộ nhớ (dùng khi test).

import 'dart:io' show Directory, Platform;

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart' show databaseFactoryFfi, sqfliteFfiInit;

import 'du_lieu_gia_dinh.dart';
import 'du_lieu_mac_dinh.dart';
import 'models.dart';

const bangVi = 'vi';
const bangDanhMuc = 'danh_muc';
const bangGiaoDich = 'giao_dich';
const bangNo = 'no';
const bangKhoanKeHoach = 'khoan_ke_hoach';
const bangSuKien = 'su_kien';
const bangMucTieu = 'muc_tieu';
const bangCaiDat = 'cai_dat';
const bangTaiSan = 'tai_san';

abstract class Kho {
  Future<List<Map<String, Object?>>> docBang(String bang);
  Future<int> them(String bang, Map<String, Object?> dong);
  Future<void> sua(String bang, int id, Map<String, Object?> dong);
  Future<void> xoa(String bang, int id);

  /// Xoá mọi dòng có [cot] = [giaTri] (vd xoá giao dịch của một khoản nợ).
  Future<void> xoaTheo(String bang, String cot, int giaTri);
}

const _taoBang = [
  '''
  CREATE TABLE vi (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    ten TEXT NOT NULL,
    loai TEXT NOT NULL,
    so_du_ban_dau INTEGER NOT NULL DEFAULT 0,
    han_muc INTEGER,
    ngay_sao_ke INTEGER,
    ngay_han_tt INTEGER,
    lai_suat_nam REAL,
    luu_tru INTEGER NOT NULL DEFAULT 0,
    ghi_chu TEXT NOT NULL DEFAULT ''
  )''',
  '''
  CREATE TABLE danh_muc (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    ten TEXT NOT NULL,
    huong TEXT NOT NULL,
    bieu_tuong TEXT NOT NULL DEFAULT 'khac',
    mau INTEGER NOT NULL
  )''',
  '''
  CREATE TABLE giao_dich (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    loai TEXT NOT NULL,
    so_tien INTEGER NOT NULL,
    ngay TEXT NOT NULL,
    vi_id INTEGER NOT NULL,
    vi_dich_id INTEGER,
    phi INTEGER NOT NULL DEFAULT 0,
    danh_muc_id INTEGER,
    ghi_chu TEXT NOT NULL DEFAULT '',
    ngoai_ke_hoach INTEGER NOT NULL DEFAULT 0,
    no_id INTEGER,
    vai_tro_no TEXT,
    su_kien_id INTEGER,
    khoan_id INTEGER,
    nguon_key TEXT UNIQUE,
    hoan_tat INTEGER NOT NULL DEFAULT 1
  )''',
  'CREATE INDEX idx_giao_dich_ngay ON giao_dich(ngay)',
  '''
  CREATE TABLE no (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    ten TEXT NOT NULL,
    loai TEXT NOT NULL,
    doi_tac TEXT NOT NULL DEFAULT '',
    so_tien_goc INTEGER NOT NULL,
    ngay_vay TEXT NOT NULL,
    han_tra TEXT,
    lai_suat_nam REAL,
    tra_toi_thieu INTEGER,
    ghi_chu TEXT NOT NULL DEFAULT '',
    tat_toan INTEGER NOT NULL DEFAULT 0
  )''',
  '''
  CREATE TABLE khoan_ke_hoach (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    ten TEXT NOT NULL,
    huong TEXT NOT NULL,
    danh_muc_id INTEGER,
    so_tien INTEGER NOT NULL,
    chu_ky TEXT NOT NULL,
    ngay_bat_dau TEXT NOT NULL,
    ngay_ket_thuc TEXT,
    vi_id INTEGER,
    ghi_chu TEXT NOT NULL DEFAULT ''
  )''',
  '''
  CREATE TABLE su_kien (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    ten TEXT NOT NULL,
    loai TEXT NOT NULL,
    kieu_lich TEXT NOT NULL,
    ngay INTEGER NOT NULL,
    thang INTEGER NOT NULL,
    nam_goc INTEGER,
    hang_nam INTEGER NOT NULL DEFAULT 1,
    nam INTEGER,
    huong TEXT NOT NULL,
    danh_muc_id INTEGER,
    vi_id INTEGER,
    so_tien_du_kien INTEGER NOT NULL DEFAULT 0,
    nguoi_lien_quan TEXT NOT NULL DEFAULT '',
    ghi_chu TEXT NOT NULL DEFAULT '',
    bat INTEGER NOT NULL DEFAULT 1
  )''',
  '''
  CREATE TABLE muc_tieu (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    ten TEXT NOT NULL,
    duong_dan_anh TEXT
  )''',
  '''
  CREATE TABLE cai_dat (
    id INTEGER PRIMARY KEY CHECK (id = 1),
    ngon_ngu TEXT NOT NULL DEFAULT 'vi',
    ngay_tao_gd_den TEXT
  )''',
  '''
  CREATE TABLE tai_san (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    ten TEXT NOT NULL,
    loai TEXT NOT NULL,
    so_luong REAL NOT NULL,
    don_vi TEXT NOT NULL,
    gia_moi_don_vi_vnd INTEGER NOT NULL
  )''',
];

/// Ghi dữ liệu mặc định (danh mục, ví) vào kho mới.
Future<void> gieoMacDinh(Kho kho) async {
  for (final dm in danhMucMacDinh) {
    await kho.them(bangDanhMuc, dm.toMap());
  }
  for (final v in viMacDinh) {
    await kho.them(bangVi, v.toMap());
  }
}

/// Nạp kế hoạch thu chi + các khoản nợ của gia đình (idea2.md) vào kho.
/// Bỏ qua khoản đã có cùng tên. Trả về (số khoản kế hoạch, số khoản nợ) vừa thêm.
Future<(int, int)> napKeHoachGiaDinhVaoKho(Kho kho) async {
  final danhMuc = {for (final m in await kho.docBang(bangDanhMuc)) m['ten'] as String: m['id'] as int};
  for (final d in danhMucGiaDinh) {
    if (!danhMuc.containsKey(d.ten)) danhMuc[d.ten] = await kho.them(bangDanhMuc, d.toMap());
  }
  final daCoKhoan = {for (final m in await kho.docBang(bangKhoanKeHoach)) m['ten'] as String};
  var soKhoan = 0;
  for (final m in khoanGiaDinh) {
    if (daCoKhoan.contains(m.ten)) continue;
    final k = KhoanKeHoach(
      ten: m.ten,
      huong: m.huong,
      danhMucId: danhMuc[m.danhMuc],
      soTien: m.soTien,
      chuKy: m.chuKy,
      ngayBatDau: m.batDau,
      ghiChu: m.ghiChu,
    );
    await kho.them(bangKhoanKeHoach, k.toMap());
    soKhoan++;
  }
  final daCoNo = {for (final m in await kho.docBang(bangNo)) m['ten'] as String};
  var soNo = 0;
  for (final n in noGiaDinh) {
    if (daCoNo.contains(n.ten)) continue;
    await kho.them(bangNo, n.toMap());
    soNo++;
  }
  return (soKhoan, soNo);
}

class KhoSqlite implements Kho {
  final Database _db;
  KhoSqlite._(this._db);

  static Future<KhoSqlite> mo() async {
    // Android dùng sqflite gốc; Windows/Linux dùng SQLite qua FFI (package:sqlite3 tự kèm thư viện).
    String thuMuc;
    if (Platform.isWindows || Platform.isLinux) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
      // Cố định chỗ lưu (mặc định của FFI phụ thuộc thư mục đang đứng khi mở app).
      final goc = Platform.isWindows ? Platform.environment['APPDATA'] : Platform.environment['HOME'];
      thuMuc = p.join(goc ?? '.', 'QuanLyTien');
      Directory(thuMuc).createSync(recursive: true);
    } else {
      thuMuc = await getDatabasesPath();
    }
    var moiTao = false;
    var canNapGiaDinh = false;
    // Phiên bản CSDL:
    //   1 — bảng ban đầu
    //   2 — nạp kế hoạch gia đình (idea2.md) một lần
    //   3 — giao dịch hoàn tất, ví kế hoạch/sự kiện, mục tiêu và thiết lập app
    //   4 — tài sản tích lũy
    final db = await openDatabase(
      p.join(thuMuc, 'money_tracker.db'),
      version: 4,
      onCreate: (db, version) async {
        for (final sql in _taoBang) {
          await db.execute(sql);
        }
        moiTao = true;
      },
      onUpgrade: (db, cu, moi) async {
        if (cu < 2) canNapGiaDinh = true;
        if (cu < 3) {
          await db.execute('ALTER TABLE giao_dich ADD COLUMN khoan_id INTEGER');
          await db.execute('ALTER TABLE giao_dich ADD COLUMN nguon_key TEXT');
          await db.execute('ALTER TABLE giao_dich ADD COLUMN hoan_tat INTEGER NOT NULL DEFAULT 1');
          await db.execute('CREATE UNIQUE INDEX idx_giao_dich_nguon_key ON giao_dich(nguon_key)');
          await db.execute('ALTER TABLE khoan_ke_hoach ADD COLUMN vi_id INTEGER');
          await db.execute('ALTER TABLE su_kien ADD COLUMN vi_id INTEGER');
          await db.execute('''CREATE TABLE muc_tieu (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            ten TEXT NOT NULL,
            duong_dan_anh TEXT
          )''');
          await db.execute('''CREATE TABLE cai_dat (
            id INTEGER PRIMARY KEY CHECK (id = 1),
            ngon_ngu TEXT NOT NULL DEFAULT 'vi',
            ngay_tao_gd_den TEXT
          )''');
        }
        if (cu < 4) {
          await db.execute('''CREATE TABLE tai_san (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            ten TEXT NOT NULL,
            loai TEXT NOT NULL,
            so_luong REAL NOT NULL,
            don_vi TEXT NOT NULL,
            gia_moi_don_vi_vnd INTEGER NOT NULL
          )''');
        }
      },
    );
    final kho = KhoSqlite._(db);
    if (moiTao) await gieoMacDinh(kho);
    if (moiTao || canNapGiaDinh) await napKeHoachGiaDinhVaoKho(kho);
    return kho;
  }

  @override
  Future<List<Map<String, Object?>>> docBang(String bang) => _db.query(bang, orderBy: 'id');

  @override
  Future<int> them(String bang, Map<String, Object?> dong) => _db.insert(bang, dong);

  @override
  Future<void> sua(String bang, int id, Map<String, Object?> dong) async {
    await _db.update(bang, dong, where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<void> xoa(String bang, int id) async {
    await _db.delete(bang, where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<void> xoaTheo(String bang, String cot, int giaTri) async {
    await _db.delete(bang, where: '$cot = ?', whereArgs: [giaTri]);
  }
}

/// Kho trong bộ nhớ — dùng cho test giao diện (sqflite không chạy trong `flutter test`).
class KhoBoNho implements Kho {
  final _bang = <String, List<Map<String, Object?>>>{};
  final _idTiep = <String, int>{};

  @override
  Future<List<Map<String, Object?>>> docBang(String bang) async => [
    for (final d in _bang[bang] ?? const <Map<String, Object?>>[]) Map.of(d),
  ];

  @override
  Future<int> them(String bang, Map<String, Object?> dong) async {
    final id = (_idTiep[bang] ?? 0) + 1;
    _idTiep[bang] = id;
    (_bang[bang] ??= []).add({...dong, 'id': id});
    return id;
  }

  @override
  Future<void> sua(String bang, int id, Map<String, Object?> dong) async {
    final ds = _bang[bang] ?? [];
    final i = ds.indexWhere((d) => d['id'] == id);
    if (i >= 0) ds[i] = {...dong, 'id': id};
  }

  @override
  Future<void> xoa(String bang, int id) async {
    _bang[bang]?.removeWhere((d) => d['id'] == id);
  }

  @override
  Future<void> xoaTheo(String bang, String cot, int giaTri) async {
    _bang[bang]?.removeWhere((d) => d[cot] == giaTri);
  }
}
