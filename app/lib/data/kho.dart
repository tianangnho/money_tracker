// Kho lưu trữ: giao diện chung + bản SQLite (chạy trên máy) + bản bộ nhớ (dùng khi test).

import 'dart:io' show Directory, File, Platform;

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart' show databaseFactoryFfi, sqfliteFfiInit;

import 'du_lieu_gia_dinh.dart';
import 'du_lieu_mac_dinh.dart';
import 'models.dart';

/// Phiên bản cấu trúc CSDL mà bản app này dùng (lưu trong PRAGMA user_version):
///   1 — bảng ban đầu
///   2 — nạp kế hoạch gia đình (idea2.md) một lần
///   3 — giao dịch hoàn tất, ví kế hoạch/sự kiện, mục tiêu và thiết lập app
///   4 — tài sản tích lũy
const phienBanCsdl = 4;
const tenTapTinCsdl = 'money_tracker.db';

/// CSDL được ghi bởi bản app mới hơn bản đang chạy.
class CsdlMoiHonApp implements Exception {
  final int phienBanTep;
  const CsdlMoiHonApp(this.phienBanTep);

  @override
  String toString() => 'CSDL phiên bản $phienBanTep, app này chỉ hỗ trợ đến $phienBanCsdl';
}

/// Bản sao lưu nằm cạnh file CSDL: `money_tracker.<...>.bak`
bool laBanSaoLuu(String duongDan) {
  final ten = p.basename(duongDan);
  return ten.startsWith('money_tracker.') && ten.endsWith('.bak');
}

String _dauThoiGian(DateTime t) {
  String h(int n) => n.toString().padLeft(2, '0');
  return '${t.year}${h(t.month)}${h(t.day)}-${h(t.hour)}${h(t.minute)}${h(t.second)}';
}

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

  /// Thư mục chứa file CSDL và bản sao lưu (null với kho trong bộ nhớ).
  String? get thuMucDuLieu;

  /// Đường dẫn các bản sao lưu (.bak) cạnh file CSDL, mới nhất trước.
  Future<List<String>> dsBanSaoLuu();

  /// Xoá mọi bản sao lưu cũ. Trả về số file đã xoá.
  Future<int> xoaBanSaoLuu();

  /// Sao lưu rồi xoá toàn bộ dữ liệu, quay về như mới cài. Trả về đường dẫn bản sao lưu (nếu có).
  Future<String?> datLai();
}

const _taoBang = [
  '''
  CREATE TABLE IF NOT EXISTS vi (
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
  CREATE TABLE IF NOT EXISTS danh_muc (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    ten TEXT NOT NULL,
    huong TEXT NOT NULL,
    bieu_tuong TEXT NOT NULL DEFAULT 'khac',
    mau INTEGER NOT NULL
  )''',
  '''
  CREATE TABLE IF NOT EXISTS giao_dich (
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
    nguon_key TEXT,
    hoan_tat INTEGER NOT NULL DEFAULT 1
  )''',
  '''
  CREATE TABLE IF NOT EXISTS no (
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
  CREATE TABLE IF NOT EXISTS khoan_ke_hoach (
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
  CREATE TABLE IF NOT EXISTS su_kien (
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
  CREATE TABLE IF NOT EXISTS muc_tieu (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    ten TEXT NOT NULL,
    duong_dan_anh TEXT
  )''',
  '''
  CREATE TABLE IF NOT EXISTS cai_dat (
    id INTEGER PRIMARY KEY CHECK (id = 1),
    ngon_ngu TEXT NOT NULL DEFAULT 'vi',
    ngay_tao_gd_den TEXT
  )''',
  '''
  CREATE TABLE IF NOT EXISTS tai_san (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    ten TEXT NOT NULL,
    loai TEXT NOT NULL,
    so_luong REAL NOT NULL,
    don_vi TEXT NOT NULL,
    gia_moi_don_vi_vnd INTEGER NOT NULL
  )''',
];

/// Cột thêm vào bảng đã có sau phiên bản 1 (bảng, cột, kiểu). Thêm cột mới: ghi thêm một dòng ở đây
/// (đồng thời thêm vào CREATE TABLE ở trên cho CSDL mới) rồi tăng [phienBanCsdl].
const _cotThemSau = <(String, String, String)>[
  // Phiên bản 3
  (bangGiaoDich, 'khoan_id', 'INTEGER'),
  (bangGiaoDich, 'nguon_key', 'TEXT'),
  (bangGiaoDich, 'hoan_tat', 'INTEGER NOT NULL DEFAULT 1'),
  (bangKhoanKeHoach, 'vi_id', 'INTEGER'),
  (bangSuKien, 'vi_id', 'INTEGER'),
];

