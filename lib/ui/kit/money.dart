// Ajan 5 — para gösterimi. Ajan 0 tohumu; imzalar sabit.
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'theme.dart';
import 'tokens.dart';

/// Kısaltmalı para: "1,2 Mn ₺", "3,4 Mr ₺", "850 Bin ₺".
String formatMoney(BuildContext context, int amount) {
  final l = AppLocalizations.of(context);
  final locale = Localizations.localeOf(context).toString();
  final abs = amount.abs();
  const billion = 1e9, million = 1e6, thousand = 1e3; // num-ok
  final (double value, String suffix) = abs >= billion
      ? (abs / billion, l.coreMoneyBillion)
      : abs >= million
      ? (abs / million, l.coreMoneyMillion)
      : abs >= thousand
      ? (abs / thousand, l.coreMoneyThousand)
      : (abs.toDouble(), '');
  final number = NumberFormat('#,##0.#', locale).format(value);
  final sign = amount < 0 ? '-' : '';
  return [
    '$sign$number',
    if (suffix.isNotEmpty) suffix,
    l.coreCurrency,
  ].join(' ');
}

/// Kasaya para girerken rakam sayarak artar.
class MoneyText extends StatelessWidget {
  const MoneyText(this.amount, {super.key, this.size, this.color});

  final int amount;
  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final style = DefaultTextStyle.of(context).style;
    return Text(
      formatMoney(context, amount),
      style: displayStyle(
        size ?? style.fontSize ?? AppSizes.bodyText,
        color: color ?? style.color ?? Colors.white,
      ),
    );
  }
}
