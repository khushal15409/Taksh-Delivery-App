/// The working day every listing, count and summary in the app covers.
///
/// The backend shows one day only (standard: the day the shipment was put on
/// the rider's dispatch sheet; quick: the day the order was placed), so
/// yesterday's orders are gone the next morning. The app sends today's date
/// explicitly and reloads its screens when the day changes.
class WorkDay {
  WorkDay._();

  /// Today as yyyy-MM-dd (the `date` query parameter).
  static String today() {
    final now = DateTime.now();
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return '${now.year}-$m-$d';
  }

  /// "Today, 06 Dec 2026" - shown on the summary screens.
  static String label() {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final now = DateTime.now();
    final d = now.day.toString().padLeft(2, '0');
    return 'Today, $d ${months[now.month - 1]} ${now.year}';
  }
}