/// Chỉ mục — tạo sau cùng vì có thể dựa vào cột vừa thêm.
const _taoChiMuc = [
  'CREATE INDEX IF NOT EXISTS idx_giao_dich_ngay ON giao_dich(ngay)',
  'CREATE UNIQUE INDEX IF NOT EXISTS idx_giao_dich_nguon_key ON giao_dich(nguon_key)',
];

/// Đưa cấu trúc CSDL về bản mới nhất. Chạy lại bao nhiêu lần cũng được: bảng, cột, chỉ mục
/// đã có thì bỏ qua — nên số phiên bản ghi sai (user_version) cũng không làm hỏng việc mở app.
Future<void> damBaoCauTruc(DatabaseExecutor db) async {
  for (final sql in _taoBang) {
    await db.execute(sql);
  }
  for (final (bang, cot, kieu) in _cotThemSau) {
    final daCo = (await db.rawQuery('PRAGMA table_info($bang)')).map((r) => r['name']).toSet();
    if (!daCo.contains(cot)) await db.execute('ALTER TABLE $bang ADD COLUMN $cot $kieu');
  }
  for (final sql in _taoChiMuc) {
    await db.execute(sql);
  }
}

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

const _tatCaBang = [
  bangVi,
  bangDanhMuc,
  bangGiaoDich,
  bangNo,
  bangKhoanKeHoach,
  bangSuKien,
  bangMucTieu,
  bangCaiDat,
  bangTaiSan,
];

/// Đọc/ghi qua một kết nối hoặc một giao tác SQLite.
class _KhoLenh implements Kho {
  final DatabaseExecutor _db;
  _KhoLenh(this._db);

  @override
  String? get thuMucDuLieu => null;

  @override
  Future<List<String>> dsBanSaoLuu() async => const [];

  @override
  Future<int> xoaBanSaoLuu() async => 0;

  @override
  Future<String?> datLai() => throw UnsupportedError('Không đặt lại được trong giao tác');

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

class KhoSqlite extends _KhoLenh {
  final Database _csdl;
  final String _thuMuc;
  KhoSqlite._(Database super.db, this._thuMuc) : _csdl = db;

  static var _daChonNenTang = false;

  static void _chonNenTang() {
    if (_daChonNenTang) return;
    _daChonNenTang = true;
    // Android dùng sqflite gốc; Windows/Linux dùng SQLite qua FFI (package:sqlite3 tự kèm thư viện).
    if (Platform.isWindows || Platform.isLinux) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
  }

  /// Thư mục lưu dữ liệu: Windows %APPDATA%\QuanLyTien, Linux ~/QuanLyTien, Android thư mục databases.
  /// Cố định chỗ lưu (mặc định của FFI phụ thuộc thư mục đang đứng khi mở app).
  static Future<String> thuMucMacDinh() async {
    if (Platform.isWindows || Platform.isLinux) {
      final goc = Platform.isWindows ? Platform.environment['APPDATA'] : Platform.environment['HOME'];
      return p.join(goc ?? '.', 'QuanLyTien');
    }
    _chonNenTang();
    return getDatabasesPath();
  }

