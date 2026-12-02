import 'package:intl/intl.dart';

final NumberFormat _currency = NumberFormat.currency(
  locale: 'en_CA',
  symbol: '\$',
);
final DateFormat _displayDate = DateFormat('EEE, MMM d, yyyy');
final DateFormat _storageDate = DateFormat('yyyy-MM-dd');

String formatMoney(double amount) => _currency.format(amount);

String formatDisplayDate(DateTime date) => _displayDate.format(date);

String toStorageDate(DateTime date) => _storageDate.format(date);

DateTime fromStorageDate(String value) => _storageDate.parse(value);
