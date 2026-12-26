abstract final class ApiEndpoints {
  static const String _apiUrlOverride =
      String.fromEnvironment('FEEDBACKOS_API_URL');

  static final Uri baseUrl = Uri.parse(
    _apiUrlOverride.isEmpty ? 'https://api.feedbackos.dev' : _apiUrlOverride,
  );

  static const String sdkBase = '/v1/sdk';

  static String config(String key) => '$sdkBase/config/$key';
  static const String ping = '$sdkBase/ping';
  static const String identify = '$sdkBase/identify';
  static const String feedback = '$sdkBase/feedback';
  static const String uploads = '$sdkBase/uploads';

  // Board & Roadmap endpoints
  static const String board = '$sdkBase/board';
  static const String roadmap = '$sdkBase/roadmap';
  static String itemVote(String itemId) => '$sdkBase/items/$itemId/vote';
  static const String boardHandoff = '$sdkBase/board-handoff';

  // Threads & My Items endpoints
  static const String meItems = '$sdkBase/me/items';
  static const String meUnread = '$sdkBase/me/unread';
  static const String meStream = '$sdkBase/me/stream';
  static String meItemDetail(String itemId) => '$sdkBase/me/items/$itemId';
  static String meItemRead(String itemId) => '$sdkBase/me/items/$itemId/read';
  static String meItemReplies(String itemId) =>
      '$sdkBase/me/items/$itemId/replies';

  // Header names
  static const String headerApiKey = 'X-FeedbackOS-Key';
  static const String headerDevice = 'X-FeedbackOS-Device';
  static const String headerPlatform = 'X-FeedbackOS-Platform';
  static const String headerAppVersion = 'X-FeedbackOS-App-Version';
  static const String headerAppBuild = 'X-FeedbackOS-App-Build';
}
