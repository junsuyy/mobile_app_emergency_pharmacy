import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_colors.dart';
import '../../domain/coordinate.dart';
import '../../services/route_provider.dart';
import 'info_banner.dart';
import 'pharmacy_row.dart';

/// Inheritance: stateful map preview showing user position, pharmacy pin, dashed route, and offline fallback.
class PharmacyMap extends StatefulWidget {
  const PharmacyMap({
    super.key,
    required this.origin,
    required this.destination,
    required this.pharmacyName,
    required this.userLabel,
    required this.distanceKm,
    required this.routeProvider,
    this.tileProvider,
  });

  final Coordinate origin;
  final Coordinate destination;
  final String pharmacyName;
  final String userLabel;
  final double distanceKm;
  final RouteProvider routeProvider;
  final TileProvider? tileProvider;

  @override
  State<PharmacyMap> createState() => _PharmacyMapState();
}

class _PharmacyMapState extends State<PharmacyMap> {
  late RoutePath _routePath;
  bool _tilesUnavailable = false;

  @override
  void initState() {
    super.initState();
    _routePath = RoutePath(
      points: <Coordinate>[widget.origin, widget.destination],
      distanceKm: widget.distanceKm,
      isStraightLine: true,
    );
    _loadRoute();
  }

  Future<void> _loadRoute() async {
    try {
      final RoutePath resolved = await widget.routeProvider.route(
        origin: widget.origin,
        destination: widget.destination,
      );
      if (mounted) {
        setState(() {
          _routePath = resolved;
        });
      }
    } catch (_) {
      // Keep direct straight-line fallback when route resolution fails.
    }
  }

  void _handleTileError(TileImage tile, Object error, StackTrace? stackTrace) {
    if (_tilesUnavailable || !mounted) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_tilesUnavailable) {
        setState(() {
          _tilesUnavailable = true;
        });
      }
    });
  }

  String _routeCaption(String straightText) {
    if (!_routePath.isStraightLine) {
      final String roadText = formatDistanceKm(_routePath.distanceKm);
      return '$straightText garis lurus, rute $roadText';
    }
    if (_routePath.roadRouteUnavailable) {
      return 'Rute jalan tidak tersedia · garis lurus $straightText';
    }
    return 'Garis lurus, $straightText. Rute jalan: ketuk Navigasi.';
  }

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String distanceText = formatDistanceKm(widget.distanceKm);
    final String captionText = _routeCaption(distanceText);
    final String semanticLabel = _routePath.isStraightLine
        ? 'Peta lokasi ${widget.pharmacyName}, garis lurus $distanceText dari ${widget.userLabel}.'
        : 'Peta lokasi ${widget.pharmacyName}, rute ${formatDistanceKm(_routePath.distanceKm)} dari ${widget.userLabel}.';
    final double mapHeight = (MediaQuery.sizeOf(context).height * 0.33).clamp(
      200.0,
      280.0,
    );

    if (_tilesUnavailable) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const InfoBanner(
            message: 'Peta butuh internet. Alamat ada di atas.',
          ),
          const SizedBox(height: 8),
          Text(
            captionText,
            style: textTheme.bodyMedium?.copyWith(color: colors.teks2),
          ),
        ],
      );
    }

    final LatLng userPoint = LatLng(widget.origin.lat, widget.origin.lng);
    final LatLng pharmacyPoint = LatLng(
      widget.destination.lat,
      widget.destination.lng,
    );
    final List<LatLng> polylinePoints = _routePath.points
        .map((Coordinate point) => LatLng(point.lat, point.lng))
        .toList(growable: false);
    final bool sameSpot = widget.origin.distanceKmTo(widget.destination) < 0.05;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Semantics(
          container: true,
          excludeSemantics: true,
          label: semanticLabel,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Container(
              height: mapHeight,
              decoration: BoxDecoration(
                color: colors.permukaan2,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: colors.garis),
              ),
              child: Stack(
                children: <Widget>[
                  FlutterMap(
                    options: MapOptions(
                      initialCenter: pharmacyPoint,
                      initialZoom: 15.5,
                      initialCameraFit: sameSpot
                          ? null
                          : CameraFit.bounds(
                              bounds: LatLngBounds.fromPoints(<LatLng>[
                                userPoint,
                                pharmacyPoint,
                              ]),
                              padding: const EdgeInsets.fromLTRB(64, 92, 64, 72),
                              maxZoom: 17,
                            ),
                      interactionOptions: const InteractionOptions(
                        flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                      ),
                    ),
                    children: <Widget>[
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.example.apotek_darurat',
                        tileProvider: widget.tileProvider,
                        errorTileCallback: _handleTileError,
                      ),
                      PolylineLayer(
                        polylines: <Polyline>[
                          Polyline(
                            points: polylinePoints,
                            color: colors.rute,
                            strokeWidth: 4,
                            pattern: _routePath.isStraightLine
                                ? StrokePattern.dashed(
                                    segments: const <double>[10, 8],
                                  )
                                : const StrokePattern.solid(),
                          ),
                        ],
                      ),
                      MarkerLayer(
                        markers: <Marker>[
                          Marker(
                            point: userPoint,
                            width: 220,
                            height: 110,
                            alignment: Alignment.center,
                            child: _UserPositionMarker(label: widget.userLabel),
                          ),
                          Marker(
                            point: pharmacyPoint,
                            width: 220,
                            height: 100,
                            alignment: Alignment.topCenter,
                            child: _PharmacyPinMarker(name: widget.pharmacyName),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Positioned(
                    right: 8,
                    bottom: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colors.permukaan,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: colors.garis),
                      ),
                      child: Text(
                        '© OpenStreetMap contributors',
                        style: textTheme.bodyMedium?.copyWith(color: colors.teks),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          captionText,
          style: textTheme.bodyMedium?.copyWith(color: colors.teks2),
        ),
      ],
    );
  }
}

/// Inheritance: renders white-bordered user dot centered on coordinate with label below.
class _UserPositionMarker extends StatelessWidget {
  const _UserPositionMarker({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: <Widget>[
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: colors.hijau,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.light.permukaan, width: 3),
          ),
        ),
        Transform.translate(
          offset: const Offset(0, 26),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: colors.permukaan,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: colors.garis),
            ),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.labelMedium?.copyWith(color: colors.teks),
            ),
          ),
        ),
      ],
    );
  }
}

/// Inheritance: renders vector pharmacy pin and name label without emoji.
class _PharmacyPinMarker extends StatelessWidget {
  const _PharmacyPinMarker({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Column(
      mainAxisSize: MainAxisSize.max,
      mainAxisAlignment: MainAxisAlignment.end,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: colors.permukaan,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: colors.garis),
          ),
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.labelMedium?.copyWith(color: colors.teks),
          ),
        ),
        const SizedBox(height: 2),
        Icon(Icons.location_on, color: colors.rute, size: 30),
      ],
    );
  }
}
