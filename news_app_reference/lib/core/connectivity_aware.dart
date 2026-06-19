import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

mixin ConnectivityAware<T> on BlocBase<T> {
  final Connectivity _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  bool _isOnline = true;

  bool get isOnline => _isOnline;

  void watchConnectivity() {
    _subscription?.cancel();
    _subscription = _connectivity.onConnectivityChanged.listen((results) {
      final online = !results.contains(ConnectivityResult.none);
      if (online != _isOnline) {
        _isOnline = online;
        onConnectivityChanged(online);
      }
    });
    _connectivity.checkConnectivity().then((results) {
      final online = !results.contains(ConnectivityResult.none);
      if (online != _isOnline) {
        _isOnline = online;
        onConnectivityChanged(online);
      }
    });
  }

  void stopWatchingConnectivity() {
    _subscription?.cancel();
    _subscription = null;
  }

  @protected
  void onConnectivityChanged(bool isOnline);

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}