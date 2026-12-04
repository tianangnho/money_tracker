// Các biểu đồ dùng lại: cột đôi thu/chi, donut cơ cấu, đường (số dư / dư nợ).
// Số trên trục viết gọn (1,5tr), chạm vào cột/điểm hiện số đầy đủ.

import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../core/dinh_dang.dart';
import '../core/thong_ke.dart';
import '../l10n/gen/app_localizations.dart';
import 'bieu_tuong.dart';

double _buocTruc(double max) {
  if (max <= 0) return 1;
  final tho = max / 4;
  final mu = math.pow(10, (math.log(tho) / math.ln10).floor()).toDouble();
  for (final h in [1, 2, 2.5, 5, 10]) {
    if (h * mu >= tho) return h * mu;
  }
  return 10 * mu;
}

Widget _nhanTruc(String s, BuildContext context) =>
    Text(s, style: TextStyle(fontSize: 10, color: Theme.of(context).colorScheme.onSurfaceVariant));

// ---------------------------------------------------------------- Cột đôi Thu/Chi

class BieuDoThuChi extends StatelessWidget {
  final List<TongThuChi> duLieu;
  final List<String> nhan;
  const BieuDoThuChi({super.key, required this.duLieu, required this.nhan});

  @override
  Widget build(BuildContext context) {
    final maxY = duLieu.fold<int>(0, (m, d) => math.max(m, math.max(d.thu, d.chi))).toDouble();
    if (maxY == 0) {
      return SizedBox(height: 60, child: Center(child: Text(AppLocalizations.of(context).chartNoIncomeExpense)));
    }
    final buoc = _buocTruc(maxY);
    final nhieu = duLieu.length > 12;
    final buocNhan = duLieu.length > 20 ? 5 : (duLieu.length > 12 ? 3 : 1);
    return SizedBox(
      height: 200,
      child: BarChart(
        BarChartData(
          maxY: (maxY / buoc).ceil() * buoc,
          alignment: BarChartAlignment.spaceAround,
          gridData: FlGridData(show: true, drawVerticalLine: false, horizontalInterval: buoc),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                interval: buoc,
                getTitlesWidget: (v, meta) => _nhanTruc(tienGon(v), context),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 22,
                getTitlesWidget: (v, meta) {
                  final i = v.toInt();
                  if (i < 0 || i >= nhan.length || i % buocNhan != 0) return const SizedBox.shrink();
                  return Padding(padding: const EdgeInsets.only(top: 4), child: _nhanTruc(nhan[i], context));
                },
              ),
            ),
          ),
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) => Theme.of(context).colorScheme.inverseSurface,
              getTooltipItem: (group, gi, rod, ri) => BarTooltipItem(
                '${nhan[group.x]}\n${ri == 0 ? AppLocalizations.of(context).txnTypeIncome : AppLocalizations.of(context).txnTypeExpense}: ${tien(rod.toY.round())}',
                TextStyle(color: Theme.of(context).colorScheme.onInverseSurface, fontSize: 12),
              ),
            ),
          ),
          barGroups: [
            for (var i = 0; i < duLieu.length; i++)
              BarChartGroupData(
                x: i,
                barsSpace: 1,
                barRods: [
                  BarChartRodData(toY: duLieu[i].thu.toDouble(), color: mauThu, width: nhieu ? 3 : 8),
                  BarChartRodData(toY: duLieu[i].chi.toDouble(), color: mauChi, width: nhieu ? 3 : 8),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- Cột chồng + đường trung bình

class PhanCot {
  final String ten;
  final Color mau;
  const PhanCot(this.ten, this.mau);
}

/// Mỗi cột là tổng các phần chồng lên nhau ([giaTri][cột][phần]); [trungBinh] vẽ thành đường ngang nét đứt.
class BieuDoCotChong extends StatelessWidget {
  final List<PhanCot> phan;
  final List<List<int>> giaTri;
  final List<String> nhan;

  /// Nhãn đầy đủ khi chạm vào cột (vd ngày đầy đủ).
  final List<String> nhanDai;
  final int? trungBinh;
  final String? nhanTrungBinh;
  const BieuDoCotChong({
    super.key,
    required this.phan,
    required this.giaTri,
    required this.nhan,
    required this.nhanDai,
    this.trungBinh,
    this.nhanTrungBinh,
  });

  @override
  Widget build(BuildContext context) {
    final tong = [for (final c in giaTri) c.fold<int>(0, (s, v) => s + v)];
    final maxY = math.max(tong.fold<int>(0, math.max), trungBinh ?? 0).toDouble();
    final buoc = _buocTruc(math.max(maxY, 1));
    final soCot = giaTri.length;
    final buocNhan = math.max(1, (soCot / 8).ceil());
    final rong = soCot > 45 ? 3.0 : (soCot > 20 ? 6.0 : 12.0);
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      height: 220,
      child: BarChart(
        BarChartData(
          maxY: math.max(1, (maxY / buoc).ceil()) * buoc,
          alignment: BarChartAlignment.spaceAround,
          gridData: FlGridData(show: true, drawVerticalLine: false, horizontalInterval: buoc),
          borderData: FlBorderData(show: false),
          extraLinesData: ExtraLinesData(
            horizontalLines: [
              if (trungBinh != null && trungBinh! > 0)
                HorizontalLine(
                  y: trungBinh!.toDouble(),
                  color: cs.primary,
                  strokeWidth: 1.5,
                  dashArray: [6, 4],
                  label: HorizontalLineLabel(
                    show: nhanTrungBinh != null,
                    alignment: Alignment.topRight,
                    style: TextStyle(fontSize: 10, color: cs.primary),
                    labelResolver: (_) => nhanTrungBinh ?? '',
                  ),
                ),
            ],
          ),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                interval: buoc,
                getTitlesWidget: (v, meta) => _nhanTruc(tienGon(v), context),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 22,
                getTitlesWidget: (v, meta) {
                  final i = v.toInt();
                  if (i < 0 || i >= nhan.length || i % buocNhan != 0) return const SizedBox.shrink();
                  return Padding(padding: const EdgeInsets.only(top: 4), child: _nhanTruc(nhan[i], context));
                },
              ),
            ),
          ),
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) => cs.inverseSurface,
              fitInsideHorizontally: true,
              fitInsideVertically: true,
              getTooltipItem: (group, gi, rod, ri) => BarTooltipItem(
                [
                  '${nhanDai[group.x]}: ${tien(tong[group.x])}',
                  for (var j = 0; j < phan.length; j++)
                    if (giaTri[group.x][j] > 0) '${phan[j].ten}: ${tien(giaTri[group.x][j])}',
                ].join('\n'),
                TextStyle(color: cs.onInverseSurface, fontSize: 12),
              ),
            ),
          ),
          barGroups: [
            for (var i = 0; i < soCot; i++)
              BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: tong[i].toDouble(),
                    width: rong,
                    color: Colors.transparent,
                    borderRadius: BorderRadius.zero,
                    rodStackItems: () {
                      var day = 0.0;
                      return [
                        for (var j = 0; j < phan.length; j++)
                          () {
                            final tren = day + giaTri[i][j];
                            final item = BarChartRodStackItem(day, tren, phan[j].mau);
                            day = tren;
                            return item;
                          }(),
                      ];
                    }(),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- Donut + bảng xếp hạng

class LatBieuDo {
  final String ten;
  final int giaTri;
  final Color mau;
  final IconData? icon;
  const LatBieuDo(this.ten, this.giaTri, this.mau, {this.icon});
}

class BieuDoTron extends StatelessWidget {
  final List<LatBieuDo> lat;
  final String nhanGiua;
  const BieuDoTron({super.key, required this.lat, required this.nhanGiua});

  @override
  Widget build(BuildContext context) {
    final tong = lat.fold<int>(0, (s, l) => s + l.giaTri);
    if (tong == 0) {
      return SizedBox(height: 60, child: Center(child: Text(AppLocalizations.of(context).chartNoExpense)));
    }
    return Column(
      children: [
        SizedBox(
          height: 180,
          child: Stack(
            alignment: Alignment.center,
            children: [
              PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 55,
                  sections: [
                    for (final l in lat)
                      PieChartSectionData(value: l.giaTri.toDouble(), color: l.mau, radius: 28, showTitle: false),
                  ],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(nhanGiua, style: Theme.of(context).textTheme.labelSmall),
                  Text(tienGon(tong), style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        for (final l in lat)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                Icon(l.icon ?? Icons.circle, size: 16, color: l.mau),
                const SizedBox(width: 8),
                Expanded(flex: 3, child: Text(l.ten, overflow: TextOverflow.ellipsis)),
                Expanded(
                  flex: 3,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: l.giaTri / tong,
                      minHeight: 6,
                      color: l.mau,
                      backgroundColor: l.mau.withValues(alpha: 0.12),
                    ),
                  ),
                ),
                SizedBox(width: 70, child: Text(tienGon(l.giaTri), textAlign: TextAlign.right)),
                SizedBox(width: 40, child: Text(phanTram(l.giaTri / tong), textAlign: TextAlign.right)),
              ],
            ),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------- Đường

class DuongBieuDo {
  final String ten;
  final List<double> giaTri;
  final Color mau;
  final bool netDut;
  const DuongBieuDo(this.ten, this.giaTri, this.mau, {this.netDut = false});
}

class BieuDoDuong extends StatelessWidget {
  final List<DuongBieuDo> duong;
  final String Function(int i) nhanX;
  final double chieuCao;
  const BieuDoDuong({super.key, required this.duong, required this.nhanX, this.chieuCao = 220});

  @override
  Widget build(BuildContext context) {
    final soDiem = duong.fold<int>(0, (m, d) => math.max(m, d.giaTri.length));
    if (soDiem < 2) {
      return SizedBox(height: 60, child: Center(child: Text(AppLocalizations.of(context).chartNotEnoughData)));
    }
    final maxY = duong.expand((d) => d.giaTri).fold<double>(0, math.max);
    final minY = duong.expand((d) => d.giaTri).fold<double>(0, math.min);
    final buoc = _buocTruc(math.max(maxY - minY, 1));
    final buocX = math.max(1, (soDiem / 5).ceil()).toDouble();
    return SizedBox(
      height: chieuCao,
      child: LineChart(
        LineChartData(
          minY: (minY / buoc).floor() * buoc,
          maxY: (maxY / buoc).ceil() * buoc,
          gridData: FlGridData(show: true, drawVerticalLine: false, horizontalInterval: buoc),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 44,
                interval: buoc,
                getTitlesWidget: (v, meta) => _nhanTruc(tienGon(v), context),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 22,
                interval: buocX,
                getTitlesWidget: (v, meta) {
                  if (v != v.roundToDouble()) return const SizedBox.shrink();
                  return Padding(padding: const EdgeInsets.only(top: 4), child: _nhanTruc(nhanX(v.toInt()), context));
                },
              ),
            ),
          ),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => Theme.of(context).colorScheme.inverseSurface,
              getTooltipItems: (spots) => [
                for (final s in spots)
                  LineTooltipItem(
                    '${s.barIndex == 0 ? '${nhanX(s.x.toInt())}\n' : ''}${duong[s.barIndex].ten}: ${tien(s.y.round())}',
                    TextStyle(color: Theme.of(context).colorScheme.onInverseSurface, fontSize: 12),
                  ),
              ],
            ),
          ),
          lineBarsData: [
            for (final d in duong)
              LineChartBarData(
                spots: [for (var i = 0; i < d.giaTri.length; i++) FlSpot(i.toDouble(), d.giaTri[i])],
                color: d.mau,
                barWidth: 2.5,
                isCurved: false,
                dashArray: d.netDut ? [6, 4] : null,
                dotData: const FlDotData(show: false),
                belowBarData: BarAreaData(show: !d.netDut, color: d.mau.withValues(alpha: 0.12)),
              ),
          ],
        ),
      ),
    );
  }
}

/// Chú thích màu cho biểu đồ nhiều đường/cột.
class ChuThich extends StatelessWidget {
  final List<(String, Color)> muc;
  const ChuThich(this.muc, {super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 16,
      children: [
        for (final (ten, mau) in muc)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(color: mau, borderRadius: BorderRadius.circular(2)),
              ),
              const SizedBox(width: 4),
              Text(ten, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
      ],
    );
  }
}
