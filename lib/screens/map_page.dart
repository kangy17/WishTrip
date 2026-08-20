import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';

class MapPage extends StatefulWidget {
  const MapPage({Key? key}) : super(key: key);

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final Completer<GoogleMapController> _controller = Completer();
  final TextEditingController _fromController = TextEditingController();
  final TextEditingController _toController = TextEditingController();

  LatLng _currentPosition = const LatLng(43.238949, 76.889709);
  LatLng? _start;
  LatLng? _destination;

  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};

  final String googleApiKey = 'AIzaSyBTaYjDwyH5EuNHptdiXrov_fkUUaAE2yU'; 
  bool _isDarkMode = false;

  @override
  void initState() {
    super.initState();
    _determinePosition();
  }

  @override
  void dispose() {
    _fromController.dispose();
    _toController.dispose();
    super.dispose();
  }

  Future<void> _determinePosition() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return;

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return;
      }
      if (permission == LocationPermission.deniedForever) return;

      final pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      setState(() {
        _currentPosition = LatLng(pos.latitude, pos.longitude);
        _start = _currentPosition;
        _markers.add(
          Marker(
            markerId: const MarkerId('me'),
            position: _currentPosition,
            infoWindow: const InfoWindow(title: 'Вы здесь 👋'),
            icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
          ),
        );
      });

      if (_controller.isCompleted) {
        final controller = await _controller.future;
        controller.animateCamera(CameraUpdate.newLatLngZoom(_currentPosition, 15));
      }
    } catch (_) {}
  }

  Future<void> _buildRoute() async {
    if (_start == null || _destination == null) return;

    PolylinePoints polylinePoints = PolylinePoints();
    try {
      final result = await polylinePoints.getRouteBetweenCoordinates(
        request: PolylineRequest(
          origin: PointLatLng(_start!.latitude, _start!.longitude),
          destination: PointLatLng(_destination!.latitude, _destination!.longitude),
          mode: TravelMode.driving,
        ),
        googleApiKey: googleApiKey,
      );

      if (result.points.isNotEmpty) {
        setState(() {
          _polylines = {
            Polyline(
              polylineId: const PolylineId('route'),
              color: Colors.blueAccent,
              width: 5,
              points: result.points.map((p) => LatLng(p.latitude, p.longitude)).toList(),
            ),
          };
        });

        final lats = result.points.map((p) => p.latitude).toList();
        final lngs = result.points.map((p) => p.longitude).toList();
        if (lats.isNotEmpty && lngs.isNotEmpty && _controller.isCompleted) {
          final southWest = LatLng(lats.reduce((a, b) => a < b ? a : b),
              lngs.reduce((a, b) => a < b ? a : b));
          final northEast = LatLng(lats.reduce((a, b) => a > b ? a : b),
              lngs.reduce((a, b) => a > b ? a : b));
          final controller = await _controller.future;
          controller.animateCamera(CameraUpdate.newLatLngBounds(
            LatLngBounds(southwest: southWest, northeast: northEast),
            50,
          ));
        }
      }
    } catch (_) {}
  }

  void _setStartFromPrediction(Prediction p) {
    final lat = double.tryParse(p.lat ?? '') ?? 0.0;
    final lng = double.tryParse(p.lng ?? '') ?? 0.0;
    final pos = LatLng(lat, lng);

    setState(() {
      _start = pos;
      _markers.removeWhere((m) => m.markerId.value == 'start');
      _markers.add(Marker(
        markerId: const MarkerId('start'),
        position: pos,
        infoWindow: const InfoWindow(title: 'Отправление'),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        draggable: true,
        onDragEnd: (newPos) {
          setState(() => _start = newPos);
          _buildRoute();
        },
      ));
    });

    _fromController.text = p.description ?? '';
    FocusScope.of(context).unfocus(); 

    if (_controller.isCompleted) {
      _controller.future.then((c) => c.animateCamera(CameraUpdate.newLatLngZoom(pos, 14)));
    }

    if (_destination != null) _buildRoute();
  }

  void _setDestinationFromPrediction(Prediction p) {
    final lat = double.tryParse(p.lat ?? '') ?? 0.0;
    final lng = double.tryParse(p.lng ?? '') ?? 0.0;
    final pos = LatLng(lat, lng);

    setState(() {
      _destination = pos;
      _markers.removeWhere((m) => m.markerId.value == 'destination');
      _markers.add(Marker(
        markerId: const MarkerId('destination'),
        position: pos,
        infoWindow: const InfoWindow(title: 'Назначение'),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueViolet),
        draggable: true,
        onDragEnd: (newPos) {
          setState(() => _destination = newPos);
          _buildRoute();
        },
      ));
    });

    _toController.text = p.description ?? '';
    FocusScope.of(context).unfocus(); 

    if (_controller.isCompleted) {
      _controller.future.then((c) => c.animateCamera(CameraUpdate.newLatLngZoom(pos, 14)));
    }

    if (_start != null) _buildRoute();
  }

  InputDecoration _inputDecoration(String hint) {
  final isDark = _isDarkMode;

  return InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(
      color: isDark ? Colors.grey[400] : Colors.grey[700],
    ),
    filled: true,
    fillColor: isDark ? const Color(0xFF2C2C2C) : Colors.white,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _isDarkMode ? Colors.black : Colors.grey[100],
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Карта', style: TextStyle(color: Colors.white)),
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(
              _isDarkMode ? Icons.light_mode : Icons.dark_mode,
              color: Colors.white,
            ),
            onPressed: () => setState(() => _isDarkMode = !_isDarkMode),
          ),
        ],
      ),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(target: _currentPosition, zoom: 12),
            markers: _markers,
            polylines: _polylines,
            myLocationEnabled: true,
            onMapCreated: (controller) {
              if (!_controller.isCompleted) _controller.complete(controller);
            },
            onTap: (pos) {
              setState(() {
                _destination = pos;
                _toController.text =
                    '${pos.latitude.toStringAsFixed(6)}, ${pos.longitude.toStringAsFixed(6)}';
                _markers.removeWhere((m) => m.markerId.value == 'destination');
                _markers.add(Marker(
                  markerId: const MarkerId('destination'),
                  position: pos,
                  infoWindow: const InfoWindow(title: 'Назначение (по клику)'),
                  icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueViolet),
                ));
              });
              if (_start != null) _buildRoute();
            },
          ),
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: Column(
              children: [
                GooglePlaceAutoCompleteTextField(
  textEditingController: _fromController,
  googleAPIKey: googleApiKey,
  inputDecoration: _inputDecoration('Откуда...'),
  textStyle: TextStyle(color: _isDarkMode ? Colors.white : Colors.black),
  debounceTime: 400,
  isLatLngRequired: true,
  itemClick: (Prediction p) => _setStartFromPrediction(p),
  getPlaceDetailWithLatLng: (Prediction p) async => _setStartFromPrediction(p),
),

                const SizedBox(height: 10),
                GooglePlaceAutoCompleteTextField(
                  textEditingController: _toController,
                  googleAPIKey: googleApiKey,
                  inputDecoration: _inputDecoration('Куда...'),
                  debounceTime: 400,
                  textStyle: TextStyle(color: _isDarkMode ? Colors.white : Colors.black),
                  isLatLngRequired: true,
                  itemClick: (Prediction p) => _setDestinationFromPrediction(p),
                  getPlaceDetailWithLatLng: (Prediction p) async =>
                      _setDestinationFromPrediction(p),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 18,
            left: 18,
            right: 18,
            child: ElevatedButton.icon(
              onPressed: (_start != null && _destination != null) ? _buildRoute : null,
              icon: const Icon(Icons.alt_route),
              label: const Text('Построить маршрут'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2575FC),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
