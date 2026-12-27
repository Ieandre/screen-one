/// The addresses of the screens outside the menu.
library;

import 'package:screen_one/device/computer.dart';
import 'package:screen_one_core/screen_one_core.dart';

/// While the app reads what it keeps, before its first screen.
const openingPath = '/';

/// « Bienvenue », the first screen until a subscription is added.
const welcomePath = '/welcome';

/// « Ajoutez votre abonnement », where the phone sends a subscription.
const addSubscriptionPath = '/add-subscription';

/// « Saisir à la télécommande ». It may be given an entry to edit, as the
/// `extra` of the route.
const remoteEntryPath = '/type-subscription';

/// Where a subscription is added from: the QR code for a phone on a TV, the
/// entry on a computer, that has a keyboard.
String get newSubscriptionPath =>
    onComputer ? remoteEntryPath : addSubscriptionPath;

/// « Vérification », where what was received is checked with the provider.
/// It is given the entry to check, as the `extra` of the route.
const checkPath = '/check';

/// « Vérification » of what was typed with the remote: Back goes back to
/// it.
const typedCheckPath = '$checkPath?$checkFrom=$checkFromRemote';

/// The import of the catalog of the subscription just kept.
const importPath = '/import';

/// The Screen One account: signing in, or creating one. See
/// [accountLocation].
const accountEntryPath = '/account';

/// Changing the password of the account, on a computer.
const accountPasswordPath = '/account/password';

/// Deleting the account, on a computer.
const accountDeletePath = '/account/delete';

/// Where a screen of the account was opened from: where it goes next.
enum AccountFrom {
  /// « Bienvenue »: the import of what the account brings.
  welcome,

  /// The end of the first launch: « Bonne séance ».
  setup,

  /// Paramètres › Compte: back to them.
  settings,

  /// The opening of the app, once the account closed on this device: the
  /// first screen of the app.
  closed,
}

/// The parameter of [accountEntryPath] that names the [AccountFrom].
const accountFrom = 'from';

/// The parameter of [accountEntryPath] there to create an account.
const accountNew = 'new';

/// Where the account is entered [from] a screen, to [create] one or not.
String accountLocation(AccountFrom from, {bool create = false}) => Uri(
  path: accountEntryPath,
  queryParameters: {accountFrom: from.name, if (create) accountNew: ''},
).toString();

/// « Dernière étape », before the first sorting.
const lastStepPath = '/last-step';

/// The first sorting: what the sorting did.
const sortedPath = '/first-sorting';

/// The first sorting: the countries to show.
const countriesPath = '/first-sorting/countries';

/// The first sorting: « Mes chaînes ».
const myChannelsPath = '/first-sorting/channels';

/// The end of the first sorting: « Bonne séance ».
const goodShowPath = '/first-sorting/good-show';

/// The profiles, at the first launch: « Un profil par personne ».
const profilesPath = '/profiles';

/// « Gérer les profils »: the profiles, the contents for adults and the
/// parental code.
const manageProfilesPath = '/profiles/manage';

/// The editor of a profile: a new one, or the one named by [profileId].
const profileEditorPath = '/profiles/edit';

/// The parameter of [profileEditorPath] that names the profile to edit.
const profileId = 'id';

/// Where the profile [id] is edited; without [id], where one is made.
String profileEditorLocation([ProfileId? id]) => Uri(
  path: profileEditorPath,
  queryParameters: {profileId: ?id?.value},
).toString();

/// « Qui regarde ? », where the profile watching is chosen.
const whoIsWatchingPath = '/who-is-watching';

/// A live channel, on the whole screen.
const watchPath = '/watch';

/// The subscription stopped, at the opening (`ErreurExpire.dc.html`).
const accountPath = '/subscription-stopped';

/// A movie or an episode, on the whole screen: the player plays what the
/// page that opens it set (`PlayerQueue`).
const playerPath = '/play';

/// The page of a movie or of a series.
const titlePath = '/title';

/// The parameter of [titlePath] that says whether it is a movie or a
/// series: the name of its [CatalogKind].
const titleKind = 'kind';

/// The parameter of [titlePath] that names the work.
const titleWork = 'work';

/// Where the page of the work [work] of the kind [kind] is.
String titleLocation(CatalogKind kind, WorkKey work) => Uri(
  path: titlePath,
  queryParameters: {titleKind: kind.name, titleWork: work.value},
).toString();

/// Under the path of the page Films or Séries, the grid of a genre: its
/// last segment is the name of its [Genre].
const genreSegment = 'genre';

/// The parameter of the grid of a genre that names it.
const genreName = 'genre';

/// Where the grid of [genre] of the page of the menu at [pagePath] is.
String genreLocation(String pagePath, Genre genre) =>
    '$pagePath/$genreSegment/${genre.name}';

/// The parameter of [watchPath] that names the list zapped through.
const watchList = 'list';

/// The parameter of [watchPath] that names the channel to watch.
const watchChannel = 'channel';

/// Where to watch the channel whose key is [channel] of the list [list];
/// without [channel], the one last watched.
String watchLocation({required String list, String? channel}) => Uri(
  path: watchPath,
  queryParameters: {watchList: list, watchChannel: ?channel},
).toString();

/// The parameter of [checkPath] that says where the entry comes from.
const checkFrom = 'from';

/// [checkFrom] for an entry typed with the remote.
const checkFromRemote = 'remote';

/// Typing a setting with the remote: an address, a key (Paramètres). It is
/// given what to type, as the `extra` of the route, and gives back what
/// was typed.
const settingsEntryPath = '/settings-entry';

/// « Logiciels utilisés », and their licenses (Paramètres › À propos).
const licensesPath = '/software';

/// [countriesPath] and [myChannelsPath] opened from the settings: they
/// keep the choices and go back to them.
const fromSettings = '?from=settings';
