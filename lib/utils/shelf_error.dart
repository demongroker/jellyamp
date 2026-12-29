/// Turns a home-shelf load exception into a short, human cause line.
///
/// Returns an empty string when the error is not recognised, so callers can
/// fall back to the generic "Error loading items." text.
String describeShelfError(Object? error) {
  final text = error?.toString() ?? '';
  if (text.contains('Status code: 530') || text.contains('error code: 1033')) {
    return 'Server unreachable — Cloudflare tunnel is down (1033)';
  }
  if (text.contains('SocketException') || text.contains('timed out')) {
    return 'Server unreachable — connection timed out';
  }
  if (text.contains('Status code: 401') || text.contains('Status code: 403')) {
    return 'Sign-in expired — sign in to your server again';
  }
  final status = RegExp(r'Status code: (\d+)').firstMatch(text);
  if (status != null) {
    return 'Server error — HTTP ${status.group(1)}';
  }
  return '';
}
