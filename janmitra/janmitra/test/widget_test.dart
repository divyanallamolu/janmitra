import 'package:flutter_test/flutter_test.dart';
import 'package:janmitra_ai/src/core/constants/app_constants.dart';

void main() {
  test('app name is stable', () {
    expect(AppConstants.appName, 'JanMitra AI');
  });
}
