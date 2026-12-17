import 'package:flutter_test/flutter_test.dart';
import 'package:passenger_app/main.dart';

void main() {
  testWidgets('Passenger App renders correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const PassengerApp());

    // Kiểm tra ứng dụng được khởi tạo.
    expect(find.byType(PassengerApp), findsOneWidget);

    // Chạy thêm một frame để cập nhật giao diện.
    await tester.pump();
  });
}
