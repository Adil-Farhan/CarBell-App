import 'package:carbell_app/core/config/app_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('builds API endpoint URIs from normalized paths', () {
    expect(
      AppConfig.apiUri('/api/meta').toString(),
      '${AppConfig.apiBaseUrl}/api/meta',
    );
    expect(
      AppConfig.apiUri('api/v1/vehicles').toString(),
      '${AppConfig.apiBaseUrl}/api/v1/vehicles',
    );
  });
}
