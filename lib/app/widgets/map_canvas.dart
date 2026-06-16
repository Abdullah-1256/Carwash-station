import 'package:flutter/foundation.dart';
import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:latlong2/latlong.dart' as latlong;

part 'map_canvas_helpers.dart';

class MapCanvas extends StatefulWidget {
  const MapCanvas({
    super.key,
    this.showRoute = false,
    this.height = 240,
    this.initialZoom = 12,
    this.controller,
    this.initialCenter,
    this.currentPoint,
    this.currentMarkerIcon,
    this.currentMarkerColor,
    this.selectedPoint,
    this.radiusCenter,
    this.radiusMeters = 1000,
    this.stationPoints = const <latlong.LatLng>[],
    this.routePoints = const <latlong.LatLng>[],
    this.extraMarkers = const <Marker>[],
    this.cameraFitPoints = const <latlong.LatLng>[],
    this.cameraFitPadding = EdgeInsets.zero,
    this.cameraFitMaxZoom,
    this.currentMarkerRotation,
    this.onLocationChanged,
    this.onMapInteraction,
    this.onMapTap,
  });

  final bool showRoute;
  final double height;
  final double initialZoom;
  final MapController? controller;
  final latlong.LatLng? initialCenter;
  final latlong.LatLng? currentPoint;
  final IconData? currentMarkerIcon;
  final Color? currentMarkerColor;
  final latlong.LatLng? selectedPoint;
  final latlong.LatLng? radiusCenter;
  final double radiusMeters;
  final List<latlong.LatLng> stationPoints;
  final List<latlong.LatLng> routePoints;
  final List<Marker> extraMarkers;
  final List<latlong.LatLng> cameraFitPoints;
  final EdgeInsets cameraFitPadding;
  final double? cameraFitMaxZoom;
  final double? currentMarkerRotation;
  final void Function(latlong.LatLng)? onLocationChanged;
  final VoidCallback? onMapInteraction;
  final void Function(latlong.LatLng)? onMapTap;

  @override
  State<MapCanvas> createState() => _MapCanvasState();
}

class _MapCanvasState extends State<MapCanvas> {
  static const latlong.LatLng _neutralCenter = latlong.LatLng(20, 0);
  late MapController mapController;

  @override
  void initState() {
    super.initState();
    mapController = widget.controller ?? MapController();
    if (widget.cameraFitPoints.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _fitCamera(widget.cameraFitPoints);
      });
    }
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      mapController.dispose();
    }
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant MapCanvas oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!listEquals(widget.cameraFitPoints, oldWidget.cameraFitPoints) &&
        widget.cameraFitPoints.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _fitCamera(widget.cameraFitPoints);
      });
      return;
    }
    final latlong.LatLng? nextCenter = widget.initialCenter;
    if (nextCenter == null || nextCenter == oldWidget.initialCenter) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      mapController.move(nextCenter, widget.initialZoom);
    });
  }

  /// Builds a stylized map surface used across booking and profile flows.
  @override
  Widget build(BuildContext context) {
    final latlong.LatLng center =
        widget.initialCenter ??
        widget.selectedPoint ??
        widget.currentPoint ??
        _neutralCenter;
    final double canvasHeight = widget.height.isFinite
        ? widget.height.h
        : double.infinity;
    return Container(
      height: canvasHeight,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radius24.r),
        border: Border.all(color: AppColors.divider),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppDimensions.radius24.r),
        child: FlutterMap(
          mapController: mapController,
          options: MapOptions(
            initialCenter: center,
            initialZoom: widget.initialZoom,
            minZoom: 3,
            maxZoom: 19,
            onTap: (TapPosition _, latlong.LatLng point) {
              widget.onMapTap?.call(point);
            },
            onPositionChanged: (MapPosition position, bool hasGesture) {
              final latlong.LatLng? nextCenter = position.center;
              if (hasGesture && nextCenter != null) {
                widget.onMapInteraction?.call();
                widget.onLocationChanged?.call(nextCenter);
              }
            },
          ),
          children: <Widget>[
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.carwash',
            ),
            if (widget.radiusCenter != null)
              CircleLayer(
                circles: <CircleMarker>[
                  CircleMarker(
                    point: widget.radiusCenter!,
                    radius: widget.radiusMeters,
                    useRadiusInMeter: true,
                    color: AppColors.primary.withValues(alpha: 0.08),
                    borderColor: AppColors.primary.withValues(alpha: 0.32),
                    borderStrokeWidth: 2,
                  ),
                ],
              ),
            if (widget.routePoints.length > 1)
              PolylineLayer(
                polylines: <Polyline>[
                  Polyline(
                    points: widget.routePoints,
                    strokeWidth: 4,
                    color: AppColors.primary,
                  ),
                ],
              ),
            MarkerLayer(markers: _markers()),
          ],
        ),
      ),
    );
  }
}
