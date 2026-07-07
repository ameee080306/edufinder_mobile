import 'dart:async';
import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';

class ConnectivityProvider extends ChangeNotifier {
  bool _isConnected = true;
  bool _isChecking = true;
  
  bool get isConnected => _isConnected;
  bool get isChecking => _isChecking;

  late StreamSubscription<List<ConnectivityResult>> _connectivitySubscription;

  ConnectivityProvider() {
    _initConnectivity();
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen(_updateConnectionStatus);
  }

  Future<void> _initConnectivity() async {
    _isChecking = true;
    notifyListeners();
    
    final results = await Connectivity().checkConnectivity();
    await _updateConnectionStatus(results);
  }

  Future<void> _updateConnectionStatus(List<ConnectivityResult> results) async {
    bool hasConnection = false;
    
    // ConnectivityResult.none means no connection type (wifi, mobile, etc) is active
    if (!results.contains(ConnectivityResult.none)) {
      // Check if actually has internet access
      hasConnection = await InternetConnectionChecker.instance.hasConnection;
    }
    
    _isConnected = hasConnection;
    _isChecking = false;
    notifyListeners();
  }
  
  Future<bool> checkConnectionNow() async {
    _isChecking = true;
    notifyListeners();
    
    _isConnected = await InternetConnectionChecker.instance.hasConnection;
    _isChecking = false;
    notifyListeners();
    
    return _isConnected;
  }

  @override
  void dispose() {
    _connectivitySubscription.cancel();
    super.dispose();
  }
}
