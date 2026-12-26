import 'package:dio/dio.dart';
import 'package:feedback_os_flutter/feedback_os_flutter.dart';
import 'package:feedback_os_flutter/src/core/network/feedback_os_dio_client.dart';
import 'package:feedback_os_flutter/src/identity/device_info_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

class _ThrowingProvider implements DeviceInfoProvider {
  @override
  Future<FeedbackDeviceInfo> getDeviceInfo() => throw StateError('no info');
}

class _Capture extends Interceptor {
  final List<RequestOptions> requests = [];

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    requests.add(options);
    handler.resolve(Response(requestOptions: options, statusCode: 200));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  test('describes the running app with header-safe values', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    final headers = await buildAppHeaders(
      const StaticDeviceInfoProvider(
        deviceInfo: FeedbackDeviceInfo(
          osVersion: 'iOS 18',
          appVersion: '2.4.1\u2728',
          build: '87',
          deviceModel: 'iPhone',
        ),
      ),
    );
    expect(headers, {
      'X-FeedbackOS-Platform': 'ios',
      'X-FeedbackOS-App-Version': '2.4.1',
      'X-FeedbackOS-App-Build': '87',
    });
  });

  test('never sends the stand-in version, and never throws', () async {
    // No package_info plugin in unit tests, so the version is unknown.
    final headers = await buildAppHeaders(DefaultDeviceInfoProvider());
    expect(headers.keys, ['X-FeedbackOS-Platform']);
    expect(await buildAppHeaders(_ThrowingProvider()), isEmpty);
  });

  test('every keyed request carries them; the public config does not',
      () async {
    final capture = _Capture();
    final client = FeedbackOsDioClient(
      publishableKey: 'fos_pk_test',
      getDeviceId: () async => 'device',
      getAppHeaders: () => buildAppHeaders(const StaticDeviceInfoProvider()),
      options: const FeedbackOSOptions(),
      customDio: Dio()..interceptors.add(capture),
    );
    await client.get<void>('/a');
    await client.post<void>('/b');
    await client.delete<void>('/c');
    for (final r in capture.requests) {
      expect(r.headers['X-FeedbackOS-App-Version'], '1.2.0');
      expect(r.headers['X-FeedbackOS-App-Build'], '42');
    }
    capture.requests.clear();
    await client.get<void>('/config', includeAuthHeaders: false);
    expect(
      capture.requests.single.headers.keys
          .where((k) => k.startsWith('X-FeedbackOS')),
      isEmpty,
    );
  });
}
