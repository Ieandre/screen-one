import 'package:screen_one_core/screen_one_core.dart';

/// The Firebase project of the accounts (DECISIONS.md, point 9).
const accountProject = 'screen-one';

/// The public key of [accountProject]: it names the project and opens
/// nothing. Who may read what is in `firebase/firestore.rules`.
const accountApiKey = 'AIzaSyDre-sfsOj5kTL5n4yfpP9r9EL50OY0914';

/// Where the phone signs in for the device that shows [pairing], in the
/// language [language].
///
/// What names the device and opens what the phone leaves it is in the
/// fragment, that no server receives.
Uri accountPairingLink(
  AccountPairing pairing, {
  required String language,
  required bool create,
}) => _page.replace(
  queryParameters: {'lang': language, if (create) 'new': ''},
  fragment: 'tv=${pairing.id}.${pairing.key}',
);

/// « Mon compte » on the website, in the language [language].
Uri accountPageLink(String language) =>
    _page.replace(queryParameters: {'lang': language});

/// The same page, as it is typed on a phone.
const accountPageAddress = 'ieandre.github.io/screen-one/account';

final Uri _page = Uri.https('ieandre.github.io', '/screen-one/account/');
