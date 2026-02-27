import 'package:SeeView/utils/router_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final routerNotifierProvider = Provider((ref) => RouterNotifier(ref));
