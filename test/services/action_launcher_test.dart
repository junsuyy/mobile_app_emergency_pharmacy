import 'package:apotek_darurat/domain/coordinate.dart';
import 'package:apotek_darurat/services/action_launcher.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  test('UrlActionLauncher builds tel: and Google Maps URIs accurately', () {
    expect(
      UrlActionLauncher.buildPhoneUri('0361-111111').toString(),
      'tel:0361111111',
    );
    expect(
      UrlActionLauncher.buildPhoneUri('112').toString(),
      'tel:112',
    );
    expect(UrlActionLauncher.buildPhoneUri('   '), isNull);

    final Uri mapsUri = UrlActionLauncher.buildDirectionsUri(
      Coordinate(lat: -8.675, lng: 115.2611),
    );
    expect(
      mapsUri.toString(),
      'https://www.google.com/maps/dir/?api=1&destination=-8.675%2C115.2611',
    );
  });

  test('UrlActionLauncher launches externally and handles failures safely', () async {
    final List<(Uri, LaunchMode)> launched = <(Uri, LaunchMode)>[];
    final UrlActionLauncher okLauncher = UrlActionLauncher(
      launch: (Uri uri, {LaunchMode mode = LaunchMode.platformDefault}) async {
        launched.add((uri, mode));
        return true;
      },
    );

    expect(await okLauncher.dialPhone('112'), isTrue);
    expect(
      await okLauncher.openDirections(Coordinate(lat: -8.675, lng: 115.2611)),
      isTrue,
    );
    expect(launched, hasLength(2));
    expect(launched[0].$1.toString(), 'tel:112');
    expect(launched[0].$2, LaunchMode.externalApplication);
    expect(launched[1].$2, LaunchMode.externalApplication);

    final UrlActionLauncher failingLauncher = UrlActionLauncher(
      launch: (Uri uri, {LaunchMode mode = LaunchMode.platformDefault}) async {
        throw Exception('No handler');
      },
    );
    expect(await failingLauncher.dialPhone('112'), isFalse);
    expect(await failingLauncher.dialPhone(''), isFalse);
    expect(
      await failingLauncher.openDirections(Coordinate(lat: -8.675, lng: 115.2611)),
      isFalse,
    );
  });
}
