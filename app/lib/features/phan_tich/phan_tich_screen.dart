// Phân tích: Ngoài dự tính | Trả nợ & kịch bản (bao giờ hết nợ, muốn N năm hết nợ cần bao nhiêu).

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/dinh_dang.dart';
import '../../core/lan_phat_sinh.dart';
import '../../core/mo_phong.dart';
import '../../core/ngay.dart';
import '../../core/thoi_gian.dart';
import '../../core/thong_ke.dart';
import '../../data/models.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../l10n/nhan.dart';
import '../../state/app_state.dart';
import '../../widgets/bieu_do.dart';
import '../../widgets/bieu_tuong.dart';
import '../../widgets/chung.dart';
import '../giao_dich/giao_dich_screen.dart';

class PhanTichScreen extends StatelessWidget {
  const PhanTichScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(t.analysisScreenTitle),
          bottom: TabBar(
            tabs: [
              Tab(text: t.analysisTabUnplanned),
              Tab(text: t.analysisTabDebtScenario),
            ],
          ),
        ),
        body: const TabBarView(children: [_NgoaiDuTinh(), _KichBan()]),
      ),
    );
  }
}

// ---------------------------------------------------------------- Ngoài dự tính

class _NgoaiDuTinh extends StatefulWidget {
  const _NgoaiDuTinh();

  @override
  State<_NgoaiDuTinh> createState() => _NgoaiDuTinhState();
}

