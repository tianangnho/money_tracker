import 'package:flutter_test/flutter_test.dart';
import 'package:money_tracker/core/ngay.dart';
import 'package:money_tracker/core/thong_ke.dart';
import 'package:money_tracker/data/kho.dart';
import 'package:money_tracker/data/models.dart';
import 'package:money_tracker/state/app_state.dart';

void main() {
  test('tạo giao dịch chờ đúng ngày, không nhân đôi khi mở lại app', () async {
    final kho = KhoBoNho();
    await gieoMacDinh(kho);
    final viId = (await kho.docBang(bangVi)).first['id'] as int;
    await kho.them(
      bangKhoanKeHoach,
      KhoanKeHoach(
        ten: 'Khoản chi hôm nay',
        huong: HuongTien.chi,
        viId: viId,
        soTien: 12000,
        chuKy: ChuKy.motLan,
        ngayBatDau: homNay(),
      ).toMap(),
    );

    final s = AppState(kho);
    await s.khoiDong();
    expect(s.giaoDichs, hasLength(1));
    expect(s.giaoDichs.single.hoanTat, isFalse);
    expect(s.giaoDichs.single.ngay, homNay());
    expect(s.soDu(viId), 0);

    final sMoLai = AppState(kho);
    await sMoLai.khoiDong();
    expect(sMoLai.giaoDichs, hasLength(1));
    await sMoLai.luuGiaoDich(sMoLai.giaoDichs.single.copyWith(hoanTat: true));
    expect(sMoLai.soDu(viId), -12000);
  });

  test('giao dịch chưa hoàn tất chưa tính vào thống kê thu chi', () {
    final ngay = homNay();
    final pending = GiaoDich(
      loai: LoaiGiaoDich.chi,
      soTien: 5000,
      ngay: ngay,
      viId: 1,
      hoanTat: false,
    );
    expect(tongThuChi([pending], ngay, congNgay(ngay, 1)).chi, 0);
    expect(
      tongThuChi(
        [pending.copyWith(hoanTat: true)],
        ngay,
        congNgay(ngay, 1),
      ).chi,
      5000,
    );
  });

  test('giao dịch cũ thiếu cột trạng thái được coi là hoàn tất', () {
    final dong = GiaoDich(
      loai: LoaiGiaoDich.chi,
      soTien: 1,
      ngay: homNay(),
      viId: 1,
    ).toMap()..remove('hoan_tat');
    expect(GiaoDich.fromMap(dong).hoanTat, isTrue);
  });

  test('sự kiện không có khoản tiền không tạo giao dịch', () async {
    final kho = KhoBoNho();
    await gieoMacDinh(kho);
    await kho.them(
      bangSuKien,
      SuKien(
        ten: 'Sinh nhật',
        loai: LoaiSuKien.sinhNhat,
        ngay: homNay().day,
        thang: homNay().month,
      ).toMap(),
    );

    final s = AppState(kho);
    await s.khoiDong();
    expect(s.giaoDichs, isEmpty);
  });

  test('mục tiêu, ngôn ngữ và tài sản được lưu qua AppState', () async {
    final kho = KhoBoNho();
    final s = AppState(kho);
    await s.tai();
    await s.luuMucTieu(const MucTieu(ten: 'Mua nhà'));
    await s.luuTaiSan(
      const TaiSan(
        ten: 'Vàng nhẫn',
        loai: LoaiTaiSan.vang,
        soLuong: 2.5,
        donVi: 'chỉ',
        giaMoiDonViVnd: 8000000,
      ),
    );
    await s.doiNgonNgu('en');

    final taiLai = AppState(kho);
    await taiLai.tai();
    expect(taiLai.mucTieux.single.ten, 'Mua nhà');
    expect(taiLai.taiSans.single.giaTriVnd, 20000000);
    expect(taiLai.tongTaiSanTichLuyVnd, 20000000);
    expect(taiLai.ngonNgu, 'en');
  });
}
