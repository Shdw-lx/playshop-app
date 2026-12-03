import 'package:flutter/widgets.dart';

/// Signale la hauteur de son enfant dès qu'elle change.
class SizeReporter extends StatefulWidget {
  const SizeReporter({super.key, required this.onHeight, required this.child});

  final ValueChanged<double> onHeight;
  final Widget child;

  @override
  State<SizeReporter> createState() => _SizeReporterState();
}

class _SizeReporterState extends State<SizeReporter> {
  double? _last;

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final h = context.size?.height;
      if (h != null && h != _last) {
        _last = h;
        widget.onHeight(h);
      }
    });
    return widget.child;
  }
}
