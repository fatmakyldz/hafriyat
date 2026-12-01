// Ajan 5 — Merkez gelir–gider grafiği (Bölüm 16.1). Ayna çubuklar: gelir sıfır çizgisinin
// üstünde (yeşil), gider altında (kırmızı); günlük net sarı çizgi ve saydam alan.
// Eksen etiketleri az: üstte en yüksek gelir, altta en yüksek gider, altta ilk gün ve "Bugün".
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/core.dart';
import '../../l10n/app_localizations.dart';
import '../kit/kit.dart';

class IncomeExpenseChart extends StatelessWidget {
  const IncomeExpenseChart({super.key, required this.series});

  /// Eskiden yeniye günlük kayıtlar (dashboard_stats.chartSeries).
  final List<DayRecord> series;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final maxIncome = series.fold<int>(0, (m, d) => math.max(m, d.income));
    final maxExpense = series.fold<int>(0, (m, d) => math.max(m, d.expenses));
    final axis = bodyStyle(AppSizes.dashChartAxisText, color: AppColors.steel);
    final first = series.isEmpty ? 0 : series.first.day;
    return Semantics(
      label: [
        l.uiChartIncome,
        formatMoney(context, series.fold(0, (s, d) => s + d.income)),
        l.uiChartExpenses,
        formatMoney(context, series.fold(0, (s, d) => s + d.expenses)),
      ].join(' '),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: IncomeExpensePainter(
                      income: [for (final d in series) d.income],
                      expenses: [for (final d in series) d.expenses],
                    ),
                  ),
                ),
                if (maxIncome > 0)
                  PositionedDirectional(
                    top: 0,
                    start: 0,
                    child: Text(formatMoney(context, maxIncome), style: axis),
                  ),
                if (maxExpense > 0)
                  PositionedDirectional(
                    bottom: 0,
                    start: 0,
                    child: Text(formatMoney(context, -maxExpense), style: axis),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.cardBorderSelected),
          Row(
            children: [
              Text(l.uiChartDay(first + 1), style: axis),
              const Spacer(),
              Text(l.uiChartToday, style: axis),
            ],
          ),
        ],
      ),
    );
  }
}

/// Saf çizim; testlerde ve altın görüntüde doğrudan kullanılabilir.
class IncomeExpensePainter extends CustomPainter {
  IncomeExpensePainter({required this.income, required this.expenses})
    : assert(income.length == expenses.length);

  final List<int> income;
  final List<int> expenses;

  @override
  void paint(Canvas canvas, Size size) {
    final n = income.length;
    if (n == 0 || size.isEmpty) return;
    final top = income.fold<int>(0, math.max).toDouble();
    final bottom = expenses.fold<int>(0, math.max).toDouble();
    final span = top + bottom;
    if (span <= 0) return;

    // Sıfır çizgisi: gelir ve gider en yükseklerinin oranında; uçlarda pay bırak.
    final headroom = size.height * AppSizes.dashChartMinHeadroom;
    final usable = size.height - headroom * 2;
    final zeroY = headroom + usable * (top / span);
    final scale = usable / span;
    final slot = size.width / n;
    final bar = slot * AppSizes.dashChartBarFill;

    final grid = Paint()
      ..color = AppColors.chartGrid
      ..strokeWidth = AppSizes.dashChartZeroLine;
    canvas.drawLine(Offset(0, headroom), Offset(size.width, headroom), grid);
    canvas.drawLine(
      Offset(0, size.height - headroom),
      Offset(size.width, size.height - headroom),
      grid,
    );

    final inc = Paint()..color = AppColors.profit;
    final exp = Paint()..color = AppColors.loss;
    final radius = Radius.circular(
      bar / 2 < AppSizes.cardBorderSelected
          ? bar / 2
          : AppSizes.cardBorderSelected,
    );
    for (var i = 0; i < n; i++) {
      final x = slot * i + (slot - bar) / 2;
      if (income[i] > 0) {
        canvas.drawRRect(
          RRect.fromRectAndCorners(
            Rect.fromLTRB(x, zeroY - income[i] * scale, x + bar, zeroY),
            topLeft: radius,
            topRight: radius,
          ),
          inc,
        );
      }
      if (expenses[i] > 0) {
        canvas.drawRRect(
          RRect.fromRectAndCorners(
            Rect.fromLTRB(x, zeroY, x + bar, zeroY + expenses[i] * scale),
            bottomLeft: radius,
            bottomRight: radius,
          ),
          exp,
        );
      }
    }

    // Net: çizgi + sıfıra kadar saydam alan.
    final points = [
      for (var i = 0; i < n; i++)
        Offset(slot * (i + 0.5), zeroY - (income[i] - expenses[i]) * scale),
    ];
    final area = Path()..moveTo(points.first.dx, zeroY);
    for (final p in points) {
      area.lineTo(p.dx, p.dy);
    }
    area
      ..lineTo(points.last.dx, zeroY)
      ..close();
    canvas.drawPath(area, Paint()..color = AppColors.chartNetFill);

    canvas.drawLine(
      Offset(0, zeroY),
      Offset(size.width, zeroY),
      Paint()
        ..color = AppColors.steel
        ..strokeWidth = AppSizes.dashChartZeroLine,
    );

    final line = Paint()
      ..color = AppColors.yellow
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppSizes.dashChartNetLine
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    if (points.length > 1) {
      canvas.drawPath(Path()..addPolygon(points, false), line);
    }
    final dot = Paint()..color = AppColors.yellow;
    canvas.drawCircle(points.last, AppSizes.dashChartNetDot, dot);
  }

  @override
  bool shouldRepaint(IncomeExpensePainter oldDelegate) =>
      !_same(oldDelegate.income, income) ||
      !_same(oldDelegate.expenses, expenses);

  static bool _same(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
