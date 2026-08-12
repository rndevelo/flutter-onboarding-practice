import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/connectivity/connectivity_notifier.dart';
import 'package:flutter_template/core/l10n/l10n.dart';

class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({required this.child, super.key});

  final Widget child;

  @override
  Widget build(final BuildContext context, final WidgetRef ref) {
    final connected = ref.watch(isConnectedProvider).value ?? true;
    return Column(
      children: [
        if (!connected)
          Material(
            color: Theme.of(context).colorScheme.errorContainer,
            child: SizedBox(
              width: double.infinity,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 6,
                  horizontal: 16,
                ),
                child: Text(
                  context.l10n.offlineBanner,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onErrorContainer,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        Expanded(child: child),
      ],
    );
  }
}
