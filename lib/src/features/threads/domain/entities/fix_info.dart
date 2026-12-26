import 'package:equatable/equatable.dart';

/// Whether the version of the app this person runs has a shipped fix.
enum FixState {
  /// The fix is in a newer version than theirs: they need to update.
  ready,

  /// The version they run has the fix.
  available,
}

/// Where a shipped fix stands for the current user.
///
/// `null` on an item means the team didn't say which version has it.
class FixInfo extends Equatable {
  final FixState state;

  /// The version with the fix, e.g. `2.4.1`.
  final String? version;

  /// `ios`, `android` or `web`.
  final String? platform;

  /// The App Store or Google Play page, when the team set one.
  final String? storeUrl;

  const FixInfo({
    required this.state,
    this.version,
    this.platform,
    this.storeUrl,
  });

  /// Reads the `fix` object of the API. Returns `null` for anything else,
  /// including states this SDK version doesn't know.
  static FixInfo? tryParse(Object? json) {
    if (json is! Map) return null;
    final state = switch (json['state']) {
      'ready' => FixState.ready,
      'available' => FixState.available,
      _ => null,
    };
    if (state == null) return null;
    String? read(String key) {
      final value = json[key];
      return value is String && value.isNotEmpty ? value : null;
    }

    return FixInfo(
      state: state,
      version: read('version'),
      platform: read('platform'),
      storeUrl: read('store_url'),
    );
  }

  Map<String, dynamic> toJson() => {
        'state': state.name,
        'version': version,
        'platform': platform,
        'store_url': storeUrl,
      };

  @override
  List<Object?> get props => [state, version, platform, storeUrl];
}

/// Why an item is in the user's list.
enum FeedbackRelation {
  /// They sent it.
  submitted,

  /// They voted for someone else's request and it shipped. Read-only: there is
  /// no conversation to reply to.
  voted;

  static FeedbackRelation parse(Object? value) =>
      value == 'voted' ? FeedbackRelation.voted : FeedbackRelation.submitted;
}
