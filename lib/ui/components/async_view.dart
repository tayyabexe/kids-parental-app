import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kids_cartoon_hub/core/services/models/errors.dart';
import 'package:kids_cartoon_hub/ui/material.dart';

import 'state_views.dart';

/// Renders an [AsyncValue] with the themed loading and error states.
class AsyncView<T> extends StatelessWidget {
  const AsyncView({
    super.key,
    required this.value,
    required this.data,
    this.onRetry,
    this.loadingLabel = 'Loading',
    this.loadingBlocks = 4,
    this.loading,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final VoidCallback? onRetry;
  final String loadingLabel;
  final int loadingBlocks;
  final Widget? loading;

  @override
  Widget build(BuildContext context) {
    return value.when(
      skipLoadingOnReload: true,
      skipLoadingOnRefresh: true,
      data: data,
      loading: () =>
          loading ??
          HubLoadingState(label: loadingLabel, blocks: loadingBlocks),
      error: (e, _) => Center(
        child: HubErrorState(message: friendlyError(e), onRetry: onRetry),
      ),
    );
  }
}

/// Parent-friendly message for any error a service can throw.
String friendlyError(Object e) {
  if (e is ServiceException) return e.message;
  return 'Please try again in a moment.';
}
