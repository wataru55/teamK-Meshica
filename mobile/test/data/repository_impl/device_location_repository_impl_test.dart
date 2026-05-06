import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart' as geolocator;
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/data/repository_impl/device_location_repository_impl.dart';
import 'package:meshica_mobile_app/data/service/device_location_service.dart';
import 'package:meshica_mobile_app/domain/model/device_location.dart';
import 'package:meshica_mobile_app/domain/model/device_location_permission_status.dart';

void main() {
  group('正常系', () {
    test('permission 状態を geolocator enum から domain enum へ変換する', () async {
      final cases =
          <geolocator.LocationPermission, DeviceLocationPermissionStatus>{
            geolocator.LocationPermission.denied:
                DeviceLocationPermissionStatus.denied,
            geolocator.LocationPermission.deniedForever:
                DeviceLocationPermissionStatus.deniedForever,
            geolocator.LocationPermission.whileInUse:
                DeviceLocationPermissionStatus.whileInUse,
            geolocator.LocationPermission.always:
                DeviceLocationPermissionStatus.always,
            geolocator.LocationPermission.unableToDetermine:
                DeviceLocationPermissionStatus.unableToDetermine,
          };

      for (final entry in cases.entries) {
        final service = FakeDeviceLocationService(initialPermission: entry.key);
        final repository = DeviceLocationRepositoryImpl(service);

        final status = await repository.checkDeviceLocationPermission();

        expect(status, entry.value);
        expect(service.checkPermissionCount, 1);
        expect(service.requestPermissionCount, 0);
        expect(service.isLocationServiceEnabledCount, 0);
        expect(service.getCurrentPositionCount, 0);
      }
    });

    test('Position の緯度経度だけを DeviceLocation へ変換する', () async {
      final service = FakeDeviceLocationService(
        initialPermission: geolocator.LocationPermission.denied,
        requestedPermission: geolocator.LocationPermission.whileInUse,
        position: _buildPosition(latitude: 35.681236, longitude: 139.767125),
      );
      final repository = DeviceLocationRepositoryImpl(service);

      final location = await repository.fetchCurrentDeviceLocation();

      expect(
        location,
        const DeviceLocation(latitude: 35.681236, longitude: 139.767125),
      );
      expect(service.isLocationServiceEnabledCount, 1);
      expect(service.checkPermissionCount, 1);
      expect(service.requestPermissionCount, 1);
      expect(service.getCurrentPositionCount, 1);
    });

    test('権限が許可済みなら権限リクエストせず現在位置を取得する', () async {
      final service = FakeDeviceLocationService(
        initialPermission: geolocator.LocationPermission.always,
        position: _buildPosition(latitude: 35, longitude: 139),
      );
      final repository = DeviceLocationRepositoryImpl(service);

      await repository.fetchCurrentDeviceLocation();

      expect(service.requestPermissionCount, 0);
      expect(service.getCurrentPositionCount, 1);
    });

    test('permission request 結果を domain enum へ変換し現在位置は取得しない', () async {
      final service = FakeDeviceLocationService(
        requestedPermission: geolocator.LocationPermission.whileInUse,
      );
      final repository = DeviceLocationRepositoryImpl(service);

      final status = await repository.requestDeviceLocationPermission();

      expect(status, DeviceLocationPermissionStatus.whileInUse);
      expect(service.requestPermissionCount, 1);
      expect(service.checkPermissionCount, 0);
      expect(service.isLocationServiceEnabledCount, 0);
      expect(service.getCurrentPositionCount, 0);
    });
  });

  group('異常系', () {
    test('permission check 中の権限拒否例外を permissionDenied へ変換する', () async {
      const cause = geolocator.PermissionDeniedException('denied');
      final service = FakeDeviceLocationService(
        checkPermissionException: cause,
      );
      final repository = DeviceLocationRepositoryImpl(service);

      final exception = await _captureDeviceLocationExceptionFromPermission(
        repository.checkDeviceLocationPermission(),
      );

      expect(exception.reason, DeviceLocationFailureReason.permissionDenied);
      expect(exception.cause, same(cause));
    });

    test('permission check 中の PlatformException を unavailable へ変換する', () async {
      final cause = PlatformException(code: 'permission_unavailable');
      final service = FakeDeviceLocationService(
        checkPermissionException: cause,
      );
      final repository = DeviceLocationRepositoryImpl(service);

      final exception = await _captureDeviceLocationExceptionFromPermission(
        repository.checkDeviceLocationPermission(),
      );

      expect(exception.reason, DeviceLocationFailureReason.unavailable);
      expect(exception.cause, same(cause));
    });

    test('位置情報サービス無効時は serviceDisabled を返し権限確認しない', () async {
      final service = FakeDeviceLocationService(
        isServiceEnabled: false,
        position: _buildPosition(latitude: 35, longitude: 139),
      );
      final repository = DeviceLocationRepositoryImpl(service);

      final exception = await _captureDeviceLocationException(
        repository.fetchCurrentDeviceLocation(),
      );

      expect(exception.reason, DeviceLocationFailureReason.serviceDisabled);
      expect(exception.message, 'device location service disabled');
      expect(exception.cause, isFalse);
      expect(exception.stackTrace, isNotNull);
      expect(service.checkPermissionCount, 0);
      expect(service.getCurrentPositionCount, 0);
    });

    test('権限リクエスト後も拒否なら permissionDenied を返す', () async {
      final service = FakeDeviceLocationService(
        initialPermission: geolocator.LocationPermission.denied,
        requestedPermission: geolocator.LocationPermission.denied,
        position: _buildPosition(latitude: 35, longitude: 139),
      );
      final repository = DeviceLocationRepositoryImpl(service);

      final exception = await _captureDeviceLocationException(
        repository.fetchCurrentDeviceLocation(),
      );

      expect(exception.reason, DeviceLocationFailureReason.permissionDenied);
      expect(exception.message, 'device location permission denied');
      expect(exception.cause, geolocator.LocationPermission.denied);
      expect(service.requestPermissionCount, 1);
      expect(service.getCurrentPositionCount, 0);
    });

    test('恒久拒否済みなら権限リクエストせず permissionDenied を返す', () async {
      final service = FakeDeviceLocationService(
        initialPermission: geolocator.LocationPermission.deniedForever,
        position: _buildPosition(latitude: 35, longitude: 139),
      );
      final repository = DeviceLocationRepositoryImpl(service);

      final exception = await _captureDeviceLocationException(
        repository.fetchCurrentDeviceLocation(),
      );

      expect(exception.reason, DeviceLocationFailureReason.permissionDenied);
      expect(exception.cause, geolocator.LocationPermission.deniedForever);
      expect(service.requestPermissionCount, 0);
      expect(service.getCurrentPositionCount, 0);
    });

    test('権限状態を判定できない場合は unavailable を返す', () async {
      final service = FakeDeviceLocationService(
        initialPermission: geolocator.LocationPermission.unableToDetermine,
        position: _buildPosition(latitude: 35, longitude: 139),
      );
      final repository = DeviceLocationRepositoryImpl(service);

      final exception = await _captureDeviceLocationException(
        repository.fetchCurrentDeviceLocation(),
      );

      expect(exception.reason, DeviceLocationFailureReason.unavailable);
      expect(exception.message, 'device location unavailable');
      expect(exception.cause, geolocator.LocationPermission.unableToDetermine);
      expect(service.getCurrentPositionCount, 0);
    });

    test('geolocator の権限拒否例外を permissionDenied へ変換する', () async {
      const cause = geolocator.PermissionDeniedException('denied');
      final service = FakeDeviceLocationService(
        getCurrentPositionException: cause,
      );
      final repository = DeviceLocationRepositoryImpl(service);

      final exception = await _captureDeviceLocationException(
        repository.fetchCurrentDeviceLocation(),
      );

      expect(exception.reason, DeviceLocationFailureReason.permissionDenied);
      expect(exception.cause, same(cause));
      expect(exception.stackTrace, isNotNull);
    });

    test('geolocator のサービス無効例外を serviceDisabled へ変換する', () async {
      const cause = geolocator.LocationServiceDisabledException();
      final service = FakeDeviceLocationService(
        getCurrentPositionException: cause,
      );
      final repository = DeviceLocationRepositoryImpl(service);

      final exception = await _captureDeviceLocationException(
        repository.fetchCurrentDeviceLocation(),
      );

      expect(exception.reason, DeviceLocationFailureReason.serviceDisabled);
      expect(exception.cause, same(cause));
    });

    test('現在位置取得の timeout を timeout へ変換する', () async {
      final cause = TimeoutException('timed out');
      final service = FakeDeviceLocationService(
        getCurrentPositionException: cause,
      );
      final repository = DeviceLocationRepositoryImpl(service);

      final exception = await _captureDeviceLocationException(
        repository.fetchCurrentDeviceLocation(),
      );

      expect(exception.reason, DeviceLocationFailureReason.timeout);
      expect(exception.message, 'device location request timed out');
      expect(exception.cause, same(cause));
    });

    test('PlatformException を unavailable へ変換する', () async {
      final cause = PlatformException(code: 'location_unavailable');
      final service = FakeDeviceLocationService(
        getCurrentPositionException: cause,
      );
      final repository = DeviceLocationRepositoryImpl(service);

      final exception = await _captureDeviceLocationException(
        repository.fetchCurrentDeviceLocation(),
      );

      expect(exception.reason, DeviceLocationFailureReason.unavailable);
      expect(exception.cause, same(cause));
    });

    test(
      'permission request 中の PlatformException を unavailable へ変換する',
      () async {
        final cause = PlatformException(code: 'permission_unavailable');
        final service = FakeDeviceLocationService(
          requestPermissionException: cause,
        );
        final repository = DeviceLocationRepositoryImpl(service);

        final exception = await _captureDeviceLocationExceptionFromPermission(
          repository.requestDeviceLocationPermission(),
        );

        expect(exception.reason, DeviceLocationFailureReason.unavailable);
        expect(exception.cause, same(cause));
      },
    );
  });
}

