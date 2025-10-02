import 'package:intl/intl.dart';

class Fromator {
  static final _date = DateFormat('yyyy-MM-dd');
  static String date(DateTime? d) => d == null ? '' : _date.format(d);
  static String money(num? v) => v == null ? '₹0' : '₹${v.toStringAsFixed(0)}';
}
