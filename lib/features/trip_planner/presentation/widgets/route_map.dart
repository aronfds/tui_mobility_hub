import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../domain/entities/coordinate.dart';

class RouteMap extends StatelessWidget {
  const RouteMap({
    required this.coordinates,
    required this.cityNames,
    super.key,
  });

  final List<Coordinate> coordinates;
  final List<String> cityNames;

  @override
  Widget build(BuildContext context) {
    if (coordinates.isEmpty || coordinates.length != cityNames.length) {
      return const Card(
        child: SizedBox(
          height: 300,
          child: Center(
            child: Text('Map will appear after a route is selected'),
          ),
        ),
      );
    }

    final points = coordinates
        .map((coordinate) => LatLng(coordinate.latitude, coordinate.longitude))
        .toList(growable: false);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: 420,
        child: FlutterMap(
          key: ValueKey(Object.hashAll(<Object>[...coordinates, ...cityNames])),
          options: MapOptions(
            initialCameraFit: CameraFit.coordinates(
              coordinates: points,
              padding: const EdgeInsets.all(48),
            ),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.tui_flutter_app',
            ),
            PolylineLayer(
              polylines: [
                Polyline(
                  points: points,
                  strokeWidth: 4,
                  color: Colors.deepPurple,
                ),
              ],
            ),
            MarkerLayer(
              markers: [
                for (var index = 0; index < points.length; index++)
                  Marker(
                    point: points[index],
                    alignment: Alignment.bottomCenter,
                    width: 150,
                    height: 58,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(6),
                            boxShadow: const [
                              BoxShadow(color: Colors.black26, blurRadius: 4),
                            ],
                          ),
                          child: Text(
                            cityNames[index],
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.black87,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        CircleAvatar(
                          radius: 12,
                          backgroundColor: Colors.deepPurple,
                          child: Text(
                            '${index + 1}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
