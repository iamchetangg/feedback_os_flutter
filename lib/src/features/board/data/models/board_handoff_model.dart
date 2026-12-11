import '../../domain/entities/board_handoff.dart';

class BoardHandoffModel extends BoardHandoff {
  const BoardHandoffModel({required super.url, required super.expiresAt});

  factory BoardHandoffModel.fromJson(Map<String, dynamic> json) {
    final url = Uri.tryParse(json['url'] as String? ?? '');
    if (url == null || !url.hasScheme) {
      throw const FormatException('board-handoff response has no url');
    }
    return BoardHandoffModel(
      url: url,
      expiresAt: DateTime.tryParse(json['expires_at'] as String? ?? '') ??
          DateTime.now().add(const Duration(minutes: 5)),
    );
  }
}
