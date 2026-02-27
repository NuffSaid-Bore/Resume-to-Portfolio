import 'package:flutter/material.dart';

class MenuAppController extends ChangeNotifier {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _isDrawerOpen = false;

  GlobalKey<ScaffoldState> get scaffoldKey => _scaffoldKey;
  bool get isDrawerOpen => _isDrawerOpen;

  void controlMenu() {
    if (!_scaffoldKey.currentState!.isDrawerOpen) {
      _scaffoldKey.currentState!.openDrawer();
      _isDrawerOpen = true;
    } else {
      _scaffoldKey.currentState!.closeDrawer();
      _isDrawerOpen = false;
    }
    notifyListeners();
  }

  void setDrawerState(bool isOpen) {
    _isDrawerOpen = isOpen;
    notifyListeners();
  }
}
