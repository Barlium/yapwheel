/// The only place that reads values passed in at build time.
///
/// `flutter build ... --dart-define-from-file=config/app_links.json`
abstract final class AppLinks {
  static const _repository = String.fromEnvironment('REPOSITORY_URL');

  /// The public source code, or null when the build has no valid address.
  static Uri? get repository => parseHttps(_repository);

  /// Accepts only `https` addresses with a host.
  static Uri? parseHttps(String value) {
    final uri = Uri.tryParse(value.trim());
    if (uri == null || !uri.isScheme('https') || uri.host.isEmpty) return null;
    return uri;
  }
}