geolocator.Position _buildPosition({
  required double latitude,
  required double longitude,
}) {
  return geolocator.Position(
    longitude: longitude,
    latitude: latitude,
    timestamp: DateTime.utc(2026, 4, 28),
    accuracy: 10,
    altitude: 20,
    altitudeAccuracy: 30,
    heading: 40,
    headingAccuracy: 50,
    speed: 60,
    speedAccuracy: 70,
    floor: 8,
    isMocked: true,
  );
}

Future<DeviceLocationException> _captureDeviceLocationException(
  Future<DeviceLocation> future,
) async {
  try {
    await future;
  } on DeviceLocationException catch (e) {
    return e;
  }

  fail('DeviceLocationException was not thrown');
}

Future<DeviceLocationException> _captureDeviceLocationExceptionFromPermission(
  Future<DeviceLocationPermissionStatus> future,
) async {
  try {
    await future;
  } on DeviceLocationException catch (e) {
    return e;
  }

  fail('DeviceLocationException was not thrown');
}

final class FakeDeviceLocationService implements DeviceLocationService {
  FakeDeviceLocationService({
    this.isServiceEnabled = true,
    this.initialPermission = geolocator.LocationPermission.whileInUse,
    this.requestedPermission = geolocator.LocationPermission.whileInUse,
    this.position,
    this.checkPermissionException,
    this.requestPermissionException,
    this.getCurrentPositionException,
  });

