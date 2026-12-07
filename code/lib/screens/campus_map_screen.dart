import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/campus_location.dart';

class CampusMapScreen extends StatefulWidget {
  final List<CampusLocation> locations;
  final CampusLocation? initialLocation;

  const CampusMapScreen({
    super.key,
    required this.locations,
    this.initialLocation,
  });

  // Creates the mutable state associated with the campus map screen.
  @override
  State<CampusMapScreen> createState() => _CampusMapScreenState();
}

class _CampusMapScreenState extends State<CampusMapScreen> {
  final MapController _controller = MapController();

  CampusLocation? _selected;

  // Only include locations with coordinates.
  List<CampusLocation> get _mappedLocations =>
      widget.locations.where((location) => location.point != null).toList();

  // Initializes the map and selects the location passed from the directory, if available.
  @override
  void initState() {
    super.initState();
    if (widget.initialLocation?.point != null) {
      _selected = widget.initialLocation;
    }
  }

  // Releases the map controller when the screen is removed.
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Select a location and optionally move the map.
  void _select(CampusLocation location, {bool moveMap = false}) {
    setState(() {
      _selected = location;
    });

    if (moveMap && location.point != null) {
      _controller.move(location.point!, 18);
    }
  }

  // Fit all available campus locations on the map.
  void _showAll() {
    if (_mappedLocations.isEmpty) return;

    _controller.fitCamera(
      CameraFit.coordinates(
        coordinates: [for (final location in _mappedLocations) location.point!],
        padding: const EdgeInsets.all(48),
        maxZoom: 18,
      ),
    );
  }

  // Create a marker for each campus location.
  Marker _buildMarker(CampusLocation location) {
    final bool selected = location == _selected;
    final double size = selected ? 48 : 36;

    return Marker(
      point: location.point!,
      width: size,
      height: size,
      alignment: Alignment.topCenter,
      child: GestureDetector(
        onTap: () => _select(location),
        child: Icon(
          Icons.location_on,
          size: size,
          color: selected ? Colors.red : Colors.indigo,
        ),
      ),
    );
  }

  // Builds the interactive map with location markers and map attribution.
  Widget _buildMap() {
    final selected = _selected;

    return FlutterMap(
      mapController: _controller,
      options: MapOptions(
        initialCenter: selected?.point ?? const LatLng(43.9455, -78.8966),
        initialZoom: selected != null ? 18 : 16,
        onTap: (tapPosition, point) {
          setState(() {
            _selected = null;
          });
        },
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.code',
        ),

        // Highlight the selected location.
        if (selected?.point != null)
          CircleLayer(
            circles: [
              CircleMarker(
                point: selected!.point!,
                radius: 40,
                useRadiusInMeter: true,
                color: Colors.red.withValues(alpha: 0.15),
                borderColor: Colors.red,
                borderStrokeWidth: 2,
              ),
            ],
          ),

        MarkerLayer(
          markers: [
            for (final location in _mappedLocations)
              if (location != selected) _buildMarker(location),

            if (selected?.point != null) _buildMarker(selected!),
          ],
        ),

        SimpleAttributionLayer.singleLink(
          text: 'OpenStreetMap contributors',
          onTap: () =>
              launchUrl(Uri.parse('https://www.openstreetmap.org/copyright')),
        ),
      ],
    );
  }

  // Builds a scrollable list of campus locations that can be selected on the map.
  Widget _buildLocationList() {
    return ListView(
      children: [
        for (final location in _mappedLocations)
          ListTile(
            selected: location == _selected,
            leading: Icon(location.icon),
            title: Text(location.name),
            subtitle: Text(location.category),
            onTap: () => _select(location, moveMap: true),
          ),
      ],
    );
  }

  // Builds the campus map screen with the map, selected location and location list.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_selected?.name ?? 'Campus Map'),
        actions: [
          IconButton(
            tooltip: 'Show all locations',
            onPressed: _showAll,
            icon: const Icon(Icons.zoom_out_map),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(flex: 3, child: _buildMap()),
          const Divider(height: 1),
          Expanded(flex: 2, child: _buildLocationList()),
        ],
      ),
    );
  }
}