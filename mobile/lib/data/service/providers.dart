import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/data/service/connect/connect_providers.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/public/community/v1/user.connect.client.dart';
import 'package:meshica_mobile_app/data/service/profile_api_service.dart';
import 'package:meshica_mobile_app/data/service/profile_api_service_connect.dart';

export 'connect/connect_providers.dart';
export 'local_storage/flutter_secure_storage_adapter.dart';
export 'local_storage/preferences_data_source.dart';
export 'local_storage/shared_preferences_storage.dart';
export 'profile_api_service.dart';
export 'profile_api_service_connect.dart';

/// プロフィール API service の実装を返します。
final profileApiServiceProvider = Provider<ProfileApiService>((ref) {
  final transport = ref.watch(connectTransportProvider);
  return ConnectProfileApiService(UserServiceClient(transport));
});
