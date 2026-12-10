/// The addresses of the screens outside the menu.
library;

/// While the app reads what it keeps, before its first screen.
const openingPath = '/';

/// « Bienvenue », the first screen until a subscription is added.
const welcomePath = '/welcome';

/// « Ajoutez votre abonnement », where the phone sends a subscription.
const addSubscriptionPath = '/add-subscription';

/// « Vérification », where what was typed is checked with the provider. It
/// is given the entry to check, as the `extra` of the route.
const checkPath = '/check';
