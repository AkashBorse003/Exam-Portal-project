/// Time allowed per question. The Angular timer used `questions.length * 0.5 * 60`
/// seconds (= 30 s per question) while the instructions page said "2 minutes per
/// question". Both screens now read this single constant so they always agree.
const int kSecondsPerQuestion = 30;

/// 50 -> "50", 2.5 -> "2.5", 3.3333333 -> "3.33"
String fmtNum(num n) {
  if (n == n.roundToDouble()) return n.toInt().toString();
  return n.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
}
