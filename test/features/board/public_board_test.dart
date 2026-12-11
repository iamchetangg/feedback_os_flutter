import 'package:dio/dio.dart';
import 'package:feedback_os_flutter/feedback_os_flutter.dart';
import 'package:feedback_os_flutter/src/core/network/api_endpoints.dart';
import 'package:feedback_os_flutter/src/core/network/feedback_os_dio_client.dart';
import 'package:feedback_os_flutter/src/features/feedback/data/models/sdk_config_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockFeedbackOsHttpClient extends Mock implements FeedbackOsHttpClient {}

const _testKey = 'fos_pk_test_live_123';
const _boardUrl = 'https://acme.feedbackos.dev';

Map<String, dynamic> _config({required bool published}) => {
      'app_id': 'app_1',
      'config_version': 2,
      'enabled': true,
      'board': {'enabled': true},
      'roadmap': {'enabled': true},
      'public_board': {'enabled': published, 'url': _boardUrl},
    };

void main() {
  group('SdkConfigModel.publicBoard', () {
    test('parses public_board', () {
      final model = SdkConfigModel.fromJson(_config(published: true));
      expect(model.publicBoard.enabled, isTrue);
      expect(model.publicBoard.url, _boardUrl);
      expect(model.toJson()['public_board'], const {
        'enabled': true,
        'url': _boardUrl,
      });
    });

    test('is disabled when the server omits it', () {
      final model = SdkConfigModel.fromJson(const {'app_id': 'app_1'});
      expect(model.publicBoard.enabled, isFalse);
      expect(model.publicBoard.url, isNull);
    });
  });

  group('FeedbackOS public board', () {
    late MockFeedbackOsHttpClient http;
    late List<Uri> opened;
    var published = true;

    void stubConfig() {
      when(
        () => http.get<Map<String, dynamic>>(
          ApiEndpoints.config(_testKey),
          queryParameters: any(named: 'queryParameters'),
          options: any(named: 'options'),
          cancelToken: any(named: 'cancelToken'),
          includeAuthHeaders: any(named: 'includeAuthHeaders'),
        ),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: ApiEndpoints.config(_testKey)),
          statusCode: 200,
          data: _config(published: published),
        ),
      );
    }

    void stubHandoff(Future<Response<Map<String, dynamic>>> Function() answer) {
      when(
        () => http.post<Map<String, dynamic>>(
          ApiEndpoints.boardHandoff,
          data: any(named: 'data'),
          queryParameters: any(named: 'queryParameters'),
          options: any(named: 'options'),
          cancelToken: any(named: 'cancelToken'),
          includeAuthHeaders: any(named: 'includeAuthHeaders'),
        ),
      ).thenAnswer((_) => answer());
    }

    setUp(() async {
      http = MockFeedbackOsHttpClient();
      opened = [];
      published = true;
      await FeedbackOS.instance.reset();
      await FeedbackOS.instance.initializeTest(
        publishableKey: _testKey,
        deviceIdStore: InMemoryDeviceIdStore(
          initialDeviceId: '12345678-1234-1234-1234-123456789abc',
        ),
        submissionStore: InMemorySubmissionStore(),
        httpClient: http,
        deviceInfoProvider: const StaticDeviceInfoProvider(),
      );
      FeedbackOS.instance.urlLauncher = (url) async {
        opened.add(url);
        return true;
      };
      stubConfig();
    });

    tearDown(() => FeedbackOS.instance.reset());

    test('getPublicBoardUrl returns the URL when published', () async {
      expect(
        await FeedbackOS.instance.getPublicBoardUrl(),
        Uri.parse(_boardUrl),
      );
    });

    test('getPublicBoardUrl returns null when not published', () async {
      published = false;
      stubConfig();
      expect(await FeedbackOS.instance.getPublicBoardUrl(), isNull);
    });

    test('openPublicBoard opens the signed link', () async {
      stubHandoff(
        () async => Response(
          requestOptions: RequestOptions(path: ApiEndpoints.boardHandoff),
          statusCode: 201,
          data: {
            'url': '$_boardUrl/#h=fos_bh_abc',
            'expires_at': '2026-12-11T10:05:00.000Z',
          },
        ),
      );

      expect(await FeedbackOS.instance.openPublicBoard(), isTrue);
      expect(opened, [Uri.parse('$_boardUrl/#h=fos_bh_abc')]);
    });

    test('openPublicBoard falls back to the plain URL when offline', () async {
      stubHandoff(
        () async => throw const FeedbackOsNetworkException('offline'),
      );

      expect(await FeedbackOS.instance.openPublicBoard(), isTrue);
      expect(opened, [Uri.parse(_boardUrl)]);
    });

    test('openPublicBoard throws feature_disabled when not published',
        () async {
      published = false;
      stubConfig();

      await expectLater(
        FeedbackOS.instance.openPublicBoard(),
        throwsA(
          isA<FeedbackOsValidationException>()
              .having((e) => e.code, 'code', 'feature_disabled'),
        ),
      );
      expect(opened, isEmpty);
    });

    test('createPublicBoardLink maps a 404 to feature_disabled', () async {
      stubHandoff(
        () async => throw const FeedbackOsServerException(
          'The public board is off for this app',
          code: 'not_found',
          statusCode: 404,
        ),
      );

      await expectLater(
        FeedbackOS.instance.createPublicBoardLink(),
        throwsA(
          isA<FeedbackOsValidationException>()
              .having((e) => e.code, 'code', 'feature_disabled'),
        ),
      );
    });
  });
}
