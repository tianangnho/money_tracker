import 'package:flutter_test/flutter_test.dart';
import 'package:money_tracker/core/thoi_gian.dart';
import 'package:money_tracker/core/thong_ke.dart';
import 'package:money_tracker/data/models.dart';

void main() {
  final thang12 = Ky.chua(LoaiKy.thang, DateTime(2026, 12, 15));
  GiaoDich chi(int dm, int tien, {int ngay = 10, bool ngoai = false}) =>
      GiaoDich(
        loai: LoaiGiaoDich.chi,
        soTien: tien,
        ngay: DateTime(2026, 12, ngay),
        viId: 1,
        danhMucId: dm,
        ngoaiKeHoach: ngoai,
      );

  test('kỳ: tuần bắt đầu thứ Hai, quý, kỳ trước/kỳ sau', () {
    final tuan = Ky.chua(LoaiKy.tuan, DateTime(2026, 12, 3)); // thứ Năm
    expect(tuan.dau, DateTime(2026, 11, 30));
    expect(tuan.sau, DateTime(2026, 12, 7));
    expect(
      Ky.chua(LoaiKy.quy, DateTime(2026, 12, 3)).dau,
      DateTime(2026, 10, 1),
    );
    expect(thang12.tiep.dau, DateTime(2027, 1, 1));
    expect(thang12.truoc.dau, DateTime(2026, 11, 1));
    expect(thang12.cacKyCon.length, 31);
    expect(Ky.chua(LoaiKy.nam, DateTime(2026, 5, 5)).cacKyCon.length, 12);
  });

  test(
    'thu chi không tính chuyển ví, điều chỉnh, vay-trả gốc; phí chuyển là chi',
    () {
      final ds = [
        GiaoDich(
          loai: LoaiGiaoDich.thu,
          soTien: 15000000,
          ngay: DateTime(2026, 12, 5),
          viId: 2,
          danhMucId: 1,
        ),
        chi(2, 150000),
        GiaoDich(
          loai: LoaiGiaoDich.chuyen,
          soTien: 3000000,
          phi: 1100,
          ngay: DateTime(2026, 12, 6),
          viId: 2,
          viDichId: 1,
        ),
        GiaoDich(
          loai: LoaiGiaoDich.dieuChinh,
          soTien: -20000,
          ngay: DateTime(2026, 12, 7),
          viId: 1,
        ),
        GiaoDich(
          loai: LoaiGiaoDich.chi,
          soTien: 5000000,
          ngay: DateTime(2026, 12, 8),
          viId: 2,
          noId: 1,
          vaiTroNo: VaiTroNo.traNo,
        ),
        chi(2, 999, ngay: 1).copyNgay(DateTime(2027, 1, 1)),
      ];
      final t = tongThuChi(ds, thang12.dau, thang12.sau);
      expect(t.thu, 15000000);
      expect(t.chi, 151100);
      final dm = theoDanhMuc(ds, thang12.dau, thang12.sau, HuongTien.chi);
      expect(dm[2], 150000);
      expect(dm[null], 1100);
    },
  );

  test('gộp "Khác" giữ nguyên tổng', () {
    final m = {for (var i = 1; i <= 9; i++) i as int?: i * 100};
    final g = gopKhac(m);
    expect(g.length, 6);
    expect(
      g.fold<int>(0, (s, e) => s + e.value),
      m.values.fold<int>(0, (s, v) => s + v),
    );
  });

  test('ngoài dự tính: có cờ, danh mục không có kế hoạch, chi vượt dự chi', () {
    final anUong = KhoanKeHoach(
      ten: 'Ăn',
      huong: HuongTien.chi,
      danhMucId: 2,
      soTien: 100000,
      chuKy: ChuKy.ngay,
      ngayBatDau: DateTime(2026, 1, 1),
    );
    final ds = [
      for (var d = 1; d <= 31; d++)
        chi(2, 120000, ngay: d), // vượt 20k/ngày = 620k
      chi(5, 2000000, ngay: 12), // danh mục 5 không có kế hoạch
      chi(2, 500000, ngay: 20, ngoai: true), // gắn cờ
    ];
    final kq = ngoaiDuTinh(
      khoans: [anUong],
      suKiens: const [],
      ds: ds,
      tu: thang12.dau,
      den: thang12.sau,
    );
    expect(kq.coCo.length, 1);
    expect(kq.khongCoKeHoach.single.soTien, 2000000);
    expect(kq.vuot.single.vuot, 31 * 120000 - 31 * 100000);
    expect(kq.tongNgoai, 500000 + 2000000 + 620000);
    expect(kq.top(1).single.soTien, 2000000);
  });

  test('chi cho sự kiện đã có dự kiến thì không bị coi là ngoài dự tính', () {
    const gio = SuKien(
      id: 9,
      ten: 'Giỗ',
      loai: LoaiSuKien.damGio,
      ngay: 20,
      thang: 12,
      danhMucId: 7,
      soTienDuKien: 2000000,
    );
    final ds = [chi(7, 2000000, ngay: 20)];
    final kq = ngoaiDuTinh(
      khoans: const [],
      suKiens: [gio],
      ds: ds,
      tu: thang12.dau,
      den: thang12.sau,
    );
    expect(kq.tongNgoai, 0);
  });
}

extension on GiaoDich {
  GiaoDich copyNgay(DateTime d) => GiaoDich(
    loai: loai,
    soTien: soTien,
    ngay: d,
    viId: viId,
    danhMucId: danhMucId,
  );
}
