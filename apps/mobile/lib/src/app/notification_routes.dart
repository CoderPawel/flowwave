import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'routes.dart';

/// Routes a notification, or Health Connect's rationale link, may open. A
/// payload is a route name only; anything else is ignored.
const Set<String> notificationRoutes = {
  Routes.newCheckIn,
  Routes.healthConnectRationale,
};

/// The route of a tapped notification or Health Connect link, until the app
/// opens it.
class PendingNotificationRoute extends Notifier<String?> {
  @override
  String? build() => null;

  void open(String? payload) {
    if (payload != null && notificationRoutes.contains(payload)) {
      state = payload;
    }
  }

  String? take() {
    final route = state;
    state = null;
    return route;
  }
}

final pendingNotificationRouteProvider =
    NotifierProvider<PendingNotificationRoute, String?>(
      PendingNotificationRoute.new,
    );