  final bool isServiceEnabled;
  final geolocator.LocationPermission initialPermission;
  final geolocator.LocationPermission requestedPermission;
  final geolocator.Position? position;
  final Exception? checkPermissionException;
  final Exception? requestPermissionException;
  final Exception? getCurrentPositionException;
  int isLocationServiceEnabledCount = 0;
  int checkPermissionCount = 0;
  int requestPermissionCount = 0;
  int getCurrentPositionCount = 0;

  @override
  Future<bool> isLocationServiceEnabled() async {
    isLocationServiceEnabledCount += 1;
    return isServiceEnabled;
  }

  @override
  Future<geolocator.LocationPermission> checkPermission() async {
    checkPermissionCount += 1;

    final exception = checkPermissionException;
    if (exception != null) {
      throw exception;
    }

    return initialPermission;
  }

  @override
  Future<geolocator.LocationPermission> requestPermission() async {
    requestPermissionCount += 1;
    final exception = requestPermissionException;
    if (exception != null) {
      throw exception;
    }

    return requestedPermission;
  }

  @override
  Future<geolocator.Position> getCurrentPosition() async {
    getCurrentPositionCount += 1;

    final exception = getCurrentPositionException;
    if (exception != null) {
      throw exception;
    }

    final position = this.position;
    if (position == null) {
      throw StateError('position is not set');
    }

    return position;
  }
}
