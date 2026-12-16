import 'package:flutter_test/flutter_test.dart';
import 'package:tui_flutter_app/core/errors/app_exception.dart';
import 'package:tui_flutter_app/features/trip_planner/data/models/city_model.dart';
import 'package:tui_flutter_app/features/trip_planner/data/models/connection_model.dart';

void main() {
  test('parses nested connection JSON and maps long to longitude', () {
    final model = ConnectionModel.fromJson({
      'from': 'London',
      'to': 'Tokyo',
      'price': 220,
      'coordinates': {
        'from': {'lat': 51.5285582, 'long': -0.241681},
        'to': {'lat': 35.652832, 'long': 139.839478},
      },
    });
    final entity = model.toEntity();
    expect(entity.from, 'London');
    expect(entity.to, 'Tokyo');
    expect(entity.price, 220);
    expect(entity.fromCoordinate.latitude, 51.5285582);
    expect(entity.fromCoordinate.longitude, -0.241681);
  });

  test('parses numeric prices and rejects missing coordinates', () {
    expect(
      () => ConnectionModel.fromJson({'from': 'A', 'to': 'B', 'price': 12.5}),
      throwsA(isA<AppException>()),
    );
  });

  test('resolves relative city image URLs against the API base', () {
    final model = CityModel.fromJson({
      'name': 'London',
      'imageUrl': '/assets/cities/london.svg',
    }, Uri.parse('http://127.0.0.1:8000'));
    expect(
      model.toEntity().imageUrl.toString(),
      'http://127.0.0.1:8000/assets/cities/london.svg',
    );
  });

  test('rejects malformed city records', () {
    expect(
      () => CityModel.fromJson({
        'name': '',
        'imageUrl': '/assets/cities/default.svg',
      }, Uri.parse('http://127.0.0.1:8000')),
      throwsA(isA<AppException>()),
    );
  });
}
