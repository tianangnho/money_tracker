// Thành phần giao diện dùng chung.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/dinh_dang.dart';
import '../core/ngay.dart';
import '../core/thoi_gian.dart';
import '../l10n/gen/app_localizations.dart';
import '../l10n/nhan.dart';

// ---------------------------------------------------------------- Ô nhập tiền (đơn vị nghìn)

/// Định dạng ô nhập theo nghìn đồng: nhóm số bằng dấu chấm, dấu '.' vừa gõ trên bàn phím số
/// được hiểu là dấu phẩy thập phân (phần lẻ dưới 1.000 đ).
class _DinhDangNghin extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var text = newValue.text;
    final viTri = newValue.selection.baseOffset;
    // Ký tự vừa gõ là '.' -> đổi thành ',' (nếu chưa có dấu phẩy).
    if (text.length == oldValue.text.length + 1 && viTri > 0 && viTri <= text.length && text[viTri - 1] == '.') {
      if (!oldValue.text.contains(',')) {
        text = '${text.substring(0, viTri - 1)},${text.substring(viTri)}';
      } else {
        text = oldValue.text;
      }
    }
    final moi = chuanHoaNhapNghin(text);
    return TextEditingValue(
      text: moi,
      selection: TextSelection.collapsed(offset: moi.length),
    );
  }
}

/// Ô nhập số tiền. Gõ theo NGHÌN đồng: 1 = 1.000 ₫, 30 = 30.000 ₫, 1,5 = 1.500 ₫.
/// Dòng dưới ô luôn hiện số tiền đầy đủ.
class ONhapTien extends StatefulWidget {
  final String nhan;
  final int? giaTri;
  final ValueChanged<int?> onChanged;
  final bool autofocus;
  final String? goiY;
  final bool lon;

  const ONhapTien({
    super.key,
    required this.nhan,
    required this.giaTri,
    required this.onChanged,
    this.autofocus = false,
    this.goiY,
    this.lon = false,
  });

  @override
  State<ONhapTien> createState() => _ONhapTienState();
}

class _ONhapTienState extends State<ONhapTien> {
  late final TextEditingController _ctl = TextEditingController(
    text: widget.giaTri == null ? '' : hienNghin(widget.giaTri!),
  );
  int? _soDong;

  @override
  void initState() {
    super.initState();
    _soDong = widget.giaTri;
  }

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final day = _soDong == null ? (widget.goiY ?? t.amountInputHintDefault) : '= ${tien(_soDong!)}';
    return TextField(
      controller: _ctl,
      autofocus: widget.autofocus,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [_DinhDangNghin()],
      style: widget.lon ? Theme.of(context).textTheme.headlineSmall : null,
      decoration: InputDecoration(
        labelText: widget.nhan,
        suffixText: t.amountSuffixThousand,
        helperText: day,
        helperStyle: TextStyle(
          fontWeight: _soDong == null ? FontWeight.normal : FontWeight.bold,
          color: _soDong == null ? null : Theme.of(context).colorScheme.primary,
        ),
        border: const OutlineInputBorder(),
      ),
      onChanged: (s) {
        setState(() => _soDong = docNghin(s));
        widget.onChanged(_soDong);
      },
    );
  }
}

// ---------------------------------------------------------------- Hiển thị tiền

class TextTien extends StatelessWidget {
  final int soTien;
  final Color? mau;
  final TextStyle? style;
  final bool coDau;
  const TextTien(this.soTien, {super.key, this.mau, this.style, this.coDau = false});

  @override
  Widget build(BuildContext context) {
    return Text(
      coDau ? tienCoDau(soTien) : tien(soTien),
      style: (style ?? const TextStyle()).copyWith(color: mau, fontFeatures: const [FontFeature.tabularFigures()]),
    );
  }
}

// ---------------------------------------------------------------- Chọn kỳ

class ChonKy extends StatelessWidget {
  final Ky ky;
  final ValueChanged<Ky> onChanged;
  final List<LoaiKy> cacLoai;

