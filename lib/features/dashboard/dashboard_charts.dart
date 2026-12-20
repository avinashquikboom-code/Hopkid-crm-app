import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';

class DashboardChartsSection extends StatelessWidget {
  const DashboardChartsSection({
    super.key,
    required this.salesTrend,
    required this.paymentBreakdown,
  });

  final List<Map<String, dynamic>> salesTrend;
  final List<Map<String, dynamic>> paymentBreakdown;

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 760;

    if (isWide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 3, child: _SalesTrendCard(data: salesTrend)),
          const SizedBox(width: 12),
          Expanded(flex: 2, child: _PaymentDonutCard(data: paymentBreakdown)),
        ],
      );
    }

    return Column(
      children: [
        _SalesTrendCard(data: salesTrend),
        const SizedBox(height: 12),
        _PaymentDonutCard(data: paymentBreakdown),
      ],
    );
  }
}

class _SalesTrendCard extends StatelessWidget {
  const _SalesTrendCard({required this.data});
  final List<Map<String, dynamic>> data;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Sales Trend',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
            ),
            const Text(
              'Daily net sales performance',
              style: TextStyle(fontSize: 11, color: AppColors.secondaryText),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 170,
              width: double.infinity,
              child: data.isEmpty
                  ? const Center(child: Text('No sales trend data.'))
                  : CustomPaint(
                      painter: _BarLinePainter(data),
                      child: Padding(
                        padding: const EdgeInsets.only(top: 145),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: data
                              .map(
                                (d) => Text(
                                  d['label']?.toString() ?? '',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.secondaryText,
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BarLinePainter extends CustomPainter {
  _BarLinePainter(this.data);
  final List<Map<String, dynamic>> data;

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;
    final chartHeight = size.height - 28;
    final maxVal = data.fold<double>(
      1,
      (m, d) => math.max(m, ((d['sales'] as num?)?.toDouble() ?? 0)),
    );

    final gridPaint = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1;
    for (int i = 0; i <= 3; i++) {
      final y = chartHeight * (i / 3);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final slotWidth = size.width / data.length;
    final barWidth = math.min(22.0, slotWidth * 0.45);
    final barPaint = Paint()..color = AppColors.brandPrimary.withValues(alpha: 0.25);
    final linePaint = Paint()
      ..color = AppColors.brandSecondary
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
    final dotPaint = Paint()..color = AppColors.brandAccent;

    final path = Path();
    for (int i = 0; i < data.length; i++) {
      final val = (data[i]['sales'] as num?)?.toDouble() ?? 0;
      final ratio = (val / maxVal).clamp(0.0, 1.0);
      final xCenter = slotWidth * i + slotWidth / 2;
      final yTop = chartHeight - (ratio * (chartHeight - 10));

      final rect = RRect.fromRectAndCorners(
        Rect.fromLTWH(xCenter - barWidth / 2, yTop, barWidth, chartHeight - yTop),
        topLeft: const Radius.circular(6),
        topRight: const Radius.circular(6),
      );
      canvas.drawRRect(rect, barPaint);

      if (i == 0) {
        path.moveTo(xCenter, yTop);
      } else {
        path.lineTo(xCenter, yTop);
      }
    }
    canvas.drawPath(path, linePaint);

    for (int i = 0; i < data.length; i++) {
      final val = (data[i]['sales'] as num?)?.toDouble() ?? 0;
      final ratio = (val / maxVal).clamp(0.0, 1.0);
      final xCenter = slotWidth * i + slotWidth / 2;
      final yTop = chartHeight - (ratio * (chartHeight - 10));
      canvas.drawCircle(Offset(xCenter, yTop), 4, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _BarLinePainter oldDelegate) => oldDelegate.data != data;
}

class _PaymentDonutCard extends StatelessWidget {
  const _PaymentDonutCard({required this.data});
  final List<Map<String, dynamic>> data;

  @override
  Widget build(BuildContext context) {
    final total = data.fold<double>(
      0,
      (s, d) => s + ((d['amount'] as num?)?.toDouble() ?? 0),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Payment Modes',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
            ),
            const Text(
              'Collection share by tender',
              style: TextStyle(fontSize: 11, color: AppColors.secondaryText),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                SizedBox(
                  height: 120,
                  width: 120,
                  child: CustomPaint(
                    painter: _DonutPainter(data, total),
                    child: Center(
                      child: Text(
                        Formatters.currency(total),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: AppColors.brandSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    children: data.map((d) {
                      final color = Color((d['color'] as int?) ?? 0xFF3BA38B);
                      final amt = (d['amount'] as num?)?.toDouble() ?? 0;
                      final pct = total > 0 ? (amt / total * 100).round() : 0;
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Container(
                              height: 10,
                              width: 10,
                              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${d['mode']} ($pct%)',
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                              ),
                            ),
                            Text(
                              Formatters.currency(amt),
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter(this.data, this.total);
  final List<Map<String, dynamic>> data;
  final double total;

  @override
  void paint(Canvas canvas, Size size) {
    if (total <= 0) return;
    final rect = Rect.fromLTWH(8, 8, size.width - 16, size.height - 16);
    double startAngle = -math.pi / 2;

    for (final d in data) {
      final amt = (d['amount'] as num?)?.toDouble() ?? 0;
      final sweep = (amt / total) * 2 * math.pi;
      final paint = Paint()
        ..color = Color((d['color'] as int?) ?? 0xFF3BA38B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 16
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(rect, startAngle, sweep, false, paint);
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) => oldDelegate.data != data;
}
