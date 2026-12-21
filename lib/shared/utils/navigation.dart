import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Pops the current route, or goes to [fallback] when there is nothing to pop
/// (deep link, page refresh on web...).
void closeOrGo(BuildContext context, String fallback) =>
    context.canPop() ? context.pop() : context.go(fallback);
