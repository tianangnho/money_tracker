import 'package:flutter_test/flutter_test.dart';
import 'package:money_tracker/core/chi_tieu_ngay.dart';
import 'package:money_tracker/core/thoi_gian.dart';
import 'package:money_tracker/data/models.dart';

void main() {
  // Hôm nay thứ Năm 03/12/2026; tuần bắt đầu thứ Hai 30/11 (vắt qua tháng 11).
  final homNay = DateTime(2026, 12, 3);
  const anUong = 2, khongKeHoach = 5, luong = 1, muaSam = 7;

  GiaoDich chi(int dm, int tien, DateTime ngay, {bool hoanTat = true}) =>
      GiaoDich(loai: LoaiGiaoDich.chi, soTien: tien, ngay: ngay, viId: 1, danhMucId: dm, hoanTat: hoanTat);

  final khoans = [
    KhoanKeHoach(
      ten: 'Ăn',
      huong: HuongTien.chi,
      danhMucId: anUong,
      soTien: 100000,
      chuKy: ChuKy.ngay,
      ngayBatDau: DateTime(2026, 1, 1),
    ),
    KhoanKeHoach(
      ten: 'Mua sắm',
      huong: HuongTien.chi,
      danhMucId: muaSam,
      soTien: 0,
      chuKy: ChuKy.thang,
      ngayBatDau: DateTime(2026, 1, 1),
    ),
  ];
  final ds = [
    chi(anUong, 300000, DateTime(2026, 11, 30)),
    chi(anUong, 100000, DateTime(2026, 12, 1)),
    chi(anUong, 50000, DateTime(2026, 12, 2)),
    chi(khongKeHoach, 200000, DateTime(2026, 12, 2)), // danh mục không có dự kiến → ngoại lệ
    chi(anUong, 120000, DateTime(2026, 12, 3)),
    chi(muaSam, 30000, DateTime(2026, 12, 3)),
    chi(anUong, 999000, DateTime(2026, 12, 3), hoanTat: false), // chưa hoàn tất → không tính
    GiaoDich(loai: LoaiGiaoDich.thu, soTien: 10000000, ngay: DateTime(2026, 12, 1), viId: 1, danhMucId: luong),
  ];

  test('chi từng ngày, trung bình tuần/tháng tính trên các ngày đã qua', () {
    final kq = chiTieuCacNgay(
      ds: ds,
      khoans: khoans,
      suKiens: const [],
      anUongIds: {anUong},
      muaSamIds: {muaSam},
      homNay: homNay,
      soNgay: 4,
    );
    expect(kq.map((n) => n.ngay), [
      DateTime(2026, 12, 3),
      DateTime(2026, 12, 2),
      DateTime(2026, 12, 1),
      DateTime(2026, 11, 30),
    ]);

    final h = kq[0];
    expect(h.chi.tong, 150000);
    expect(h.chi.anUong, 120000);
    expect(h.chi.muaSam, 30000);
    expect(h.chi.ngoaiLe, 0);
    // Tuần 30/11–03/12: 800k / 4 ngày.
    expect(h.tbTuan.tong, 200000);
    expect(h.tbTuan.ngoaiLe, 50000);
    // Tháng 12 tới hôm nay: 500k / 3 ngày.
    expect(h.tbThang.tong, 166667);
    expect(h.tbThang.anUong, 90000);
    expect(h.tbThang.muaSam, 10000);
    expect(h.soVoiTuan, SoVoiTrungBinh.duoi);
    expect(h.soVoiThang, SoVoiTrungBinh.duoi);

    final homQua = kq[1];
    expect(homQua.chi.tong, 250000);
    expect(homQua.chi.anUong, 50000);
    expect(homQua.chi.ngoaiLe, 200000);
    expect(homQua.soVoiTuan, SoVoiTrungBinh.tren);
    expect(homQua.soVoiThang, SoVoiTrungBinh.tren);

    // 30/11 thuộc tháng 11 (đã qua hết): 300k / 30 ngày.
    expect(kq[3].tbThang.tong, 10000);
    expect(kq[3].tbTuan.tong, 200000);
    expect(kq[3].soVoiTuan, SoVoiTrungBinh.tren);
  });

  test('ngày không chi và trung bình 0 thì bằng trung bình', () {
    final kq = chiTieuCacNgay(
      ds: const [],
      khoans: const [],
      suKiens: const [],
      anUongIds: const {},
      homNay: homNay,
      soNgay: 1,
    );
    expect(kq.single.soVoiTuan, SoVoiTrungBinh.bang);
    expect(kq.single.soVoiThang, SoVoiTrungBinh.bang);
  });

  test('mức nên tiêu mỗi ngày = (còn lại − dự chi chưa chi) ÷ số ngày còn lại', () {
    final m = mucTieuMoiNgay(ds: ds, khoans: khoans, suKiens: const [], homNay: homNay);
    expect(m.conLai, 10000000 - 500000);
    // Ăn uống dự kiến 31 × 100k = 3,1tr, đã chi 270k → còn 2,83tr; danh mục chi vượt/không dự kiến không trừ.
    expect(m.duChiChuaChi, 2830000);
    expect(m.soNgayConLai, 29); // 03/12 → 31/12
    expect(m.duocTieu, 6670000);
    expect(m.moiNgay, 230000);
  });

  test('thiếu tiền so với dự chi thì mức mỗi ngày âm', () {
    final m = mucTieuMoiNgay(ds: ds.where((g) => g.loai == LoaiGiaoDich.chi).toList(), khoans: khoans, suKiens: const [], homNay: homNay);
    expect(m.duocTieu, lessThan(0));
    expect(m.moiNgay, lessThan(0));
  });

  test('so sánh các tuần: tuần hiện tại tính đến hôm nay, cũ nhất trước', () {
    final kq = soSanhCacKy(
      ds: ds,
      khoans: khoans,
      suKiens: const [],
      anUongIds: {anUong},
      muaSamIds: {muaSam},
      loai: LoaiKy.tuan,
      tu: DateTime(2026, 11, 23),
      den: DateTime(2026, 12, 31), // quá hôm nay → chỉ tính đến hôm nay
      homNay: homNay,
    );
    expect(kq.map((k) => k.ky.dau), [DateTime(2026, 11, 23), DateTime(2026, 11, 30)]);
    expect(kq[0].chi.tong, 0);
    expect(kq[0].soNgayDaQua, 7);
    expect(kq[0].chuaTron, isFalse);
    final nay = kq[1];
    expect(nay.laKyHienTai, isTrue);
    expect(nay.chuaTron, isTrue);
    expect(nay.soNgayDaQua, 4);
    expect(nay.chi.tong, 800000);
    expect(nay.chi.anUong, 570000);
    expect(nay.chi.muaSam, 30000);
    expect(nay.chi.ngoaiLe, 200000);
    expect(nay.thu, 10000000);
    expect(nay.tbNgay, 200000);
  });

  test('so sánh các tháng: tháng 11 trọn tháng, tháng 12 đến hôm nay', () {
    final kq = soSanhCacKy(
      ds: ds,
      khoans: khoans,
      suKiens: const [],
      anUongIds: {anUong},
      loai: LoaiKy.thang,
      tu: DateTime(2026, 11, 1),
      den: homNay,
      homNay: homNay,
    );
    expect(kq[0].ky.dau, DateTime(2026, 11, 1));
    expect(kq[0].chi.tong, 300000);
    expect(kq[0].tbNgay, 10000);
    expect(kq[0].laKyHienTai, isFalse);
    expect(kq[0].chuaTron, isFalse);
    expect(kq[1].chi.tong, 500000);
    expect(kq[1].soNgayDaQua, 3);
  });

  test('chi từng ngày trong khoảng, gồm cả ngày cuối', () {
    final kq = chiCacNgay(
      ds: ds,
      khoans: khoans,
      suKiens: const [],
      anUongIds: {anUong},
      muaSamIds: {muaSam},
      tu: DateTime(2026, 11, 30),
      den: DateTime(2026, 12, 3),
    );
    expect(kq.map((e) => e.$1.day), [30, 1, 2, 3]);
    expect(kq.map((e) => e.$2.tong), [300000, 100000, 250000, 150000]);
    expect(kq.last.$2.muaSam, 30000);
    expect(kq[2].$2.ngoaiLe, 200000);
  });

  test('so sánh các kỳ: khoảng cắt ngang thì kỳ đầu chỉ tính phần trong khoảng', () {
    final kq = soSanhCacKy(
      ds: ds,
      khoans: khoans,
      suKiens: const [],
      anUongIds: {anUong},
      loai: LoaiKy.tuan,
      tu: DateTime(2026, 12, 2), // giữa tuần 30/11
      den: DateTime(2026, 12, 3),
      homNay: homNay,
    );
    expect(kq, hasLength(1));
    expect(kq.single.soNgayDaQua, 2);
    expect(kq.single.chi.tong, 400000);
    expect(kq.single.chuaTron, isTrue);
  });
}
