/// Where the Athar server is, and the Google client it accepts tokens for.
/// Set at build time:
///
///     flutter build apk --dart-define=ATHAR_API_URL=https://… \
///         --dart-define=GOOGLE_SERVER_CLIENT_ID=….apps.googleusercontent.com
///
/// Without them the app works fully offline and hides account features.
class RemoteConfig {
  const RemoteConfig({required this.apiUrl, required this.googleServerClientId});

  static const fromEnvironment = RemoteConfig(
    apiUrl: String.fromEnvironment('ATHAR_API_URL'),
    googleServerClientId: String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID'),
  );

  final String apiUrl;
  final String googleServerClientId;

  bool get enabled => apiUrl.isNotEmpty && googleServerClientId.isNotEmpty;
}
