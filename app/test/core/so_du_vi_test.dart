import 'package:flutter_test/flutter_test.dart';
import 'package:money_tracker/core/so_du_vi.dart';
import 'package:money_tracker/data/models.dart';

void main() {
  const tienMat = Vi(
    id: 1,
    ten: 'Tiền mặt',
    loai: LoaiVi.tienMat,
    soDuBanDau: 2000000,
  );
  const taiKhoan = Vi(
    id: 2,
    ten: 'Tài khoản',
    loai: LoaiVi.taiKhoan,
    soDuBanDau: 30000000,
  );
  const the = Vi(
    id: 3,
    ten: 'Thẻ',
    loai: LoaiVi.theTinDung,
    soDuBanDau: 0,
    hanMuc: 20000000,
  );
  final vis = [tienMat, taiKhoan, the];
  final ngay = DateTime(2026, 12, 1);

  // Ví dụ 6 bước trong file ý tưởng (mục 2.1).
  final ds = [
    GiaoDich(
      id: 1,
      loai: LoaiGiaoDich.thu,
      soTien: 15000000,
      ngay: ngay,
      viId: 2,
      danhMucId: 1,
    ),
    GiaoDich(
      id: 2,
      loai: LoaiGiaoDich.chuyen,
      soTien: 3000000,
      ngay: ngay,
      viId: 2,
      viDichId: 1,
    ),
    GiaoDich(
      id: 3,
      loai: LoaiGiaoDich.chi,
      soTien: 150000,
      ngay: ngay,
      viId: 1,
      danhMucId: 2,
    ),
    GiaoDich(
      id: 4,
      loai: LoaiGiaoDich.chi,
      soTien: 4000000,
      ngay: ngay,
      viId: 3,
      danhMucId: 3,
    ),
    GiaoDich(
      id: 5,
      loai: LoaiGiaoDich.chuyen,
      soTien: 4000000,
      ngay: ngay,
      viId: 2,
      viDichId: 3,
    ),
  ];

  test('chuỗi 6 bước ra đúng số dư từng ví và tài sản ròng', () {
    final sd = soDuCacVi(vis, ds);
    expect(sd[1], 4850000);
    expect(sd[2], 38000000);
    expect(sd[3], 0);
    final tong = tinhTongTaiSan(vis, const [], ds);
    expect(tong.taiSanRong, 42850000);
    expect(tong.duNoThe, 0);
    expect(tong.hanMucConLai, 20000000);
  });

  test('sau bước 4 thẻ đang nợ 4 triệu, tài sản ròng đã trừ khoản chi', () {
    final tong = tinhTongTaiSan(vis, const [], ds.take(4).toList());
    expect(tong.duNoThe, 4000000);
    expect(tong.hanMucConLai, 16000000);
    expect(tong.taiSanRong, 42850000);
  });

  test('chuyển ví không đổi tài sản ròng, chỉ phí làm giảm', () {
    final truoc = tinhTongTaiSan(vis, const [], const []).taiSanRong;
    final chuyen = [
      GiaoDich(
        loai: LoaiGiaoDich.chuyen,
        soTien: 1000000,
        phi: 3300,
        ngay: ngay,
        viId: 2,
        viDichId: 1,
      ),
    ];
    expect(tinhTongTaiSan(vis, const [], chuyen).taiSanRong, truoc - 3300);
  });

  test('xoá giao dịch cũ thì số dư tính lại đúng; điều chỉnh có dấu', () {
    final bot = ds.where((g) => g.id != 3).toList();
    expect(soDuCacVi(vis, bot)[1], 5000000);
    final dc = [
      ...ds,
      GiaoDich(
        loai: LoaiGiaoDich.dieuChinh,
        soTien: -50000,
        ngay: ngay,
        viId: 1,
      ),
    ];
    expect(soDuCacVi(vis, dc)[1], 4800000);
  });

  test('nợ: gốc + vay thêm − đã trả; giải ngân chỉ đổi ví', () {
    final no = No(
      id: 7,
      ten: 'Vay bạn',
      loai: LoaiNo.diVay,
      soTienGoc: 10000000,
      ngayVay: ngay,
    );
    final g = [
      GiaoDich(
        loai: LoaiGiaoDich.thu,
        soTien: 10000000,
        ngay: ngay,
        viId: 2,
        noId: 7,
        vaiTroNo: VaiTroNo.giaiNgan,
      ),
      GiaoDich(
        loai: LoaiGiaoDich.chi,
        soTien: 3000000,
        ngay: ngay,
        viId: 2,
        noId: 7,
        vaiTroNo: VaiTroNo.traNo,
      ),
      GiaoDich(
        loai: LoaiGiaoDich.thu,
        soTien: 1000000,
        ngay: ngay,
        viId: 1,
        noId: 7,
        vaiTroNo: VaiTroNo.vayThem,
      ),
    ];
    expect(conNo(no, g), 8000000);
    final truoc = tinhTongTaiSan(vis, const [], const []).taiSanRong;
    // Vay rồi trả: tài sản ròng không đổi.
    expect(tinhTongTaiSan(vis, [no], g).taiSanRong, truoc);
  });
}
