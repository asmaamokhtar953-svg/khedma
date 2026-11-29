import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:khedma/core/network/user_api_service.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Get users from API returns valid users', (tester) async {
    final service = UserApiService();

    final users = await service.getUsers();

    expect(users, isNotEmpty);
    expect(users.every((user) => user.id.isNotEmpty), isTrue);
    expect(users.every((user) => user.name.isNotEmpty), isTrue);
  });
}