  /// Mở (hoặc tạo) CSDL trong [thuMuc] (mặc định [thuMucMacDinh]) và nâng cấp lên [phienBanCsdl].
  ///
  /// - CSDL cũ hơn: chép file thành money_tracker.v{cũ}.bak rồi mới nâng cấp; cả bước nâng cấp
  ///   chạy trong một giao tác, lỗi giữa chừng thì CSDL giữ nguyên như trước.
  /// - CSDL mới hơn app: ném [CsdlMoiHonApp], không đụng vào file.
  static Future<KhoSqlite> mo({String? thuMuc}) async {
    _chonNenTang();
    final dir = thuMuc ?? await thuMucMacDinh();
    Directory(dir).createSync(recursive: true);
    final duongDan = p.join(dir, tenTapTinCsdl);

    var db = await openDatabase(duongDan);
    try {
      final cu = Sqflite.firstIntValue(await db.rawQuery('PRAGMA user_version')) ?? 0;
      if (cu > phienBanCsdl) throw CsdlMoiHonApp(cu);
      if (cu < phienBanCsdl) {
        final moiTao = !await _coBang(db, bangVi);
        if (!moiTao) {
          // Đóng lại để chép nguyên file (không còn kết nối nào ghi dở).
          await db.close();
          await _chepSaoLuu(duongDan, 'v$cu');
          db = await openDatabase(duongDan);
        }
        // Kế hoạch gia đình chỉ nạp một lần: CSDL mới, hoặc bản 1 chưa có khoản kế hoạch nào.
        final napGiaDinh = moiTao || (cu < 2 && await _rong(db, bangKhoanKeHoach));
        await db.transaction((txn) async {
          await damBaoCauTruc(txn);
          final k = _KhoLenh(txn);
          if (moiTao) await gieoMacDinh(k);
          if (napGiaDinh) await napKeHoachGiaDinhVaoKho(k);
          await txn.execute('PRAGMA user_version = $phienBanCsdl');
        });
      }
      return KhoSqlite._(db, dir);
    } catch (_) {
      try {
        await db.close();
      } catch (_) {}
      rethrow;
    }
  }

  static Future<bool> _coBang(DatabaseExecutor db, String bang) async =>
      (await db.rawQuery("SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = ?", [bang])).isNotEmpty;

  static Future<bool> _rong(DatabaseExecutor db, String bang) async =>
      (await db.rawQuery('SELECT 1 FROM $bang LIMIT 1')).isEmpty;

  /// Tên file sao lưu chưa có: `money_tracker.<nhan>.bak`, trùng thì thêm giờ.
  static String _tenSaoLuu(String thuMuc, String nhan, {bool luonCoGio = false}) {
    final don = p.join(thuMuc, 'money_tracker.$nhan.bak');
    if (!luonCoGio && !File(don).existsSync()) return don;
    return p.join(thuMuc, 'money_tracker.$nhan.${_dauThoiGian(DateTime.now())}.bak');
  }

  static Future<String> _chepSaoLuu(String duongDan, String nhan) async {
    final dich = _tenSaoLuu(p.dirname(duongDan), nhan);
    await File(duongDan).copy(dich);
    return dich;
  }

  @override
  String get thuMucDuLieu => _thuMuc;

  @override
  Future<List<String>> dsBanSaoLuu() async {
    final dir = Directory(_thuMuc);
    if (!dir.existsSync()) return const [];
    final ds = dir.listSync().whereType<File>().where((f) => laBanSaoLuu(f.path)).toList()
      ..sort((a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()));
    return [for (final f in ds) f.path];
  }

  @override
  Future<int> xoaBanSaoLuu() async {
    var dem = 0;
    for (final f in await dsBanSaoLuu()) {
      await File(f).delete();
      dem++;
    }
    return dem;
  }

  @override
  Future<String?> datLai() async {
    final bak = _tenSaoLuu(_thuMuc, 'truoc_dat_lai', luonCoGio: true);
    try {
      // Sao lưu khi CSDL đang mở (SQLite 3.27+).
      await _csdl.execute("VACUUM INTO '${bak.replaceAll("'", "''")}'");
    } catch (_) {
      // SQLite cũ (Android đời cũ): đẩy hết nhật ký vào file chính rồi chép.
      try {
        await _csdl.rawQuery('PRAGMA wal_checkpoint(TRUNCATE)');
      } catch (_) {}
      await File(p.join(_thuMuc, tenTapTinCsdl)).copy(bak);
    }
    await _csdl.transaction((txn) async {
      for (final b in _tatCaBang) {
        await txn.delete(b);
      }
      if (await _coBang(txn, 'sqlite_sequence')) await txn.delete('sqlite_sequence');
      final k = _KhoLenh(txn);
      await gieoMacDinh(k);
      await napKeHoachGiaDinhVaoKho(k);
    });
    return bak;
  }

  /// Đóng CSDL (dùng trong test).
  Future<void> dong() => _csdl.close();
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

  @override
  String? get thuMucDuLieu => null;

  @override
  Future<List<String>> dsBanSaoLuu() async => const [];

  @override
  Future<int> xoaBanSaoLuu() async => 0;

  @override
  Future<String?> datLai() async {
    _bang.clear();
    _idTiep.clear();
    await gieoMacDinh(this);
    await napKeHoachGiaDinhVaoKho(this);
    return null;
  }
}
