import 'dart:math';

import 'package:screen_one_core/screen_one_core.dart';
import 'package:test/test.dart';

void main() {
  final now = DateTime.utc(2026, 12, 13);

  Profile profile(String id, String name, {int color = 0}) => Profile(
    id: ProfileId(id),
    name: name,
    color: color,
    createdAt: now,
    modifiedAt: now,
  );

  group('KidLimit', () {
    test('says the oldest rating shown, and whether it is a child', () {
      expect(KidLimit.none.maxAge, isNull);
      expect(KidLimit.none.isKid, isFalse);
      expect(KidLimit.upTo10.maxAge, 10);
      expect(KidLimit.upTo12.maxAge, 12);
      expect(KidLimit.upTo12.isKid, isTrue);
    });

    test('keeps its order: it is stored by its index', () {
      expect(KidLimit.values, [
        KidLimit.none,
        KidLimit.upTo10,
        KidLimit.upTo12,
      ]);
    });
  });

  group('Profile', () {
    test('is no child, and was never chosen, unless told', () {
      final camille = profile('a', 'Camille');

      expect(camille.kid, KidLimit.none);
      expect(camille.chosenAt, isNull);
      expect(camille, profile('a', 'Camille'));
      expect(camille.copyWith(kid: KidLimit.upTo10).kid.isKid, isTrue);
    });
  });

  group('newProfileId', () {
    test('is 16 random bytes, in hexadecimal', () {
      final id = newProfileId(Random(1));

      expect(id.value, matches(RegExp(r'^[0-9a-f]{32}$')));
      expect(newProfileId(Random(1)), id);
      expect(newProfileId(), isNot(newProfileId()));
    });
  });

  group('profileNameOf', () {
    test('puts a capital at the start, and after a space or a hyphen', () {
      expect(profileNameOf('camille'), 'Camille');
      expect(profileNameOf('jean-paul'), 'Jean-Paul');
      expect(profileNameOf('le salon'), 'Le Salon');
      expect(profileNameOf('élodie'), 'Élodie');
      expect(profileNameOf(''), '');
    });

    test('keeps the capitals typed', () {
      expect(profileNameOf('McLean'), 'McLean');
    });
  });

  group('profileNameProblem', () {
    final profiles = [profile('a', 'Camille'), profile('b', 'Léo')];

    test('refuses a name of spaces', () {
      expect(profileNameProblem('  ', profiles), ProfileNameProblem.empty);
    });

    test('refuses more than 14 characters', () {
      expect(profileNameProblem('A' * 14, profiles), isNull);
      expect(
        profileNameProblem('A' * 15, profiles),
        ProfileNameProblem.tooLong,
      );
    });

    test('refuses the name of another profile, whatever the case', () {
      expect(profileNameProblem('camille', profiles), ProfileNameProblem.taken);
      expect(profileNameProblem(' LÉO ', profiles), ProfileNameProblem.taken);
    });

    test('lets a profile keep its own name', () {
      expect(
        profileNameProblem('Camille', profiles, id: const ProfileId('a')),
        isNull,
      );
    });
  });

  group('newProfileColor', () {
    test('is the first color no profile has', () {
      expect(newProfileColor(const []), 0);
      expect(
        newProfileColor([profile('a', 'A'), profile('b', 'B', color: 2)]),
        1,
      );
    });

    test('is the first when every color is taken', () {
      expect(
        newProfileColor([
          for (var color = 0; color < profileColorCount; color++)
            profile('$color', '$color', color: color),
        ]),
        0,
      );
    });
  });

  group('minimumAge', () {
    test('reads the age a rating says', () {
      expect(minimumAge('12', 'FR'), 12);
      expect(minimumAge('-16', 'FR'), 16);
      expect(minimumAge('16+', 'DE'), 16);
      expect(minimumAge('PG-13', 'US'), 13);
      expect(minimumAge('TV-14', 'US'), 14);
      expect(minimumAge('TV-Y7', 'US'), 7);
      expect(minimumAge('12A', 'GB'), 12);
      expect(minimumAge('0', 'DE'), 0);
    });

    test('reads the ratings without an age', () {
      expect(minimumAge('U', 'FR'), 0);
      expect(minimumAge('tp', 'FR'), 0);
      expect(minimumAge('G', 'US'), 0);
      expect(minimumAge('PG', 'GB'), 8);
      expect(minimumAge('R', 'US'), 17);
      expect(minimumAge('TV-MA', 'US'), 17);
    });

    test('reads the ratings each country uses its own way', () {
      expect(minimumAge('A', 'ES'), 0);
      expect(minimumAge('A', 'IN'), 18);
      expect(minimumAge('M', 'au'), 15);
      expect(minimumAge('T', 'IT'), 0);
    });

    test('says nothing when the rating says no age', () {
      expect(minimumAge('', 'FR'), isNull);
      expect(minimumAge('NR', 'US'), isNull);
      expect(minimumAge('A', 'FR'), isNull);
    });
  });

  group('AgeLimit', () {
    test('is equal to a limit with the same values', () {
      expect(
        const AgeLimit(maxAge: 10, country: 'FR'),
        const AgeLimit(maxAge: 10, country: 'FR'),
      );
    });
  });
}