class _NgoaiDuTinhState extends State<_NgoaiDuTinh> {
  Ky _ky = Ky.hienTai(LoaiKy.thang);

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final kq = ngoaiDuTinh(khoans: s.khoans, suKiens: s.suKiens, ds: s.giaoDichs, tu: _ky.dau, den: _ky.sau);
    final duPhong = trungBinhNgoaiDuTinh(khoans: s.khoans, suKiens: s.suKiens, ds: s.giaoDichs, den: homNay());
    final cs = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: ChonKy(
            ky: _ky,
            cacLoai: const [LoaiKy.tuan, LoaiKy.thang, LoaiKy.quy, LoaiKy.nam],
            onChanged: (k) => setState(() => _ky = k),
          ),
        ),
        Card(
          margin: const EdgeInsets.all(16),
          color: kq.tongNgoai > 0 ? cs.tertiaryContainer : null,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Chi ngoài dự tính'),
                TextTien(kq.tongNgoai, style: Theme.of(context).textTheme.headlineSmall, mau: mauChi),
                Text('= ${phanTram(kq.tiLe)} tổng chi ${tien(kq.tongChi)}'),
                if (kq.tongThuNgoai > 0)
                  Text('Thu ngoài dự tính: ${tien(kq.tongThuNgoai)}', style: const TextStyle(color: mauThu)),
                const Divider(),
                Text('Trung bình 6 tháng trước: ${tien(duPhong)}/tháng'),
                const Text('→ Nên trích quỹ dự phòng khoảng số này mỗi tháng.', style: TextStyle(fontSize: 12)),
              ],
            ),
          ),
        ),
        if (kq.tongNgoai == 0)
          const TrangThaiTrong(icon: Icons.verified_outlined, noiDung: 'Không có khoản ngoài dự tính trong kỳ này'),
        if (kq.top().isNotEmpty) ...[
          const TieuDeMuc('Lớn nhất'),
          for (final g in kq.top()) DongGiaoDich(g, hienNgayGd: true),
        ],
        if (kq.vuot.isNotEmpty) ...[
          const TieuDeMuc('Chi vượt dự kiến'),
          for (final d in kq.vuot)
            ListTile(
              leading: Icon(
                iconDanhMuc(s.danhMuc(d.danhMucId)),
                color: Color(s.danhMuc(d.danhMucId)?.mau ?? 0xFF757575),
              ),
              title: Text(s.danhMuc(d.danhMucId)?.ten ?? 'Chưa phân loại'),
              subtitle: Text('Dự kiến ${tien(d.duKien)} · thực tế ${tien(d.thucTeTrongKeHoach)}'),
              trailing: TextTien(d.vuot, mau: mauChi),
            ),
        ],
        if (kq.coCo.isNotEmpty) ...[
          TieuDeMuc('Đã đánh dấu "ngoài kế hoạch" (${kq.coCo.length})'),
          for (final g in kq.coCo) DongGiaoDich(g, hienNgayGd: true),
        ],
        if (kq.khongCoKeHoach.isNotEmpty) ...[
          TieuDeMuc('Danh mục chưa có dự kiến (${kq.khongCoKeHoach.length})'),
          for (final g in kq.khongCoKeHoach) DongGiaoDich(g, hienNgayGd: true),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------- Kịch bản trả nợ

class _KichBan extends StatefulWidget {
  const _KichBan();

  @override
  State<_KichBan> createState() => _KichBanState();
}

class _KichBanState extends State<_KichBan> {
  int? _nganSach;
  ChienLuoc _chienLuoc = ChienLuoc.laiCaoTruoc;
  int _tuThang = 0;
  int? _tangThem;
  double _soNamMucTieu = 5;
  Key _khoaONhap = UniqueKey();

  List<KhoanNoMoPhong> _cacNo(AppState s) => [
    for (final n in s.nos.where((n) => n.loai == LoaiNo.diVay && !n.tatToan))
      if (s.conNoCua(n) > 0)
        KhoanNoMoPhong(ten: n.ten, duNo: s.conNoCua(n), laiSuatNam: n.laiSuatNam ?? 0, traToiThieu: n.traToiThieu ?? 0),
    for (final v in s.vis.where((v) => v.loai.laThe))
      if (s.soDu(v.id!) < 0) KhoanNoMoPhong(ten: v.ten, duNo: -s.soDu(v.id!), laiSuatNam: v.laiSuatNam ?? 0),
  ];

  String _thoiGian(int thang) {
    final nam = thang ~/ 12, du = thang % 12;
    return [if (nam > 0) '$nam năm', if (du > 0 || nam == 0) '$du tháng'].join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final cacNo = _cacNo(s);
    if (cacNo.isEmpty) {
      return const TrangThaiTrong(
        icon: Icons.celebration_outlined,
        noiDung: 'Không có khoản nợ nào đang mở.\nThêm khoản vay ở tab "Nợ" để mô phỏng.',
      );
    }
    final h = homNay();
    final thuTB = trungBinhThang(s.khoans, s.suKiens, HuongTien.thu, h);
    final chiTB = trungBinhThang(s.khoans, s.suKiens, HuongTien.chi, h);
    final tongToiThieu = cacNo.fold<int>(0, (t, n) => t + n.traToiThieu);
    final macDinh = math.max(thuTB - chiTB, tongToiThieu);
    final nganSach = _nganSach ?? macDinh;
    final tongDuNo = cacNo.fold<int>(0, (t, n) => t + n.duNo);

    final hienTai = moPhongTraNo(cacNo: cacNo, nganSachThang: nganSach, chienLuoc: _chienLuoc);
    final coKichBan = (_tangThem ?? 0) > 0;
    final kichBan = coKichBan
        ? moPhongTraNo(
            cacNo: cacNo,
            nganSachThang: nganSach,
            chienLuoc: _chienLuoc,
            dieuChinh: [DieuChinhThu(_tuThang, _tangThem!)],
          )
        : null;

    final soThangMT = (_soNamMucTieu * 12).round();
    final canMT = timNganSachCan(cacNo: cacNo, soThangMucTieu: soThangMT, chienLuoc: _chienLuoc);
    final tangMT = timTangThuCan(
      cacNo: cacNo,
      nganSachHienTai: nganSach,
      soThangMucTieu: soThangMT,
      tuThang: _tuThang,
      chienLuoc: _chienLuoc,
    );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Tổng dư nợ hiện tại', style: Theme.of(context).textTheme.labelLarge),
                TextTien(tongDuNo, style: Theme.of(context).textTheme.headlineSmall, mau: mauChi),
                for (final n in cacNo)
                  Text(
                    '• ${n.ten}: ${tien(n.duNo)}'
                    '${n.laiSuatNam > 0 ? ' · ${(n.laiSuatNam * 100).toStringAsFixed(1)}%/năm' : ' · không lãi'}'
                    '${n.traToiThieu > 0 ? ' · tối thiểu ${tienGon(n.traToiThieu)}' : ''}',
                  ),
                const Divider(),
                Text('Theo kế hoạch (trung bình tháng): thu ${tien(thuTB)} · chi ${tien(chiTB)}'),
                Text('→ dư ${tien(thuTB - chiTB)}/tháng để trả nợ', style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        ONhapTien(
          key: _khoaONhap,
          nhan: 'Mỗi tháng dành để trả nợ',
          giaTri: nganSach,
          onChanged: (v) => setState(() => _nganSach = v),
        ),
        if (_nganSach != null)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => setState(() {
                _nganSach = null;
                _khoaONhap = UniqueKey();
              }),
              child: Text('Dùng số theo kế hoạch (${tien(macDinh)})'),
            ),
          ),
        const SizedBox(height: 8),
        SegmentedButton<ChienLuoc>(
          showSelectedIcon: false,
          segments: [for (final c in ChienLuoc.values) ButtonSegment(value: c, label: Text(tenChienLuoc(context, c)))],
          selected: {_chienLuoc},
          onSelectionChanged: (v) => setState(() => _chienLuoc = v.first),
        ),
        const SizedBox(height: 12),
        _ketQua(context, 'Hiện tại', hienTai, cacNo),

        // ---------- Kịch bản tăng thu nhập
        const TieuDeMuc('Kịch bản: nếu thu nhập tăng'),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<int>(
                initialValue: _tuThang,
                decoration: const InputDecoration(labelText: 'Từ tháng', border: OutlineInputBorder()),
                items: [
                  for (var i = 0; i <= 36; i++)
                    DropdownMenuItem(value: i, child: Text(hienThang(congThang(dauThang(h), i, ngayGoc: 1)))),
                ],
                onChanged: (v) => setState(() => _tuThang = v ?? 0),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ONhapTien(
                nhan: 'Tăng thêm/tháng',
                giaTri: _tangThem,
                onChanged: (v) => setState(() => _tangThem = v),
              ),
            ),
          ],
        ),
        if (kichBan != null) ...[
          const SizedBox(height: 8),
          _ketQua(context, 'Kịch bản', kichBan, cacNo),
          if (hienTai.hetNo && kichBan.hetNo)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Hết nợ sớm hơn ${_thoiGian(hienTai.soThangHetNo! - kichBan.soThangHetNo!)}, '
                'bớt ${tien(hienTai.tongLai - kichBan.tongLai)} tiền lãi.',
                style: const TextStyle(fontWeight: FontWeight.bold, color: mauThu),
              ),
            ),
        ],
        const TieuDeMuc('Dư nợ theo thời gian'),
        _bieuDo(hienTai, kichBan),

        // ---------- Bài toán ngược
        const TieuDeMuc('Muốn hết nợ sau bao lâu?'),
        Row(
          children: [
            Expanded(
              child: Slider(
                value: _soNamMucTieu,
                min: 1,
                max: 15,
                divisions: 28,
                label: '${_soNamMucTieu.toStringAsFixed(_soNamMucTieu % 1 == 0 ? 0 : 1)} năm',
                onChanged: (v) => setState(() => _soNamMucTieu = v),
              ),
            ),
            Text('${_soNamMucTieu.toStringAsFixed(_soNamMucTieu % 1 == 0 ? 0 : 1)} năm'),
          ],
        ),
        Card(
          color: Theme.of(context).colorScheme.secondaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: canMT == null
                ? const Text('Không tính được (số tiền quá lớn).')
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Hết nợ trước ${hienThang(congThang(dauThang(h), soThangMT - 1, ngayGoc: 1))}:'),
                      Text(
                        '• Cần dành ${tien(canMT)}/tháng cho trả nợ (từ tháng này)',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '• Thu nhập cần ≈ chi dự kiến ${tienGon(chiTB)} + ${tienGon(canMT)} = ${tien(chiTB + canMT)}/tháng',
                      ),
                      Text(
                        canMT <= nganSach
                            ? '• Mức hiện tại (${tienGon(nganSach)}) đã đủ ✔'
                            : '• So với mức hiện tại cần thêm ${tien(canMT - nganSach)}/tháng',
                      ),
                      if (_tuThang > 0)
                        Text(
                          tangMT == null
                              ? '• Nếu chỉ tăng từ ${hienThang(congThang(dauThang(h), _tuThang, ngayGoc: 1))} thì không kịp'
                              : '• Nếu tăng từ ${hienThang(congThang(dauThang(h), _tuThang, ngayGoc: 1))}: cần tăng ${tien(tangMT)}/tháng',
                        ),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 8),
        _bangMucTieu(cacNo, chiTB),
        const SizedBox(height: 8),
        Text(
          'Giả định: lãi suất không đổi, lãi tính hằng tháng trên dư nợ; thu nhập là số thực nhận. '
          'Không cần nhập khoản trả nợ vào kế hoạch chi (sẽ bị tính hai lần).',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _ketQua(BuildContext context, String ten, KetQuaMoPhong kq, List<KhoanNoMoPhong> cacNo) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(ten, style: Theme.of(context).textTheme.titleSmall),
            if (!kq.hetNo)
              const Text(
                'Không hết nợ được: số tiền trả mỗi tháng chưa đủ bù tiền lãi.',
                style: TextStyle(color: mauChi, fontWeight: FontWeight.bold),
              )
            else ...[
              Text(
                'Hết nợ: tháng ${hienThang(kq.thangHetNo!)} (sau ${_thoiGian(kq.soThangHetNo!)})',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text('Tổng lãi phải trả: ${tien(kq.tongLai)}'),
              if (cacNo.length > 1)
                for (var i = 0; i < cacNo.length; i++)
                  if (kq.thangHetNoTungKhoan[i] != null && kq.thangHetNoTungKhoan[i]! > 0)
                    Text(
                      '  • ${cacNo[i].ten}: ${hienThang(congThang(kq.batDau, kq.thangHetNoTungKhoan[i]! - 1, ngayGoc: 1))}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _bieuDo(KetQuaMoPhong a, KetQuaMoPhong? b) {
    final soThang = math.min(240, math.max(a.cacThang.length, b?.cacThang.length ?? 0));
    if (soThang < 2) return const SizedBox.shrink();
    List<double> chuoi(KetQuaMoPhong kq, int tongNo) => [
      tongNo.toDouble(),
      for (var i = 0; i < soThang; i++) i < kq.cacThang.length ? kq.cacThang[i].tongDuNo.toDouble() : 0,
    ];
    final s = context.read<AppState>();
    final tong = _cacNo(s).fold<int>(0, (t, n) => t + n.duNo);
    final bd = dauThang(homNay());
    return Column(
      children: [
        BieuDoDuong(
          duong: [
            DuongBieuDo('Hiện tại', chuoi(a, tong), mauChi),
            if (b != null) DuongBieuDo('Kịch bản', chuoi(b, tong), mauThu, netDut: true),
          ],
          nhanX: (i) => hienThang(congThang(bd, i, ngayGoc: 1)),
        ),
        ChuThich([('Hiện tại', mauChi), if (b != null) ('Kịch bản', mauThu)]),
      ],
    );
  }

  Widget _bangMucTieu(List<KhoanNoMoPhong> cacNo, int chiTB) {
    const cacNam = [1, 2, 3, 5, 7, 10];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Table(
          children: [
            const TableRow(
              children: [
                Text('Hết nợ sau', style: TextStyle(fontWeight: FontWeight.bold)),
                Text(
                  'Dành trả nợ/tháng',
                  textAlign: TextAlign.right,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  'Thu nhập cần',
                  textAlign: TextAlign.right,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            for (final n in cacNam)
              () {
                final can = timNganSachCan(cacNo: cacNo, soThangMucTieu: n * 12, chienLuoc: _chienLuoc);
                return TableRow(
                  children: [
                    Text('$n năm'),
                    Text(can == null ? '—' : tienGon(can), textAlign: TextAlign.right),
                    Text(can == null ? '—' : tienGon(chiTB + can), textAlign: TextAlign.right),
                  ],
                );
              }(),
          ],
        ),
      ),
    );
  }
}
