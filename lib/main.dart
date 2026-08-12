import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_template/core/app/app.dart';

Future<void> main() async =>
    ({
      final List<Override> overrides = const [],
    }) async {
      WidgetsFlutterBinding.ensureInitialized();

      FlutterError.onError = FlutterError.presentError;

      runApp(ProviderScope(overrides: overrides, child: const App()));
    }();
