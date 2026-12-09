import 'package:url_launcher/url_launcher.dart';

import '../domain/coordinate.dart';

typedef ExternalUriLauncher = Future<bool> Function(
  Uri uri, {
  LaunchMode mode,
});

/// Abstraction: launches external phone dialer and map directions without placing calls automatically.
abstract class ActionLauncher {
  const ActionLauncher();

  Future<bool> dialPhone(String phoneNumber);
  Future<bool> openDirections(Coordinate destination);
}

/// Polymorphism: url_launcher-backed ActionLauncher for tel: and Google Maps links.
class UrlActionLauncher extends ActionLauncher {
  const UrlActionLauncher({
    this._launch = _defaultLaunch,
  });

  final ExternalUriLauncher _launch;

  static Future<bool> _defaultLaunch(
    Uri uri, {
    LaunchMode mode = LaunchMode.platformDefault,
  }) {
    return launchUrl(uri, mode: mode);
  }

  static Uri? buildPhoneUri(String phoneNumber) {
    final String cleaned = phoneNumber.replaceAll(RegExp(r'[^0-9+*#]'), '');
    if (cleaned.isEmpty) {
      return null;
    }
    return Uri(scheme: 'tel', path: cleaned);
  }

  static Uri buildDirectionsUri(Coordinate destination) {
    return Uri.https('www.google.com', '/maps/dir/', <String, String>{
      'api': '1',
      'destination': '${destination.lat},${destination.lng}',
    });
  }

  @override
  Future<bool> dialPhone(String phoneNumber) async {
    final Uri? uri = buildPhoneUri(phoneNumber);
    if (uri == null) {
      return false;
    }
    return _tryLaunch(uri);
  }

  @override
  Future<bool> openDirections(Coordinate destination) {
    return _tryLaunch(buildDirectionsUri(destination));
  }

  Future<bool> _tryLaunch(Uri uri) async {
    try {
      return await _launch(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
