// Ajan 5 — para gösterimi. İmzalar sabit (CONTRACTS §3.7).
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'theme.dart';
import 'tokens.dart';

const _thousand = 1000; // num-ok
const _units = [
  _thousand,
  _thousand * _thousand,
  _thousand * _thousand * _thousand,
];

/// Kısaltmalı para: "1,2 Mn ₺", "3,4 Mr ₺", "850 Bin ₺", "950 ₺".
/// 100'ün altındaki kısaltılmış değerler tek ondalıkla, üstü tam sayı yazılır
/// ("12,5 Mn ₺", "250 Mn ₺"). Yuvarlama bir üst birime taşarsa birim büyür
/// (999.960 → "1 Mn ₺", "1.000 Bin ₺" değil).
String formatMoney(BuildContext context, int amount) => [
  formatShortNumber(context, amount),
  AppLocalizations.of(context).coreCurrency,
].join(' ');

/// Kısaltmalı sayı ("1,2 Mn", "850 Bin", "950"); [abbreviateFrom] altı tam yazılır
/// (binlik ayraçla). Para ve hacim gösterimleri bunu paylaşır.
String formatShortNumber(
  BuildContext context,
  int amount, {
  int abbreviateFrom = _thousand,
}) {
  final l = AppLocalizations.of(context);
  final locale = Localizations.localeOf(context).toString();
  final suffixes = [
    l.coreMoneyThousand,
    l.coreMoneyMillion,
    l.coreMoneyBillion,
  ];
  final abs = amount.abs();

  var unit = -1;
  if (abs >= abbreviateFrom) {
    for (var i = _units.length - 1; i >= 0; i--) {
      if (abs >= _units[i]) {
        unit = i;
        break;
      }
    }
  }
  String number;
  while (true) {
    final value = unit < 0 ? abs.toDouble() : abs / _units[unit];
    final pattern = unit >= 0 && value < 100 ? '#,##0.#' : '#,##0';
    final rounded = NumberFormat(pattern, locale);
    number = rounded.format(value);
    // Yuvarlama 1000'e taştıysa bir üst birime geç.
    final back = rounded.parse(number).toDouble();
    if (unit >= 0 && back >= _thousand && unit < _units.length - 1) {
      unit++;
      continue;
    }
    break;
  }
  final sign = amount < 0 ? '-' : '';
  return ['$sign$number', if (unit >= 0) suffixes[unit]].join(' ');
}

/// Kısaltmalı hacim: "4.200 m³", "18 Bin m³" (10 binden itibaren kısaltılır).
String formatVolumeShort(BuildContext context, double m3) =>
    AppLocalizations.of(context).coreVolumeM3(
      formatShortNumber(
        context,
        m3.ceil(),
        abbreviateFrom: _thousand * _volumeAbbrevThousands,
      ),
    );

const _volumeAbbrevThousands = 10; // num-ok

/// Para metni. Tutar değişince eski değerden yenisine rakam sayarak geçer
/// (örtük animasyon); artış sırasında kısa süre yeşil yanar, [countDownColor]
/// verilirse düşüşte (satın alma) o renge döner. İlk çizimde sayma yok.
class MoneyText extends ImplicitlyAnimatedWidget {
  const MoneyText(
    this.amount, {
    super.key,
    this.size,
    this.color,
    this.countUpColor = AppColors.profit,
    this.countDownColor,
    super.duration = AppDurations.moneyCountUp,
    super.curve = Curves.easeOutCubic,
  });

  final int amount;
  final double? size;
  final Color? color;

  /// Para girerken (sayaç artarken) kullanılan renk. null ise renk değişmez.
  final Color? countUpColor;

  /// Para çıkarken (sayaç azalırken) kullanılan renk. null (varsayılan) ise renk
  /// değişmez; kasa göstergeleri [AppColors.loss] verir (eksiltmede düşen teklif
  /// kırmızı yanmasın diye varsayılan kapalı).
  final Color? countDownColor;

  @override
  AnimatedWidgetBaseState<MoneyText> createState() => _MoneyTextState();
}

class _MoneyTextState extends AnimatedWidgetBaseState<MoneyText> {
  Tween<double>? _amount;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _amount = visitor(
      _amount,
      widget.amount.toDouble(),
      (dynamic v) => Tween<double>(begin: v as double),
    ) as Tween<double>?;
  }

  @override
  Widget build(BuildContext context) {
    final tween = _amount!;
    final shown = tween.evaluate(animation).round();
    final animating = controller.isAnimating;
    final end = tween.end ?? 0;
    final begin = tween.begin ?? 0;
    final style = DefaultTextStyle.of(context).style;
    final base = widget.color ?? style.color ?? AppColors.text;
    final color = !animating || end == begin
        ? base
        : end > begin
        ? (widget.countUpColor ?? base)
        : (widget.countDownColor ?? base);
    return Text(
      formatMoney(context, shown),
      maxLines: 1,
      softWrap: false,
      style: displayStyle(
        widget.size ?? style.fontSize ?? AppSizes.bodyText,
        color: color,
      ),
    );
  }
}
