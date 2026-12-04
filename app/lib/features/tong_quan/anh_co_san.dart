// Hình có sẵn trong thư mục assets/images (đóng gói cùng app) dùng cho mục tiêu.
// Mục tiêu lưu hình có sẵn dưới dạng "asset:assets/images/<tên>", hình người dùng chọn là đường dẫn file.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:path/path.dart' as p;

const tienToAnhCoSan = 'asset:';
const thuMucAnhCoSan = 'assets/images/';

/// Hình mặc định khi mục tiêu chưa chọn hình.
const anhMacDinh = 'assets/images/con_be.gif';

const _duoiAnh = {'.jpg', '.jpeg', '.png', '.webp', '.gif', '.svg'};

/// Tên asset nếu [duongDan] là hình có sẵn, ngược lại null.
String? assetCua(String? duongDan) =>
    duongDan != null && duongDan.startsWith(tienToAnhCoSan) ? duongDan.substring(tienToAnhCoSan.length) : null;

String maAnhCoSan(String asset) => '$tienToAnhCoSan$asset';

List<String>? _dsDaTai;

/// Danh sách hình trong assets/images, hình mặc định đứng đầu, còn lại theo tên.
Future<List<String>> dsAnhCoSan() async {
  if (_dsDaTai != null) return _dsDaTai!;
  final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
  final ds =
      manifest
          .listAssets()
          .where((a) => a.startsWith(thuMucAnhCoSan) && _duoiAnh.contains(p.url.extension(a).toLowerCase()))
          .toList()
        ..sort();
  if (ds.remove(anhMacDinh)) ds.insert(0, anhMacDinh);
  return _dsDaTai = ds;
}

/// Hình vuông bo góc của mục tiêu: hình có sẵn, file người dùng chọn, hoặc hình mặc định.
class AnhMucTieu extends StatelessWidget {
  final String? path;
  final double kichThuoc;
  const AnhMucTieu({super.key, required this.path, required this.kichThuoc});

  @override
  Widget build(BuildContext context) {
    final path = this.path;
    final asset = assetCua(path);
    final Widget hinh;
    if (asset != null) {
      hinh = _hinhAsset(asset);
    } else if (path != null && path.isNotEmpty && File(path).existsSync()) {
      hinh = Image.file(File(path), fit: BoxFit.cover, errorBuilder: (_, _, _) => _hinhAsset(anhMacDinh));
    } else {
      hinh = _hinhAsset(anhMacDinh);
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(width: kichThuoc, height: kichThuoc, child: hinh),
    );
  }

  static Widget _hinhAsset(String asset) {
    if (p.url.extension(asset).toLowerCase() == '.svg') return SvgPicture.asset(asset, fit: BoxFit.cover);
    return Image.asset(
      asset,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => const ColoredBox(color: Color(0x22000000), child: Icon(Icons.image_not_supported)),
    );
  }
}
