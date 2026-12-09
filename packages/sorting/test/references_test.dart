import 'package:screen_one_sorting/screen_one_sorting.dart';
import 'package:test/test.dart';

void main() {
  group('ReferenceChannel.fromJson', () {
    test('reads a channel of iptv-org', () {
      final channel = ReferenceChannel.fromJson({
        'id': 'BBCOne.uk',
        'name': 'BBC One',
        'alt_names': ['BBC 1', 42],
        'country': 'UK',
        'categories': ['general'],
      })!;
      expect(channel.id, 'BBCOne.uk');
      expect(channel.name, 'BBC One');
      expect(channel.otherNames, ['BBC 1']);
      expect(channel.country, 'UK');
      expect(channel.categories, ['general']);
    });

    test('tolerates missing details', () {
      final channel = ReferenceChannel.fromJson({
        'id': 'Zouk.fr',
        'name': 'Zouk',
        'alt_names': null,
        'country': 7,
      })!;
      expect(channel.otherNames, isEmpty);
      expect(channel.country, null);
      expect(channel.categories, isEmpty);
    });

    test('skips what is not a channel', () {
      expect(ReferenceChannel.fromJson({'id': 'NoName.fr'}), null);
      expect(ReferenceChannel.fromJson({'name': 'No identifier'}), null);
      expect(ReferenceChannel.fromJson('BBC One'), null);
    });
  });

  group('ReferenceChannels.find', () {
    const bbcOne = ReferenceChannel(
      id: 'BBCOne.uk',
      name: 'BBC One',
      otherNames: ['BBC 1'],
      country: 'UK',
    );
    const sunTv = ReferenceChannel(id: 'SunTV.in', name: 'Sun TV');
    final references = ReferenceChannels([bbcOne, sunTv]);

    test('finds a channel by guide identifier when the names start alike', () {
      expect(references.find('SUN TV HD', 'IN', ['suntv.in']), sunTv);
      expect(references.find('MOON TV', 'IN', ['suntv.in']), null);
    });

    test('finds a channel by name in the same country', () {
      expect(references.find('BBC 1', 'GB', ['bbcone.uk']), bbcOne);
      expect(references.find('BBC ONE', 'GB', const []), bbcOne);
      expect(references.find('BBC ONE', 'US', const []), null);
      expect(references.find('SUN TV', 'IN', const []), null);
    });

    test('finds nothing without references', () {
      expect(ReferenceChannels.none.find('BBC One', 'GB', const []), null);
    });
  });
}
