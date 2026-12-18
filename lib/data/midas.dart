import 'models.dart';

/// MIDAS grades, from the published instrument.
///
/// The score is the sum of the five day counts. The bands are the published
/// ones: 0 to 5, 6 to 10, 11 to 20, and 21 and over. The app never decides what
/// a grade means for a person; it puts the number and the band on the report
/// and leaves the reading to the doctor.
enum MidasGrade { i, ii, iii, iv }

MidasGrade gradeForScore(int score) {
  if (score <= 5) return MidasGrade.i;
  if (score <= 10) return MidasGrade.ii;
  if (score <= 20) return MidasGrade.iii;
  return MidasGrade.iv;
}

String romanForGrade(MidasGrade g) => const ['I', 'II', 'III', 'IV'][g.index];

/// The newest entry, or null when nothing has been filled in yet.
MidasEntry? latestMidas(List<MidasEntry> entries) {
  if (entries.isEmpty) return null;
  final sorted = [...entries]..sort((a, b) => b.date.compareTo(a.date));
  return sorted.first;
}

/// Entries in the order a trend reads: oldest first.
List<MidasEntry> midasTrend(List<MidasEntry> entries) {
  final sorted = [...entries]..sort((a, b) => a.date.compareTo(b.date));
  return sorted;
}
