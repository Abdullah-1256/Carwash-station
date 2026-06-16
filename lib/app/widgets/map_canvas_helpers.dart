part of 'map_canvas.dart';

extension _MapCanvasHelpers on _MapCanvasState {
  List<Marker> _markers() {
    final List<Marker> markers = <Marker>[
      if (widget.currentPoint != null)
        _marker(
          point: widget.currentPoint!,
          icon: widget.currentMarkerIcon ?? Icons.my_location_rounded,
          color: widget.currentMarkerColor ?? AppColors.info,
          rotationDegrees: widget.currentMarkerRotation,
        ),
      if (_shouldShowSelectedPoint)
        _marker(
          point: widget.selectedPoint!,
          icon: Icons.location_pin,
          color: AppColors.primary,
          size: AppDimensions.icon40.sp,
        ),
      ...widget.stationPoints.map((latlong.LatLng point) {
        return _marker(
          point: point,
          icon: Icons.local_car_wash_rounded,
          color: AppColors.primary,
        );
      }),
      ...widget.extraMarkers,
    ];
    return markers;
  }

  bool get _shouldShowSelectedPoint {
    final latlong.LatLng? selectedPoint = widget.selectedPoint;
    if (selectedPoint == null) {
      return false;
    }
    final latlong.LatLng? currentPoint = widget.currentPoint;
    if (currentPoint == null) {
      return true;
    }
    return selectedPoint.latitude != currentPoint.latitude ||
        selectedPoint.longitude != currentPoint.longitude;
  }

  Marker _marker({
    required latlong.LatLng point,
    required IconData icon,
    required Color color,
    double? size,
    double? rotationDegrees,
  }) {
    return Marker(
      point: point,
      width: AppDimensions.spacing40.w,
      height: AppDimensions.spacing40.w,
      child: Transform.rotate(
        angle: ((rotationDegrees ?? 0) * 3.141592653589793) / 180,
        child: Icon(icon, color: color, size: size ?? AppDimensions.icon32.sp),
      ),
    );
  }

  void _fitCamera(List<latlong.LatLng> points) {
    if (points.length < 2) {
      if (points.isNotEmpty) {
        mapController.move(points.first, widget.initialZoom);
      }
      return;
    }
    mapController.fitCamera(
      CameraFit.coordinates(
        coordinates: points,
        padding: widget.cameraFitPadding,
        maxZoom: widget.cameraFitMaxZoom,
        minZoom: 3,
      ),
    );
  }
}
