import 'package:SeeView/controller/menu_app_controller.dart';
import 'package:flutter_riverpod/legacy.dart';

final menuAppControllerProvider = ChangeNotifierProvider((ref) {
  return MenuAppController();
});