  const ChonKy({super.key, required this.ky, required this.onChanged, this.cacLoai = LoaiKy.values});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<LoaiKy>(
            showSelectedIcon: false,
            segments: [for (final l in cacLoai) ButtonSegment(value: l, label: Text(tenLoaiKy(context, l)))],
            selected: {ky.loai},
            onSelectionChanged: (s) => onChanged(Ky.chua(s.first, ky.laHienTai ? homNay() : ky.dau)),
          ),
        ),
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left),
              tooltip: t.commonPreviousPeriod,
              onPressed: () => onChanged(ky.truoc),
            ),
            Expanded(
              child: TextButton(
                onPressed: ky.laHienTai ? null : () => onChanged(Ky.hienTai(ky.loai)),
                child: Text(ky.nhan, style: Theme.of(context).textTheme.titleMedium),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right),
              tooltip: t.commonNextPeriod,
              onPressed: () => onChanged(ky.tiep),
            ),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- Khác

class TrangThaiTrong extends StatelessWidget {
  final IconData icon;
  final String noiDung;
  const TrangThaiTrong({super.key, required this.icon, required this.noiDung});

  @override
  Widget build(BuildContext context) {
    final mau = Theme.of(context).colorScheme.outline;
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48, color: mau),
          const SizedBox(height: 12),
          Text(
            noiDung,
            textAlign: TextAlign.center,
            style: TextStyle(color: mau),
          ),
        ],
      ),
    );
  }
}

class TieuDeMuc extends StatelessWidget {
  final String text;
  final Widget? trailing;
  const TieuDeMuc(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 8, 4),
      child: Row(
        children: [
          Expanded(child: Text(text, style: Theme.of(context).textTheme.titleMedium)),
          ?trailing,
        ],
      ),
    );
  }
}

/// Hộp xác nhận. [nguyHiem]: nút đồng ý màu đỏ (xoá, đặt lại...).
Future<bool> xacNhan(
  BuildContext context,
  String cauHoi, {
  String? dongY,
  String? tieuDe,
  bool nguyHiem = false,
}) async {
  final t = AppLocalizations.of(context);
  final cs = Theme.of(context).colorScheme;
  final kq = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      icon: nguyHiem ? Icon(Icons.warning_amber_rounded, color: cs.error) : null,
      title: tieuDe == null ? null : Text(tieuDe),
      content: Text(cauHoi),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: Text(t.commonCancel)),
        FilledButton(
          style: nguyHiem ? FilledButton.styleFrom(backgroundColor: cs.error, foregroundColor: cs.onError) : null,
          onPressed: () => Navigator.pop(c, true),
          child: Text(dongY ?? t.commonDelete),
        ),
      ],
    ),
  );
  return kq ?? false;
}

void thongBao(BuildContext context, String noiDung) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(noiDung)));
}

Future<DateTime?> chonNgay(BuildContext context, DateTime ban) =>
    showDatePicker(context: context, initialDate: ban, firstDate: DateTime(2000), lastDate: DateTime(2100));

/// Dòng chọn ngày trong form.
class DongChonNgay extends StatelessWidget {
  final String nhan;
  final DateTime? ngay;
  final ValueChanged<DateTime?> onChanged;
  final bool choXoa;
  const DongChonNgay({super.key, required this.nhan, required this.ngay, required this.onChanged, this.choXoa = false});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.calendar_month),
      title: Text(nhan),
      subtitle: Text(ngay == null ? t.commonDateNotChosen : '${tenThu(ngay!)}, ${hienNgay(ngay!)}'),
      trailing: choXoa && ngay != null
          ? IconButton(icon: const Icon(Icons.clear), onPressed: () => onChanged(null))
          : null,
      onTap: () async {
        final d = await chonNgay(context, ngay ?? homNay());
        if (d != null) onChanged(d);
      },
    );
  }
}

/// Thanh tiến độ có màu theo ngưỡng: < 80% xanh, 80–100% vàng, > 100% đỏ.
class ThanhTienDo extends StatelessWidget {
  final double tiLe;
  const ThanhTienDo(this.tiLe, {super.key});

  @override
  Widget build(BuildContext context) {
    final mau = tiLe > 1
        ? mauDo
        : tiLe >= 0.8
        ? const Color(0xFFF9A825)
        : const Color(0xFF43A047);
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: LinearProgressIndicator(
        value: tiLe.clamp(0, 1).toDouble(),
        minHeight: 8,
        color: mau,
        backgroundColor: mau.withValues(alpha: 0.15),
      ),
    );
  }
}

const mauDo = Color(0xFFC62828);
