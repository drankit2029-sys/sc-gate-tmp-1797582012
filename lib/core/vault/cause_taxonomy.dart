/// The one A/R/W/S/T cause taxonomy for wrong answers (FEATURE_SET §3-A1).
///
/// Allen's A/R/W/S/T merged with Aakash's list: Application, Recall,
/// Wording/misread, Silly mistake, Time pressure. Every surface (Vault,
/// quick log, attempt history) reads these definitions instead of keeping
/// its own label map - the Vault used to call R "Retention" and W
/// "Wrong-concept" while quick-log called the same codes "Recall" and
/// "Wording" (round 37 panel).
library;

abstract final class CauseCodes {
  static const String application = 'A';
  static const String recall = 'R';
  static const String wording = 'W';
  static const String silly = 'S';
  static const String time = 'T';

  static const Set<String> known = <String>{
    application,
    recall,
    wording,
    silly,
    time,
  };

  /// Display order for filter rows, editors and pickers.
  static const List<String> displayOrder = <String>[
    application,
    recall,
    wording,
    silly,
    time,
  ];

  /// Human labels, one per code.
  static const Map<String, String> labels = <String, String>{
    application: 'Application',
    recall: 'Recall',
    wording: 'Wording / misread',
    silly: 'Silly mistake',
    time: 'Time pressure',
  };
}
