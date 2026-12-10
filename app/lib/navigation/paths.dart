/// The addresses of the screens outside the menu.
library;

/// While the app reads what it keeps, before its first screen.
const openingPath = '/';

/// « Bienvenue », the first screen until a subscription is added.
const welcomePath = '/welcome';

/// « Ajoutez votre abonnement », where the phone sends a subscription.
const addSubscriptionPath = '/add-subscription';

/// « Saisir à la télécommande ». It may be given an entry to edit, as the
/// `extra` of the route.
const remoteEntryPath = '/type-subscription';

/// « Vérification », where what was received is checked with the provider.
/// It is given the entry to check, as the `extra` of the route.
const checkPath = '/check';

/// « Vérification » of what was typed with the remote: Back goes back to
/// it.
const typedCheckPath = '$checkPath?$checkFrom=$checkFromRemote';

/// The import of the catalog of the subscription just kept.
const importPath = '/import';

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

/// A live channel, on the whole screen.
const watchPath = '/watch';

/// The subscription stopped, at the opening (`ErreurExpire.dc.html`).
const accountPath = '/subscription-stopped';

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
