import 'package:intl/intl.dart';

import '../models/app_models.dart';

String formatCurrency(num value, {String currency = 'TND'}) {
  final formatter = NumberFormat.currency(
    symbol: '$currency ',
    decimalDigits: 0,
  );
  return formatter.format(value);
}

String formatShortDate(DateTime date) => DateFormat('MMM d').format(date);

String formatLongDate(DateTime date) => DateFormat('MMMM d, y').format(date);

String formatThemeList(List<TravelTheme> themes) {
  if (themes.isEmpty) {
    return 'Open to discovery';
  }
  return themes.map((item) => item.label).join(', ');
}

String formatGovernorateNames(
  List<String> governorateIds,
  Map<String, String> lookup,
) {
  if (governorateIds.isEmpty) {
    return 'Across Tunisia';
  }
  return governorateIds.map((id) => lookup[id] ?? id).join(', ');
}

String formatTravelStyle(TravelStyle? style) {
  return style?.label ?? 'Flexible';
}
