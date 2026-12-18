/// The submit confirmation both attempt screens show.
///
/// NEET and the JEE CBT differ in layout and marking copy, but the flow is
/// the same: count what is answered, warn that blanks score 0, and only end
/// the attempt on an explicit Submit. One implementation keeps the two
/// screens from drifting (the panel found already-diverged copies).
library;

import 'package:material_ui/material_ui.dart';

/// Shows the submit dialog; true only when the student confirms.
Future<bool> confirmAttemptSubmit(
  BuildContext context, {
  required String title,
  required String message,
  required Key confirmKey,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Keep working'),
        ),
        FilledButton(
          key: confirmKey,
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Submit'),
        ),
      ],
    ),
  );
  return confirmed == true;
}
