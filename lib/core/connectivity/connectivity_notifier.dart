import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final isConnectedProvider = StreamProvider<bool>((ref) {
  return Connectivity().onConnectivityChanged.map(
    (final results) => !results.contains(ConnectivityResult.none),
  );
});
