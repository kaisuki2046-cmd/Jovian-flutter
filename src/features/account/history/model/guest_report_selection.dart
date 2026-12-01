import 'report_history.dart';

typedef GuestReportReference = ({ReportKind kind, String id});

class GuestReportSelection {
  GuestReportSelection(this.guestId, Iterable<GuestReportReference> reports)
    : reports = List.unmodifiable(reports);

  static const maximum = 100;
  final String guestId;
  final List<GuestReportReference> reports;

  // Send references instead of re-submitting report content during sign-in.
  Map<String, Object?> toJson() => {
    'guestId': guestId,
    'reports': [
      for (final report in reports) {'kind': report.kind.name, 'id': report.id},
    ],
  };
}
