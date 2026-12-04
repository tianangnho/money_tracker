import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:money_tracker/core/mo_phong.dart';

void main() {
  const no600 = KhoanNoMoPhong(
    ten: 'Vay nhà',
    duNo: 600000000,
    laiSuatNam: 0.10,
  );
  final pmt = (600000000 * (0.10 / 12) / (1 - math.pow(1 + 0.10 / 12, -60)))
      .round(); // ≈ 12.748.227

  test('một khoản: trả đều PMT thì hết nợ đúng 60 tháng (đối chiếu công thức mục 8.5)', () {
    expect(pmt, 12748227);
    final kq = moPhongTraNo(
      cacNo: [no600],
      nganSachThang: pmt + 100,
      batDau: DateTime(2027, 1, 1),
    );
    expect(kq.soThangHetNo, 60);
    expect(kq.thangHetNo, DateTime(2031, 12, 1));
    // Tổng lãi ≈ 164,9 triệu.
    expect(kq.tongLai, closeTo(164893610, 20000));
    final it = moPhongTraNo(cacNo: [no600], nganSachThang: pmt - 10000);
    expect(it.soThangHetNo, 61);
  });

  test('không đủ trả lãi thì không bao giờ hết nợ', () {
    final kq = moPhongTraNo(cacNo: [no600], nganSachThang: 5000000);
    expect(kq.hetNo, isFalse);
  });

  test('không có nợ thì hết nợ ngay', () {
    expect(moPhongTraNo(cacNo: const [], nganSachThang: 0).soThangHetNo, 0);
  });

  test('bài toán ngược: muốn 5 năm hết nợ cần dành ≈ PMT mỗi tháng', () {
    final can = timNganSachCan(cacNo: [no600], soThangMucTieu: 60)!;
    expect(can, greaterThanOrEqualTo(pmt));
    expect(can, lessThanOrEqualTo(pmt + 2000));
    // Kiểm tra ngược: số tìm được đạt, bớt 1.000 thì không đạt.
    expect(
      moPhongTraNo(cacNo: [no600], nganSachThang: can).soThangHetNo! <= 60,
      isTrue,
    );
    expect(
      moPhongTraNo(cacNo: [no600], nganSachThang: can - 1000).soThangHetNo! >
          60,
      isTrue,
    );
  });

  test('đang dành 8 triệu: cần tăng thêm ≈ 4,75 triệu từ tháng đầu để hết nợ sau 5 năm', () {
    final tang = timTangThuCan(
      cacNo: [no600],
      nganSachHienTai: 8000000,
      soThangMucTieu: 60,
    )!;
    expect(tang, closeTo(pmt - 8000000, 2000));
    // Tăng muộn hơn (từ tháng 13) thì phải tăng nhiều hơn.
    final tangMuon = timTangThuCan(
      cacNo: [no600],
      nganSachHienTai: 8000000,
      soThangMucTieu: 60,
      tuThang: 12,
    )!;
    expect(tangMuon, greaterThan(tang));
  });

  test('nhiều khoản: lãi cao trước tốn ít lãi hơn nợ nhỏ trước', () {
    const ds = [
      KhoanNoMoPhong(ten: 'Thẻ', duNo: 30000000, laiSuatNam: 0.30),
      KhoanNoMoPhong(ten: 'Bạn', duNo: 10000000, laiSuatNam: 0),
      KhoanNoMoPhong(
        ten: 'Ngân hàng',
        duNo: 200000000,
        laiSuatNam: 0.09,
        traToiThieu: 3000000,
      ),
    ];
    final a = moPhongTraNo(
      cacNo: ds,
      nganSachThang: 10000000,
      chienLuoc: ChienLuoc.laiCaoTruoc,
    );
    final b = moPhongTraNo(
      cacNo: ds,
      nganSachThang: 10000000,
      chienLuoc: ChienLuoc.noNhoTruoc,
    );
    expect(a.hetNo && b.hetNo, isTrue);
    expect(a.tongLai, lessThanOrEqualTo(b.tongLai));
    // Nợ nhỏ trước: khoản 10 triệu hết trước khoản thẻ.
    expect(b.thangHetNoTungKhoan[1]!, lessThan(b.thangHetNoTungKhoan[0]!));
  });

  test('tăng thu nhập giữa chừng làm hết nợ sớm hơn', () {
    final goc = moPhongTraNo(cacNo: [no600], nganSachThang: 10000000);
    final tang = moPhongTraNo(
      cacNo: [no600],
      nganSachThang: 10000000,
      dieuChinh: const [DieuChinhThu(6, 3000000)],
    );
    expect(tang.soThangHetNo!, lessThan(goc.soThangHetNo!));
    expect(tang.tongLai, lessThan(goc.tongLai));
  });
}
