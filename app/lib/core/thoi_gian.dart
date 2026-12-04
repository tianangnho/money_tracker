// Các mốc thời gian (kỳ): ngày, tuần, tháng, quý, năm.
// Một kỳ là khoảng [dau, sau) — gồm ngày đầu, không gồm ngày sau.

import 'ngay.dart';

enum LoaiKy { ngay, tuan, thang, quy, nam }

extension LoaiKyTen on LoaiKy {
  String get ten => switch (this) {
    LoaiKy.ngay => 'Ngày',
    LoaiKy.tuan => 'Tuần',
    LoaiKy.thang => 'Tháng',
    LoaiKy.quy => 'Quý',
    LoaiKy.nam => 'Năm',
  };
}

class Ky {
  final LoaiKy loai;
  final DateTime dau;
  final DateTime sau;

  const Ky._(this.loai, this.dau, this.sau);

  /// Kỳ loại [loai] chứa ngày [d]. Tuần bắt đầu từ thứ Hai.
  factory Ky.chua(LoaiKy loai, DateTime d) {
    final n = chiNgay(d);
    switch (loai) {
      case LoaiKy.ngay:
        return Ky._(loai, n, congNgay(n, 1));
      case LoaiKy.tuan:
        final dau = congNgay(n, -(n.weekday - 1));
        return Ky._(loai, dau, congNgay(dau, 7));
      case LoaiKy.thang:
        return Ky._(loai, DateTime(n.year, n.month, 1), DateTime(n.year, n.month + 1, 1));
      case LoaiKy.quy:
        final q = (n.month - 1) ~/ 3;
        return Ky._(loai, DateTime(n.year, q * 3 + 1, 1), DateTime(n.year, q * 3 + 4, 1));
      case LoaiKy.nam:
        return Ky._(loai, DateTime(n.year, 1, 1), DateTime(n.year + 1, 1, 1));
    }
  }

  factory Ky.hienTai(LoaiKy loai) => Ky.chua(loai, DateTime.now());

  Ky get truoc => Ky.chua(loai, congNgay(dau, -1));
  Ky get tiep => Ky.chua(loai, sau);

  bool chua(DateTime d) => !d.isBefore(dau) && d.isBefore(sau);

  int get soNgay => soNgayGiua(dau, sau);

  /// Ngày cuối cùng thuộc kỳ.
  DateTime get cuoi => congNgay(sau, -1);

  bool get laHienTai => chua(homNay());

  String get nhan {
    switch (loai) {
      case LoaiKy.ngay:
        final h = homNay();
        if (dau == h) return 'Hôm nay, ${hienNgay(dau)}';
        if (dau == congNgay(h, -1)) return 'Hôm qua, ${hienNgay(dau)}';
        return '${tenThu(dau)}, ${hienNgay(dau)}';
      case LoaiKy.tuan:
        return '${hienNgayNgan(dau)} – ${hienNgay(cuoi)}';
      case LoaiKy.thang:
        return 'Tháng ${dau.month}/${dau.year}';
      case LoaiKy.quy:
        return 'Quý ${(dau.month - 1) ~/ 3 + 1}/${dau.year}';
      case LoaiKy.nam:
        return 'Năm ${dau.year}';
    }
  }

  /// Các kỳ con để vẽ biểu đồ: tuần/tháng → từng ngày, quý/năm → từng tháng.
  List<Ky> get cacKyCon {
    switch (loai) {
      case LoaiKy.ngay:
        return [this];
      case LoaiKy.tuan:
      case LoaiKy.thang:
        return [for (var i = 0; i < soNgay; i++) Ky.chua(LoaiKy.ngay, congNgay(dau, i))];
      case LoaiKy.quy:
      case LoaiKy.nam:
        final ds = <Ky>[];
        var t = dau;
        while (t.isBefore(sau)) {
          ds.add(Ky.chua(LoaiKy.thang, t));
          t = DateTime(t.year, t.month + 1, 1);
        }
        return ds;
    }
  }

  /// Nhãn ngắn của kỳ con trên trục biểu đồ.
  String get nhanNgan => switch (loai) {
    LoaiKy.ngay => '${dau.day}',
    LoaiKy.tuan => hienNgayNgan(dau),
    LoaiKy.thang => 'T${dau.month}',
    LoaiKy.quy => 'Q${(dau.month - 1) ~/ 3 + 1}',
    LoaiKy.nam => '${dau.year}',
  };

  @override
  bool operator ==(Object other) => other is Ky && other.loai == loai && other.dau == dau;

  @override
  int get hashCode => Object.hash(loai, dau);
}
