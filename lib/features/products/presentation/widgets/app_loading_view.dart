import 'package:flutter/material.dart';

/// Generic loading indicator centered on the available area.
class AppLoadingView extends StatelessWidget {
  const AppLoadingView({super.key, this.message});

  final String? message;

  @override
  Widget build(final BuildContext context) {
    final children = <Widget>[
      const CircularProgressIndicator.adaptive(),
      if (message != null) ...[
        const SizedBox(height: 16),
        Text(message!, textAlign: TextAlign.center),
      ],
    ];
    return Center(
      child: Semantics(
        label: 'Loading',
        liveRegion: true,
        child: Column(mainAxisSize: MainAxisSize.min, children: children),
      ),
    );
  }
}
