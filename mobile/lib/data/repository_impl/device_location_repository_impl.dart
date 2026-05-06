import 'dart:async';

import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart' as geolocator;
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/data/service/device_location_service.dart';
import 'package:meshica_mobile_app/domain/model/device_location.dart';
import 'package:meshica_mobile_app/domain/model/device_location_permission_status.dart';
import 'package:meshica_mobile_app/domain/repository_interface/device_location_repository.dart';

/// 端末位置情報 service を domain 契約へ変換する Repository 実装です。
final class DeviceLocationRepositoryImpl implements DeviceLocationRepository {
  const DeviceLocationRepositoryImpl(this._service);

  final DeviceLocationService _service;

  DeviceLocationPermissionStatus _toDomainPermission(
    geolocator.LocationPermission permission,
  ) {
    return switch (permission) {
      geolocator.LocationPermission.denied =>
        DeviceLocationPermissionStatus.denied,
      geolocator.LocationPermission.deniedForever =>
        DeviceLocationPermissionStatus.deniedForever,
      geolocator.LocationPermission.whileInUse =>
        DeviceLocationPermissionStatus.whileInUse,
      geolocator.LocationPermission.always =>
        DeviceLocationPermissionStatus.always,
      geolocator.LocationPermission.unableToDetermine =>
        DeviceLocationPermissionStatus.unableToDetermine,
    };
  }

  @override
  Future<DeviceLocationPermissionStatus> checkDeviceLocationPermission() async {
    try {
      final permission = await _service.checkPermission();
      return _toDomainPermission(permission);
    } on geolocator.PermissionDeniedException catch (e, st) {
      Error.throwWithStackTrace(
        DeviceLocationException.fromReason(
          reason: DeviceLocationFailureReason.permissionDenied,
          cause: e,
          stackTrace: st,
        ),
        st,
      );
    } on PlatformException catch (e, st) {
      Error.throwWithStackTrace(
        DeviceLocationException.fromReason(
          reason: DeviceLocationFailureReason.unavailable,
          cause: e,
          stackTrace: st,
        ),
        st,
      );
    } on Exception catch (e, st) {
      Error.throwWithStackTrace(
        DeviceLocationException.fromReason(
          reason: DeviceLocationFailureReason.unavailable,
          cause: e,
          stackTrace: st,
        ),
        st,
      );
    }
  }

  @override
  Future<DeviceLocationPermissionStatus>
  requestDeviceLocationPermission() async {
    try {
      final permission = await _service.requestPermission();
      return _toDomainPermission(permission);
    } on geolocator.PermissionDeniedException catch (e, st) {
      Error.throwWithStackTrace(
        DeviceLocationException.fromReason(
          reason: DeviceLocationFailureReason.permissionDenied,
          cause: e,
          stackTrace: st,
        ),
        st,
      );
    } on PlatformException catch (e, st) {
      Error.throwWithStackTrace(
        DeviceLocationException.fromReason(
          reason: DeviceLocationFailureReason.unavailable,
          cause: e,
          stackTrace: st,
        ),
        st,
      );
    } on Exception catch (e, st) {
      Error.throwWithStackTrace(
        DeviceLocationException.fromReason(
          reason: DeviceLocationFailureReason.unavailable,
          cause: e,
          stackTrace: st,
        ),
        st,
      );
    }
  }

  @override
  Future<DeviceLocation> fetchCurrentDeviceLocation() async {
    try {
      final isServiceEnabled = await _service.isLocationServiceEnabled();
      if (!isServiceEnabled) {
        throw DeviceLocationException.fromReason(
          reason: DeviceLocationFailureReason.serviceDisabled,
          cause: isServiceEnabled,
          stackTrace: StackTrace.current,
        );
      }

      var permission = await _service.checkPermission();
      if (permission == geolocator.LocationPermission.denied) {
        permission = await _service.requestPermission();
      }

      switch (permission) {
        case geolocator.LocationPermission.always:
        case geolocator.LocationPermission.whileInUse:
          break;
        case geolocator.LocationPermission.denied:
        case geolocator.LocationPermission.deniedForever:
          throw DeviceLocationException.fromReason(
            reason: DeviceLocationFailureReason.permissionDenied,
            cause: permission,
            stackTrace: StackTrace.current,
          );
        case geolocator.LocationPermission.unableToDetermine:
          throw DeviceLocationException.fromReason(
            reason: DeviceLocationFailureReason.unavailable,
            cause: permission,
            stackTrace: StackTrace.current,
          );
      }

      final position = await _service.getCurrentPosition();
      return DeviceLocation(
        latitude: position.latitude,
        longitude: position.longitude,
      );
    } on DeviceLocationException {
      rethrow;
    } on geolocator.PermissionDeniedException catch (e, st) {
      Error.throwWithStackTrace(
        DeviceLocationException.fromReason(
          reason: DeviceLocationFailureReason.permissionDenied,
          cause: e,
          stackTrace: st,
        ),
        st,
      );
    } on geolocator.LocationServiceDisabledException catch (e, st) {
      Error.throwWithStackTrace(
        DeviceLocationException.fromReason(
          reason: DeviceLocationFailureReason.serviceDisabled,
          cause: e,
          stackTrace: st,
        ),
        st,
      );
    } on TimeoutException catch (e, st) {
      Error.throwWithStackTrace(
        DeviceLocationException.fromReason(
          reason: DeviceLocationFailureReason.timeout,
          cause: e,
          stackTrace: st,
        ),
        st,
      );
    } on PlatformException catch (e, st) {
      Error.throwWithStackTrace(
        DeviceLocationException.fromReason(
          reason: DeviceLocationFailureReason.unavailable,
          cause: e,
          stackTrace: st,
        ),
        st,
      );
    } on Exception catch (e, st) {
      Error.throwWithStackTrace(
        DeviceLocationException.fromReason(
          reason: DeviceLocationFailureReason.unavailable,
          cause: e,
          stackTrace: st,
        ),
        st,
      );
    }
  }
}
