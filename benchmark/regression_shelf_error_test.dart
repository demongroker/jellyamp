import 'package:finamp/utils/shelf_error.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('describeShelfError', () {
    test('names the Cloudflare tunnel outage', () {
      const err =
          'Could not fetch the response for GET https://watch.example/Users/u/Items/i. '
          'Status code: 530, error: error code: 1033';
      expect(describeShelfError(err), contains('Cloudflare tunnel'));
      expect(describeShelfError(err), contains('1033'));
    });

    test('names a socket timeout', () {
      const err = 'ClientException with SocketException: HTTP connection timed out after 10s';
      expect(describeShelfError(err), 'Server unreachable — connection timed out');
    });

    test('names an expired sign-in', () {
      expect(describeShelfError('Status code: 401'), contains('Sign-in expired'));
      expect(describeShelfError('Status code: 403'), contains('Sign-in expired'));
    });

    test('falls back to the HTTP status', () {
      expect(describeShelfError('Status code: 502'), 'Server error — HTTP 502');
    });

    test('returns empty for an unrecognised error', () {
      expect(describeShelfError('weird failure'), '');
      expect(describeShelfError(null), '');
    });
  });
}
