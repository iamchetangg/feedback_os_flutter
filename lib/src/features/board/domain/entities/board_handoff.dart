import 'package:equatable/equatable.dart';

/// A one-time link to the public board, signed in as the current end user.
///
/// The token in [url] can be redeemed once, before [expiresAt].
class BoardHandoff extends Equatable {
  final Uri url;
  final DateTime expiresAt;

  const BoardHandoff({required this.url, required this.expiresAt});

  @override
  List<Object?> get props => [url, expiresAt];
}
