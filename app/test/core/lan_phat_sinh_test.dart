import 'package:flutter_test/flutter_test.dart';
import 'package:money_tracker/core/lan_phat_sinh.dart';
import 'package:money_tracker/core/lich_am.dart';
import 'package:money_tracker/core/thoi_gian.dart';
import 'package:money_tracker/data/models.dart';

void main() {
  KhoanKeHoach k(ChuKy c, DateTime bd, {DateTime? kt}) => KhoanKeHoach(
    ten: 'x',
    huong: HuongTien.chi,
    soTien: 100,
    chuKy: c,
    ngayBatDau: bd,
    ngayKetThuc: kt,
  );

  test('hằng ngày: tháng 2/2026 có 28 lần, tháng 3 có 31 lần', () {
    final an = k(ChuKy.ngay, DateTime(2026, 1, 1));
    final t2 = Ky.chua(LoaiKy.thang, DateTime(2026, 2, 1));
    final t3 = Ky.chua(LoaiKy.thang, DateTime(2026, 3, 1));
    expect(cacNgayKeHoach(an, t2.dau, t2.sau).length, 28);
    expect(cacNgayKeHoach(an, t3.dau, t3.sau).length, 31);
    final t2nhuan = Ky.chua(LoaiKy.thang, DateTime(2028, 2, 1));
    expect(cacNgayKeHoach(an, t2nhuan.dau, t2nhuan.sau).length, 29);
  });

  test('hằng tuần đúng thứ, bắt đầu giữa khoảng', () {
    final xang = k(ChuKy.tuan, DateTime(2026, 12, 7)); // thứ Hai
    final ds = cacNgayKeHoach(
      xang,
      DateTime(2026, 12, 1),
      DateTime(2027, 1, 1),
    );
    expect(ds, [
      DateTime(2026, 12, 7),
      DateTime(2026, 12, 14),
      DateTime(2026, 12, 21),
      DateTime(2026, 12, 28),
    ]);
  });

  test('hằng tháng ngày 31 lùi về cuối tháng rồi quay lại 31', () {
    final tienNha = k(ChuKy.thang, DateTime(2026, 1, 31));
    final ds = cacNgayKeHoach(
      tienNha,
      DateTime(2026, 1, 1),
      DateTime(2026, 5, 1),
    );
    expect(ds, [
      DateTime(2026, 1, 31),
      DateTime(2026, 2, 28),
      DateTime(2026, 3, 31),
      DateTime(2026, 4, 30),
    ]);
  });

  test('quý, năm, một lần, ngày kết thúc', () {
    final bh = k(ChuKy.nam, DateTime(2025, 6, 15));
    expect(cacNgayKeHoach(bh, DateTime(2030, 1, 1), DateTime(2031, 1, 1)), [
      DateTime(2030, 6, 15),
    ]);
    final thuongQuy = k(ChuKy.quy, DateTime(2026, 3, 31));
    expect(
      cacNgayKeHoach(
        thuongQuy,
        DateTime(2026, 1, 1),
        DateTime(2027, 1, 1),
      ).length,
      4,
    );
    final motLan = k(ChuKy.motLan, DateTime(2026, 5, 2));
    expect(cacNgayKeHoach(motLan, DateTime(2026, 1, 1), DateTime(2027, 1, 1)), [
      DateTime(2026, 5, 2),
    ]);
    final coHan = k(
      ChuKy.thang,
      DateTime(2026, 1, 5),
      kt: DateTime(2026, 3, 5),
    );
    expect(
      cacNgayKeHoach(coHan, DateTime(2026, 1, 1), DateTime(2027, 1, 1)).length,
      3,
    );
  });

  test('sự kiện dương lịch: 29/2 ở năm không nhuận về 28/2; lần thứ N', () {
    const sn = SuKien(
      id: 1,
      ten: 'SN',
      loai: LoaiSuKien.sinhNhat,
      ngay: 29,
      thang: 2,
      namGoc: 2000,
    );
    final ds = phatSinhSuKien([sn], DateTime(2027, 1, 1), DateTime(2029, 1, 1));
    expect(ds.map((e) => e.ngay), [
      DateTime(2027, 2, 28),
      DateTime(2028, 2, 29),
    ]);
    expect(ds.map((e) => e.lanThu), [27, 28]);
  });

  test(
    'giỗ âm lịch ra đúng ngày dương từng năm, kể cả tháng Chạp sang năm sau',
    () {
      const gio = SuKien(
        id: 2,
        ten: 'Giỗ',
        loai: LoaiSuKien.damGio,
        kieuLich: KieuLich.am,
        ngay: 10,
        thang: 12,
      );
      final ds = phatSinhSuKien(
        [gio],
        DateTime(2024, 1, 1),
        DateTime(2027, 1, 1),
      );
      for (final p in ds) {
        final am = duongSangAm(p.ngay);
        expect(am.ngay, 10);
        expect(am.thang, 12);
      }
      // 10 tháng Chạp năm âm 2023 rơi vào tháng 1/2024 dương -> phải có trong khoảng.
      expect(ds.first.ngay.year, 2024);
      expect(ds.first.ngay.month, 1);
      expect(ds.length, 3);
    },
  );

  test('Tết âm lịch mỗi năm một ngày dương khác', () {
    const tet = SuKien(
      id: 3,
      ten: 'Tết',
      loai: LoaiSuKien.leTet,
      kieuLich: KieuLich.am,
      ngay: 1,
      thang: 1,
    );
    final ds = phatSinhSuKien(
      [tet],
      DateTime(2024, 1, 1),
      DateTime(2027, 1, 1),
    ).map((e) => e.ngay).toList();
    expect(ds, [
      DateTime(2024, 2, 10),
      DateTime(2025, 1, 29),
      DateTime(2026, 2, 17),
    ]);
  });

  test('sự kiện một lần, sự kiện tắt không tính', () {
    const cuoi = SuKien(
      id: 4,
      ten: 'Cưới',
      loai: LoaiSuKien.cuoiHoi,
      ngay: 24,
      thang: 1,
      hangNam: false,
      nam: 2027,
    );
    const tat = SuKien(
      id: 5,
      ten: 'Tắt',
      loai: LoaiSuKien.khac,
      ngay: 1,
      thang: 1,
      bat: false,
    );
    final ds = phatSinhSuKien(
      [cuoi, tat],
      DateTime(2026, 1, 1),
      DateTime(2029, 1, 1),
    );
    expect(ds.map((e) => e.ngay), [DateTime(2027, 1, 24)]);
  });

  test('trung bình tháng gồm cả sự kiện', () {
    final luong = KhoanKeHoach(
      ten: 'Lương',
      huong: HuongTien.thu,
      soTien: 15000000,
      chuKy: ChuKy.thang,
      ngayBatDau: DateTime(2026, 1, 5),
    );
    const thuong = SuKien(
      ten: 'Thưởng Tết',
      loai: LoaiSuKien.leTet,
      ngay: 20,
      thang: 1,
      huong: HuongTien.thu,
      soTienDuKien: 12000000,
    );
    expect(
      trungBinhThang([luong], [thuong], HuongTien.thu, DateTime(2026, 12, 1)),
      16000000,
    );
  });
}
