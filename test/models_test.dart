import 'package:flutter_test/flutter_test.dart';
import 'package:khedma/core/enums/worker_status.dart';
import 'package:khedma/core/enums/user_role.dart';
import 'package:khedma/core/models/user_model.dart';
import 'package:khedma/core/models/worker_model.dart';

void main() {
  group('UserModel.fromJson', () {
    test('reads favorites from a JSON list or an encoded JSON string', () {
      final fromList = UserModel.fromJson(
        _userJson(favorites: ['worker-1', 2]),
      );
      final fromString = UserModel.fromJson(
        _userJson(favorites: '["worker-1", "worker-2"]'),
      );

      expect(fromList.favorites, ['worker-1', '2']);
      expect(fromString.favorites, ['worker-1', 'worker-2']);
    });

    test('uses safe defaults for missing or malformed data', () {
      expect(
        UserModel.fromJson(_userJson(favorites: '{bad json}')).favorites,
        isEmpty,
      );
      expect(UserModel.fromJson({'favorites': 42}).favorites, isEmpty);
      expect(UserModel.fromJson({}).role, UserRole.customer);
    });
  });

  group('WorkerModel.fromJson', () {
    test('converts numeric and string values from API payloads', () {
      final worker = WorkerModel.fromJson({
        'id': 'worker-1',
        'experience': '4',
        'price': 250.8,
        'rating': '4.5',
        'available': 'true',
        'status': 'approved',
        'portfolioImages': '["image.png"]',
        'reviews': '[{"text":"Great"}]',
      });

      expect(worker.experience, 4);
      expect(worker.price, 250);
      expect(worker.rating, 4.5);
      expect(worker.isAvailable, isTrue);
      expect(worker.status, WorkerStatus.approved);
      expect(worker.portfolioImages, ['image.png']);
      expect(worker.reviews, [
        {'text': 'Great'},
      ]);
    });

    test('uses defaults for invalid or missing values', () {
      final worker = WorkerModel.fromJson({
        'experience': 'unknown',
        'price': null,
        'rating': 'NaN',
        'portfolioImages': '{bad json}',
        'reviews': 'not a list',
      });

      expect(worker.experience, 0);
      expect(worker.price, 0);
      expect(worker.rating, 0);
      expect(worker.status, WorkerStatus.pending);
      expect(worker.portfolioImages, isEmpty);
      expect(worker.reviews, isEmpty);
    });
  });
}

Map<String, dynamic> _userJson({dynamic favorites}) => {
  'id': 'user-1',
  'name': 'Test User',
  'email': 'test@example.com',
  'role': 'customer',
  'favorites': favorites,
};
