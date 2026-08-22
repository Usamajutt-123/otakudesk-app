/// Build-time configuration for the OTAKUDESK app.
///
/// The production API base URL. Point this at the deployed website root —
/// the app appends `/api/v1/...` to it. It can also be overridden at runtime
/// from the in-app Settings screen (useful while testing against a local or
/// staging backend), which is persisted in shared_preferences.
class AppConfig {
  AppConfig._();

  /// Production backend origin (the OTAKUDESK website).
  static const String defaultApiBaseUrl = 'https://otakudesk.com';

  /// Where the runtime override is stored in shared_preferences.
  static const String apiBaseUrlPrefKey = 'api_base_url_override';

  /// App-facing storage keys (see LocalStore).
  static const String favoritesPrefKey = 'favorites_v1';
  static const String historyPrefKey = 'history_v1';
  static const String themeModePrefKey = 'theme_mode_v1';
}
