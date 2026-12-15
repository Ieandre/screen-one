import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/update/data/app_release.dart';

/// A release as the API of GitHub describes it, invented for the tests.
Map<String, Object?> _release({
  String tag = 'v0.2.0',
  bool draft = false,
  bool prerelease = false,
  List<Object?>? assets,
}) => {
  'tag_name': tag,
  'name': 'Screen One ${tag.substring(1)}',
  'draft': draft,
  'prerelease': prerelease,
  'body': 'Notes',
  'assets':
      assets ??
      [
        {
          'name': 'screen-one.apk',
          'size': 46107784,
          'digest': 'sha256:${'AB' * 32}',
          'browser_download_url': 'https://github.com/example/screen-one/releases/download/v0.2.0/screen-one.apk',
        },
      ],
};

void main() {
  group('versionParts', () {
    test('reads a version number', () {
      expect(versionParts('0.1.12'), [0, 1, 12]);
    });

    test('is null for anything else', () {
      for (final other in ['0.1', 'v0.1.1', '0.1.1-beta', '0.1.1+2', '']) {
        expect(versionParts(other), isNull, reason: other);
      }
    });
  });

  group('isNewerVersion', () {
    test('compares the parts in order, as numbers', () {
      expect(isNewerVersion('0.1.2', '0.1.1'), isTrue);
      expect(isNewerVersion('0.1.10', '0.1.9'), isTrue);
      expect(isNewerVersion('0.2.0', '0.1.9'), isTrue);
      expect(isNewerVersion('1.0.0', '0.9.9'), isTrue);
    });

    test('is false for the same version, or an older one', () {
      expect(isNewerVersion('0.1.1', '0.1.1'), isFalse);
      expect(isNewerVersion('0.1.0', '0.1.1'), isFalse);
      expect(isNewerVersion('0.0.9', '0.1.0'), isFalse);
    });

    test('is false when either is not a version number', () {
      expect(isNewerVersion('next', '0.1.1'), isFalse);
      expect(isNewerVersion('0.1.2', 'dev'), isFalse);
    });
  });

  group('releaseFromGitHub', () {
    test('reads the version, its APK, its size and its SHA-256', () {
      final release = releaseFromGitHub(_release());

      expect(release?.version, '0.2.0');
      expect(
        release?.apk,
        Uri.parse(
          'https://github.com/example/screen-one/releases/download/v0.2.0/screen-one.apk',
        ),
      );
      expect(release?.size, 46107784);
      expect(release?.sha256, 'ab' * 32, reason: 'in lowercase');
    });

    test('finds the APK among the other files', () {
      final release = releaseFromGitHub(
        _release(
          assets: [
            {
              'name': 'libmpv.7z',
              'size': 10,
              'browser_download_url': 'https://example.org/libmpv.7z',
            },
            {
              'name': 'screen-one.apk',
              'size': 20,
              'browser_download_url': 'https://example.org/screen-one.apk',
            },
          ],
        ),
      );

      expect(release?.apk, Uri.parse('https://example.org/screen-one.apk'));
      expect(release?.size, 20);
      expect(release?.sha256, isNull, reason: 'no digest given');
    });

    test('leaves out a digest that is not a SHA-256', () {
      for (final digest in ['md5:abc', 'sha256:xyz', 'sha256:${'a' * 63}']) {
        final release = releaseFromGitHub(
          _release(
            assets: [
              {
                'name': 'screen-one.apk',
                'size': 20,
                'digest': digest,
                'browser_download_url': 'https://example.org/screen-one.apk',
              },
            ],
          ),
        );

        expect(release, isNotNull, reason: digest);
        expect(release?.sha256, isNull, reason: digest);
      }
    });

    test('is null for a draft, a pre-release or another tag', () {
      expect(releaseFromGitHub(_release(draft: true)), isNull);
      expect(releaseFromGitHub(_release(prerelease: true)), isNull);
      expect(releaseFromGitHub(_release(tag: 'libmpv-20261209')), isNull);
      expect(releaseFromGitHub(_release(tag: 'v0.2')), isNull);
    });

    test('is null without the APK, or with one not served over HTTPS', () {
      expect(releaseFromGitHub(_release(assets: [])), isNull);
      expect(
        releaseFromGitHub(
          _release(
            assets: [
              {
                'name': 'screen-one.apk',
                'size': 20,
                'browser_download_url': 'http://example.org/screen-one.apk',
              },
            ],
          ),
        ),
        isNull,
      );
      expect(
        releaseFromGitHub(
          _release(
            assets: [
              {
                'name': 'screen-one.apk',
                'size': 0,
                'browser_download_url': 'https://example.org/screen-one.apk',
              },
            ],
          ),
        ),
        isNull,
        reason: 'an empty file',
      );
    });

    test('is null for what is not a release', () {
      expect(releaseFromGitHub(null), isNull);
      expect(releaseFromGitHub('Not Found'), isNull);
      expect(releaseFromGitHub({'message': 'Not Found'}), isNull);
    });
  });

  test('the website opens in the language of the app', () {
    expect(
      websiteLink('fr'),
      Uri.parse('https://ieandre.github.io/screen-one/?lang=fr'),
    );
  });
}
