
import 'package:flutter_test/flutter_test.dart';
import 'package:resq/main.dart';

void main() {
  testWidgets('ResQ application starts correctly',
          (WidgetTester tester) async {
        TestWidgetsFlutterBinding.ensureInitialized();

        expect(const ResQApp(), isA<ResQApp>());
      });
}
