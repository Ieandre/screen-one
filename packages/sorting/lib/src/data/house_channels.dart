import 'package:screen_one_core/screen_one_core.dart';

/// A main channel of a country, as the house dictionary knows it.
final class HouseChannel {
  /// Creates an entry of the dictionary.
  const new(this.country, this.genre, this.name, {this.number});

  /// The country, as the sorting writes it.
  final String country;

  /// Its genre: the dictionary is the surest source of it.
  final ChannelGenre genre;

  /// Its official name, as the screens show it.
  final String name;

  /// Its number in its country, if any: on the TNT in France, in the
  /// official numbering where the country has one (Freeview in the United
  /// Kingdom…), else in the usual order, the first public channel first.
  final int? number;
}

/// The house dictionary: the main channels of the countries that the
/// sorting knows best, with their official name, genre and number.
///
/// It comes before the provider's categories to set the genre. A later
/// entry replaces an earlier one with the same country and name key. It
/// is the one of the prototype, `outils/rangement/dictionnaire.txt`, entry
/// for entry: a test checks it.
const houseChannels = <HouseChannel>[
  // FR, general.
  HouseChannel('FR', ChannelGenre.general, 'TF1', number: 1),
  HouseChannel('FR', ChannelGenre.general, 'France 2', number: 2),
  HouseChannel('FR', ChannelGenre.general, 'France 3', number: 3),
  HouseChannel('FR', ChannelGenre.general, 'France 4', number: 4),
  HouseChannel('FR', ChannelGenre.general, 'France 5', number: 5),
  HouseChannel('FR', ChannelGenre.general, 'M6', number: 6),
  HouseChannel('FR', ChannelGenre.general, 'Arte', number: 7),
  HouseChannel('FR', ChannelGenre.general, 'W9', number: 9),
  HouseChannel('FR', ChannelGenre.general, 'TMC', number: 10),
  HouseChannel('FR', ChannelGenre.general, 'TFX', number: 11),
  HouseChannel('FR', ChannelGenre.general, 'T18', number: 18),
  HouseChannel('FR', ChannelGenre.general, 'Novo19', number: 19),
  HouseChannel('FR', ChannelGenre.general, '6ter', number: 22),
  HouseChannel('FR', ChannelGenre.general, 'RMC Story', number: 23),
  HouseChannel('FR', ChannelGenre.general, 'Canal+'),

  // FR, news.
  HouseChannel('FR', ChannelGenre.news, 'BFMTV', number: 13),
  HouseChannel('FR', ChannelGenre.news, 'CNews', number: 14),
  HouseChannel('FR', ChannelGenre.news, 'LCI', number: 15),
  HouseChannel('FR', ChannelGenre.news, 'franceinfo', number: 16),
  HouseChannel('FR', ChannelGenre.news, 'LCP', number: 8),
  HouseChannel('FR', ChannelGenre.news, 'Public Sénat'),
  HouseChannel('FR', ChannelGenre.news, 'France 24'),
  HouseChannel('FR', ChannelGenre.news, 'Euronews'),
  HouseChannel('FR', ChannelGenre.news, 'TV5Monde'),
  HouseChannel('FR', ChannelGenre.news, 'BFM Business'),
  HouseChannel('FR', ChannelGenre.news, 'i24NEWS'),
  HouseChannel('FR', ChannelGenre.news, 'CNN International'),
  HouseChannel('FR', ChannelGenre.news, 'BBC News'),
  HouseChannel('FR', ChannelGenre.news, 'Al Jazeera English'),
  HouseChannel('FR', ChannelGenre.news, 'Sky News'),

  // FR, sports.
  HouseChannel('FR', ChannelGenre.sports, 'L’Équipe', number: 21),
  HouseChannel('FR', ChannelGenre.sports, 'beIN SPORTS 1'),
  HouseChannel('FR', ChannelGenre.sports, 'beIN SPORTS 2'),
  HouseChannel('FR', ChannelGenre.sports, 'beIN SPORTS 3'),
  HouseChannel('FR', ChannelGenre.sports, 'Canal+ Sport'),
  HouseChannel('FR', ChannelGenre.sports, 'Canal+ Sport 360'),
  HouseChannel('FR', ChannelGenre.sports, 'Canal+ Foot'),
  HouseChannel('FR', ChannelGenre.sports, 'RMC Sport 1'),
  HouseChannel('FR', ChannelGenre.sports, 'RMC Sport 2'),
  HouseChannel('FR', ChannelGenre.sports, 'RMC Sport 3'),
  HouseChannel('FR', ChannelGenre.sports, 'RMC Sport 4'),
  HouseChannel('FR', ChannelGenre.sports, 'Eurosport 1'),
  HouseChannel('FR', ChannelGenre.sports, 'Eurosport 2'),
  HouseChannel('FR', ChannelGenre.sports, 'Ligue 1+'),
  HouseChannel('FR', ChannelGenre.sports, 'Ligue 1+ 2'),
  HouseChannel('FR', ChannelGenre.sports, 'Ligue 1+ 3'),
  HouseChannel('FR', ChannelGenre.sports, 'DAZN 1'),
  HouseChannel('FR', ChannelGenre.sports, 'DAZN 2'),
  HouseChannel('FR', ChannelGenre.sports, 'Infosport+'),
  HouseChannel('FR', ChannelGenre.sports, 'Equidia'),
  HouseChannel('FR', ChannelGenre.sports, 'Golf+'),
  HouseChannel('FR', ChannelGenre.sports, 'Automoto la chaîne'),
  HouseChannel('FR', ChannelGenre.sports, 'Sport en France'),
  HouseChannel('FR', ChannelGenre.sports, 'OM TV'),

  // FR, movies.
  HouseChannel('FR', ChannelGenre.movies, 'Ciné+ Premier'),
  HouseChannel('FR', ChannelGenre.movies, 'Ciné+ Frisson'),
  HouseChannel('FR', ChannelGenre.movies, 'Ciné+ Émotion'),
  HouseChannel('FR', ChannelGenre.movies, 'Ciné+ Famiz'),
  HouseChannel('FR', ChannelGenre.movies, 'Ciné+ Classic'),
  HouseChannel('FR', ChannelGenre.movies, 'Ciné+ Festival'),
  HouseChannel('FR', ChannelGenre.movies, 'Ciné+ OCS'),
  HouseChannel('FR', ChannelGenre.movies, 'OCS Max'),
  HouseChannel('FR', ChannelGenre.movies, 'OCS Choc'),
  HouseChannel('FR', ChannelGenre.movies, 'OCS City'),
  HouseChannel('FR', ChannelGenre.movies, 'OCS Géants'),
  HouseChannel('FR', ChannelGenre.movies, 'Canal+ Cinéma(s)'),
  HouseChannel('FR', ChannelGenre.movies, 'Canal+ Grand Écran'),
  HouseChannel('FR', ChannelGenre.movies, 'Canal+ Box Office'),
  HouseChannel('FR', ChannelGenre.movies, 'TCM Cinéma'),
  HouseChannel('FR', ChannelGenre.movies, 'Paramount Channel'),
  HouseChannel('FR', ChannelGenre.movies, 'Action'),

  // FR, series.
  HouseChannel('FR', ChannelGenre.series, 'Série Club'),
  HouseChannel('FR', ChannelGenre.series, 'TF1 Séries Films', number: 20),
  HouseChannel('FR', ChannelGenre.series, '13e Rue'),
  HouseChannel('FR', ChannelGenre.series, 'Syfy'),
  HouseChannel('FR', ChannelGenre.series, 'Warner TV'),
  HouseChannel('FR', ChannelGenre.series, 'Paramount Network'),
  HouseChannel('FR', ChannelGenre.series, 'Polar+'),
  HouseChannel('FR', ChannelGenre.series, 'Canal+ Séries'),
  HouseChannel('FR', ChannelGenre.series, 'RTL9'),
  HouseChannel('FR', ChannelGenre.series, 'AB1'),
  HouseChannel('FR', ChannelGenre.series, 'Novelas TV'),

  // FR, kids.
  HouseChannel('FR', ChannelGenre.kids, 'Gulli', number: 12),
  HouseChannel('FR', ChannelGenre.kids, 'Canal J'),
  HouseChannel('FR', ChannelGenre.kids, 'TiJi'),
  HouseChannel('FR', ChannelGenre.kids, 'Disney Channel'),
  HouseChannel('FR', ChannelGenre.kids, 'Disney Junior'),
  HouseChannel('FR', ChannelGenre.kids, 'Nickelodeon'),
  HouseChannel('FR', ChannelGenre.kids, 'Nickelodeon Junior'),
  HouseChannel('FR', ChannelGenre.kids, 'Nickelodeon Teen'),
  HouseChannel('FR', ChannelGenre.kids, 'Cartoon Network'),
  HouseChannel('FR', ChannelGenre.kids, 'Boomerang'),
  HouseChannel('FR', ChannelGenre.kids, 'Cartoonito'),
  HouseChannel('FR', ChannelGenre.kids, 'Boing'),
  HouseChannel('FR', ChannelGenre.kids, 'Piwi+'),
  HouseChannel('FR', ChannelGenre.kids, 'Télétoon+'),
  HouseChannel('FR', ChannelGenre.kids, 'Canal+ Kids'),
  HouseChannel('FR', ChannelGenre.kids, 'Mangas'),
  HouseChannel('FR', ChannelGenre.kids, 'J-One'),

  // FR, documentaries.
  HouseChannel('FR', ChannelGenre.documentaries, 'RMC Découverte', number: 24),
  HouseChannel('FR', ChannelGenre.documentaries, 'Planète+'),
  HouseChannel('FR', ChannelGenre.documentaries, 'Planète+ Crime'),
  HouseChannel('FR', ChannelGenre.documentaries, 'Planète+ Aventure'),
  HouseChannel('FR', ChannelGenre.documentaries, 'National Geographic'),
  HouseChannel('FR', ChannelGenre.documentaries, 'Nat Geo Wild'),
  HouseChannel('FR', ChannelGenre.documentaries, 'Discovery Channel'),
  HouseChannel('FR', ChannelGenre.documentaries, 'Investigation Discovery'),
  HouseChannel('FR', ChannelGenre.documentaries, 'Ushuaïa TV'),
  HouseChannel('FR', ChannelGenre.documentaries, 'Histoire TV'),
  HouseChannel('FR', ChannelGenre.documentaries, 'Toute l’Histoire'),
  HouseChannel('FR', ChannelGenre.documentaries, 'Science & Vie TV'),
  HouseChannel('FR', ChannelGenre.documentaries, 'Animaux'),
  HouseChannel('FR', ChannelGenre.documentaries, 'Seasons'),
  HouseChannel('FR', ChannelGenre.documentaries, 'Chasse & Pêche'),
  HouseChannel('FR', ChannelGenre.documentaries, 'Trek'),
  HouseChannel('FR', ChannelGenre.documentaries, 'Voyage'),
  HouseChannel('FR', ChannelGenre.documentaries, 'Museum TV'),
  HouseChannel('FR', ChannelGenre.documentaries, 'Crime District'),
  HouseChannel('FR', ChannelGenre.documentaries, 'Canal+ Docs'),

  // FR, music.
  HouseChannel('FR', ChannelGenre.music, 'CStar', number: 17),
  HouseChannel('FR', ChannelGenre.music, 'M6 Music'),
  HouseChannel('FR', ChannelGenre.music, 'MTV'),
  HouseChannel('FR', ChannelGenre.music, 'MTV Hits'),
  HouseChannel('FR', ChannelGenre.music, 'MCM'),
  HouseChannel('FR', ChannelGenre.music, 'Mezzo'),
  HouseChannel('FR', ChannelGenre.music, 'Mezzo Live'),
  HouseChannel('FR', ChannelGenre.music, 'Trace Urban'),
  HouseChannel('FR', ChannelGenre.music, 'Trace Caribbean'),
  HouseChannel('FR', ChannelGenre.music, 'Melody'),
  HouseChannel('FR', ChannelGenre.music, 'NRJ Hits'),
  HouseChannel('FR', ChannelGenre.music, 'RFM TV'),

  // FR, entertainment.
  HouseChannel('FR', ChannelGenre.entertainment, 'RMC Life', number: 25),
  HouseChannel('FR', ChannelGenre.entertainment, 'Paris Première'),
  HouseChannel('FR', ChannelGenre.entertainment, 'Comédie+'),
  HouseChannel('FR', ChannelGenre.entertainment, 'Téva'),
  HouseChannel('FR', ChannelGenre.entertainment, 'E!'),
  HouseChannel('FR', ChannelGenre.entertainment, 'Game One'),
  HouseChannel('FR', ChannelGenre.entertainment, 'Elle Girl'),
  HouseChannel('FR', ChannelGenre.entertainment, 'Gong'),

  // FR, regional.
  HouseChannel('FR', ChannelGenre.regional, 'France 3 Alpes'),
  HouseChannel('FR', ChannelGenre.regional, 'France 3 Alsace'),
  HouseChannel('FR', ChannelGenre.regional, 'France 3 Aquitaine'),
  HouseChannel('FR', ChannelGenre.regional, 'France 3 Auvergne'),
  HouseChannel('FR', ChannelGenre.regional, 'France 3 Basse-Normandie'),
  HouseChannel('FR', ChannelGenre.regional, 'France 3 Bourgogne'),
  HouseChannel('FR', ChannelGenre.regional, 'France 3 Bretagne'),
  HouseChannel('FR', ChannelGenre.regional, 'France 3 Centre-Val de Loire'),
  HouseChannel('FR', ChannelGenre.regional, 'France 3 Champagne-Ardenne'),
  HouseChannel('FR', ChannelGenre.regional, 'France 3 Corse ViaStella'),
  HouseChannel('FR', ChannelGenre.regional, 'France 3 Côte d’Azur'),
  HouseChannel('FR', ChannelGenre.regional, 'France 3 Franche-Comté'),
  HouseChannel('FR', ChannelGenre.regional, 'France 3 Haute-Normandie'),
  HouseChannel('FR', ChannelGenre.regional, 'France 3 Languedoc-Roussillon'),
  HouseChannel('FR', ChannelGenre.regional, 'France 3 Limousin'),
  HouseChannel('FR', ChannelGenre.regional, 'France 3 Lorraine'),
  HouseChannel('FR', ChannelGenre.regional, 'France 3 Midi-Pyrénées'),
  HouseChannel('FR', ChannelGenre.regional, 'France 3 Nord-Pas-de-Calais'),
  HouseChannel('FR', ChannelGenre.regional, 'France 3 Paris Île-de-France'),
  HouseChannel('FR', ChannelGenre.regional, 'France 3 Pays de la Loire'),
  HouseChannel('FR', ChannelGenre.regional, 'France 3 Picardie'),
  HouseChannel('FR', ChannelGenre.regional, 'France 3 Poitou-Charentes'),
  HouseChannel('FR', ChannelGenre.regional, 'France 3 Provence-Alpes'),
  HouseChannel('FR', ChannelGenre.regional, 'France 3 Rhône-Alpes'),
  HouseChannel('FR', ChannelGenre.regional, 'BFM Paris'),
  HouseChannel('FR', ChannelGenre.regional, 'BFM Lyon'),
  HouseChannel('FR', ChannelGenre.regional, 'BFM Marseille Provence'),
  HouseChannel('FR', ChannelGenre.regional, 'BFM Toulon Var'),
  HouseChannel('FR', ChannelGenre.regional, 'BFM Nice Côte d’Azur'),
  HouseChannel('FR', ChannelGenre.regional, 'BFM Grand Lille'),
  HouseChannel('FR', ChannelGenre.regional, 'BFM Grand Littoral'),
  HouseChannel('FR', ChannelGenre.regional, 'BFM Alsace'),
  HouseChannel('FR', ChannelGenre.regional, 'BFM DICI Haute-Provence'),
  HouseChannel('FR', ChannelGenre.regional, 'Guadeloupe La 1ère'),
  HouseChannel('FR', ChannelGenre.regional, 'Martinique La 1ère'),
  HouseChannel('FR', ChannelGenre.regional, 'Guyane La 1ère'),
  HouseChannel('FR', ChannelGenre.regional, 'Réunion La 1ère'),
  HouseChannel('FR', ChannelGenre.regional, 'Mayotte La 1ère'),
  HouseChannel('FR', ChannelGenre.regional, 'Polynésie La 1ère'),
  HouseChannel('FR', ChannelGenre.regional, 'Nouvelle-Calédonie La 1ère'),
  HouseChannel('FR', ChannelGenre.regional, 'Saint-Pierre-et-Miquelon La 1ère'),
  HouseChannel('FR', ChannelGenre.regional, 'Wallis-et-Futuna La 1ère'),
  HouseChannel('FR', ChannelGenre.regional, 'TV7 Bordeaux'),
  HouseChannel('FR', ChannelGenre.regional, 'TéléGrenoble'),
  HouseChannel('FR', ChannelGenre.regional, 'TVR'),
  HouseChannel('FR', ChannelGenre.regional, 'Tébéo'),
  HouseChannel('FR', ChannelGenre.regional, 'Tébésud'),
  HouseChannel('FR', ChannelGenre.regional, 'Wéo'),
  HouseChannel('FR', ChannelGenre.regional, 'Vià Occitanie'),
  HouseChannel('FR', ChannelGenre.regional, '8 Mont-Blanc'),
  HouseChannel('FR', ChannelGenre.regional, 'Alsace 20'),

  // FR, nonStop.
  HouseChannel('FR', ChannelGenre.nonStop, '24/7 Friends'),
  HouseChannel('FR', ChannelGenre.nonStop, '24/7 Malcolm'),
  HouseChannel('FR', ChannelGenre.nonStop, '24/7 How I Met Your Mother'),
  HouseChannel('FR', ChannelGenre.nonStop, '24/7 The Office'),
  HouseChannel('FR', ChannelGenre.nonStop, '24/7 The Big Bang Theory'),
  HouseChannel('FR', ChannelGenre.nonStop, '24/7 Kaamelott'),
  HouseChannel('FR', ChannelGenre.nonStop, '24/7 Scrubs'),
  HouseChannel('FR', ChannelGenre.nonStop, '24/7 Columbo'),
  HouseChannel('FR', ChannelGenre.nonStop, '24/7 Dr House'),
  HouseChannel('FR', ChannelGenre.nonStop, '24/7 Les Experts'),
  HouseChannel('FR', ChannelGenre.nonStop, '24/7 NCIS'),
  HouseChannel('FR', ChannelGenre.nonStop, '24/7 Charmed'),
  HouseChannel('FR', ChannelGenre.nonStop, '24/7 Le Prince de Bel-Air'),
  HouseChannel('FR', ChannelGenre.nonStop, '24/7 Seinfeld'),
  HouseChannel('FR', ChannelGenre.nonStop, '24/7 Desperate Housewives'),
  HouseChannel('FR', ChannelGenre.nonStop, '24/7 Louis de Funès'),
  HouseChannel('FR', ChannelGenre.nonStop, '24/7 Jean-Paul Belmondo'),
  HouseChannel('FR', ChannelGenre.nonStop, '24/7 Pierre Richard'),
  HouseChannel('FR', ChannelGenre.nonStop, '24/7 Fast & Furious'),
  HouseChannel('FR', ChannelGenre.nonStop, '24/7 Harry Potter'),
  HouseChannel('FR', ChannelGenre.nonStop, '24/7 James Bond'),
  HouseChannel('FR', ChannelGenre.nonStop, '24/7 Star Wars'),
  HouseChannel('FR', ChannelGenre.nonStop, '24/7 Marvel'),
  HouseChannel('FR', ChannelGenre.nonStop, '24/7 Rocky'),
  HouseChannel('FR', ChannelGenre.nonStop, '24/7 Astérix'),
  HouseChannel('FR', ChannelGenre.nonStop, '24/7 Bob l’éponge'),
  HouseChannel('FR', ChannelGenre.nonStop, '24/7 Dragon Ball Z'),
  HouseChannel('FR', ChannelGenre.nonStop, '24/7 One Piece'),
  HouseChannel('FR', ChannelGenre.nonStop, '24/7 Naruto'),
  HouseChannel('FR', ChannelGenre.nonStop, '24/7 Pokémon'),
  HouseChannel('FR', ChannelGenre.nonStop, '24/7 Les Simpson'),
  HouseChannel('FR', ChannelGenre.nonStop, '24/7 Tom et Jerry'),
  HouseChannel('FR', ChannelGenre.nonStop, '24/7 Scooby-Doo'),
  HouseChannel('FR', ChannelGenre.nonStop, '24/7 Les Griffin'),

  // FR, other.
  HouseChannel('FR', ChannelGenre.other, 'KTO'),

  // BE, general.
  HouseChannel('BE', ChannelGenre.general, 'La Une'),
  HouseChannel('BE', ChannelGenre.general, 'Tipik'),
  HouseChannel('BE', ChannelGenre.general, 'La Trois'),
  HouseChannel('BE', ChannelGenre.general, 'RTL-TVI'),
  HouseChannel('BE', ChannelGenre.general, 'Club RTL'),
  HouseChannel('BE', ChannelGenre.general, 'Plug RTL'),
  HouseChannel('BE', ChannelGenre.general, 'AB3'),
  HouseChannel('BE', ChannelGenre.general, 'Eén'),
  HouseChannel('BE', ChannelGenre.general, 'Canvas'),
  HouseChannel('BE', ChannelGenre.general, 'VTM'),
  HouseChannel('BE', ChannelGenre.general, 'VTM 2'),
  HouseChannel('BE', ChannelGenre.general, 'VTM 3'),
  HouseChannel('BE', ChannelGenre.general, 'VTM 4'),
  HouseChannel('BE', ChannelGenre.general, 'Play4'),
  HouseChannel('BE', ChannelGenre.general, 'Play5'),
  HouseChannel('BE', ChannelGenre.general, 'Play6'),
  HouseChannel('BE', ChannelGenre.general, 'Play7'),
  HouseChannel('BE', ChannelGenre.general, 'VTM Gold'),

  // BE, news.
  HouseChannel('BE', ChannelGenre.news, 'LN24'),
  HouseChannel('BE', ChannelGenre.news, 'Kanaal Z'),

  // BE, documentaries.
  HouseChannel('BE', ChannelGenre.documentaries, 'ABXplore'),

  // BE, kids.
  HouseChannel('BE', ChannelGenre.kids, 'Ketnet'),

  // BE, sports.
  HouseChannel('BE', ChannelGenre.sports, 'Eleven Pro League 1'),
  HouseChannel('BE', ChannelGenre.sports, 'Eleven Pro League 2'),
  HouseChannel('BE', ChannelGenre.sports, 'Eleven Pro League 3'),

  // BE, regional.
  HouseChannel('BE', ChannelGenre.regional, 'BX1'),
  HouseChannel('BE', ChannelGenre.regional, 'Télé MB'),
  HouseChannel('BE', ChannelGenre.regional, 'Notélé'),
  HouseChannel('BE', ChannelGenre.regional, 'TV Lux'),
  HouseChannel('BE', ChannelGenre.regional, 'Canal Zoom'),
  HouseChannel('BE', ChannelGenre.regional, 'Matélé'),
  HouseChannel('BE', ChannelGenre.regional, 'Antenne Centre'),
  HouseChannel('BE', ChannelGenre.regional, 'RTC Télé Liège'),
  HouseChannel('BE', ChannelGenre.regional, 'Télésambre'),
  HouseChannel('BE', ChannelGenre.regional, 'TV Com'),
  HouseChannel('BE', ChannelGenre.regional, 'Vedia'),

  // CH, general.
  HouseChannel('CH', ChannelGenre.general, 'RTS 1'),
  HouseChannel('CH', ChannelGenre.general, 'RTS 2'),
  HouseChannel('CH', ChannelGenre.general, 'SRF 1'),
  HouseChannel('CH', ChannelGenre.general, 'SRF zwei'),
  HouseChannel('CH', ChannelGenre.general, 'RSI LA 1'),
  HouseChannel('CH', ChannelGenre.general, 'RSI LA 2'),
  HouseChannel('CH', ChannelGenre.general, '3+'),
  HouseChannel('CH', ChannelGenre.general, '4+'),
  HouseChannel('CH', ChannelGenre.general, '5+'),
  HouseChannel('CH', ChannelGenre.general, '6+'),
  HouseChannel('CH', ChannelGenre.general, 'TV24'),
  HouseChannel('CH', ChannelGenre.general, 'TV25'),
  HouseChannel('CH', ChannelGenre.general, 'S1'),

  // CH, news.
  HouseChannel('CH', ChannelGenre.news, 'SRF info'),

  // CH, sports.
  HouseChannel('CH', ChannelGenre.sports, 'blue Sport 1'),
  HouseChannel('CH', ChannelGenre.sports, 'blue Sport 2'),
  HouseChannel('CH', ChannelGenre.sports, 'MySports One'),

  // CH, music.
  HouseChannel('CH', ChannelGenre.music, 'TVM3'),

  // CH, regional.
  HouseChannel('CH', ChannelGenre.regional, 'Léman Bleu'),
  HouseChannel('CH', ChannelGenre.regional, 'La Télé'),
  HouseChannel('CH', ChannelGenre.regional, 'Canal 9'),
  HouseChannel('CH', ChannelGenre.regional, 'Canal Alpha'),
  HouseChannel('CH', ChannelGenre.regional, 'TeleZüri'),
  HouseChannel('CH', ChannelGenre.regional, 'TeleBärn'),
  HouseChannel('CH', ChannelGenre.regional, 'TeleBasel'),
  HouseChannel('CH', ChannelGenre.regional, 'Tele 1'),

  // QC, general.
  HouseChannel('QC', ChannelGenre.general, 'ICI Radio-Canada Télé', number: 1),
  HouseChannel('QC', ChannelGenre.general, 'TVA', number: 2),
  HouseChannel('QC', ChannelGenre.general, 'Noovo', number: 3),
  HouseChannel('QC', ChannelGenre.general, 'Télé-Québec', number: 4),
  HouseChannel('QC', ChannelGenre.general, 'Unis TV'),

  // QC, news.
  HouseChannel('QC', ChannelGenre.news, 'ICI RDI'),
  HouseChannel('QC', ChannelGenre.news, 'LCN'),

  // QC, sports.
  HouseChannel('QC', ChannelGenre.sports, 'RDS'),
  HouseChannel('QC', ChannelGenre.sports, 'RDS 2'),
  HouseChannel('QC', ChannelGenre.sports, 'RDS Info'),
  HouseChannel('QC', ChannelGenre.sports, 'TVA Sports'),
  HouseChannel('QC', ChannelGenre.sports, 'TVA Sports 2'),

  // QC, series.
  HouseChannel('QC', ChannelGenre.series, 'Séries+'),
  HouseChannel('QC', ChannelGenre.series, 'Z'),
  HouseChannel('QC', ChannelGenre.series, 'AddikTV'),
  HouseChannel('QC', ChannelGenre.series, 'Prise 2'),
  HouseChannel('QC', ChannelGenre.series, 'Elle Fictions'),

  // QC, movies.
  HouseChannel('QC', ChannelGenre.movies, 'Super Écran 1'),
  HouseChannel('QC', ChannelGenre.movies, 'Super Écran 2'),
  HouseChannel('QC', ChannelGenre.movies, 'Super Écran 3'),
  HouseChannel('QC', ChannelGenre.movies, 'Super Écran 4'),
  HouseChannel('QC', ChannelGenre.movies, 'Cinépop'),

  // QC, documentaries.
  HouseChannel('QC', ChannelGenre.documentaries, 'Historia'),
  HouseChannel('QC', ChannelGenre.documentaries, 'Canal D'),
  HouseChannel('QC', ChannelGenre.documentaries, 'ICI Explora'),
  HouseChannel('QC', ChannelGenre.documentaries, 'Investigation'),

  // QC, entertainment.
  HouseChannel('QC', ChannelGenre.entertainment, 'Canal Vie'),
  HouseChannel('QC', ChannelGenre.entertainment, 'Casa'),
  HouseChannel('QC', ChannelGenre.entertainment, 'Évasion'),
  HouseChannel('QC', ChannelGenre.entertainment, 'Moi et Cie'),
  HouseChannel('QC', ChannelGenre.entertainment, 'ICI ARTV'),
  HouseChannel('QC', ChannelGenre.entertainment, 'MAX'),

  // QC, kids.
  HouseChannel('QC', ChannelGenre.kids, 'Télétoon'),
  HouseChannel('QC', ChannelGenre.kids, 'Yoopa'),

  // GB, general.
  HouseChannel('GB', ChannelGenre.general, 'BBC One', number: 1),
  HouseChannel('GB', ChannelGenre.general, 'BBC Two', number: 2),
  HouseChannel('GB', ChannelGenre.general, 'ITV1', number: 3),
  HouseChannel('GB', ChannelGenre.general, 'Channel 4', number: 4),
  HouseChannel('GB', ChannelGenre.general, 'Channel 5', number: 5),
  HouseChannel('GB', ChannelGenre.general, 'ITV2', number: 6),
  HouseChannel('GB', ChannelGenre.general, 'BBC Four', number: 9),
  HouseChannel('GB', ChannelGenre.general, 'ITV3', number: 10),
  HouseChannel('GB', ChannelGenre.general, 'Sky Mix', number: 11),
  HouseChannel('GB', ChannelGenre.general, 'E4', number: 13),
  HouseChannel('GB', ChannelGenre.general, '5USA', number: 21),
  HouseChannel('GB', ChannelGenre.general, 'BBC Three', number: 23),
  HouseChannel('GB', ChannelGenre.general, 'ITV4', number: 26),
  HouseChannel('GB', ChannelGenre.general, 'S4C'),
  HouseChannel('GB', ChannelGenre.general, 'STV'),

  // GB, news.
  HouseChannel('GB', ChannelGenre.news, 'BBC News'),
  HouseChannel('GB', ChannelGenre.news, 'Sky News'),
  HouseChannel('GB', ChannelGenre.news, 'GB News'),
  HouseChannel('GB', ChannelGenre.news, 'BBC Parliament'),

  // GB, sports.
  HouseChannel('GB', ChannelGenre.sports, 'Sky Sports Premier League'),
  HouseChannel('GB', ChannelGenre.sports, 'Sky Sports Football'),
  HouseChannel('GB', ChannelGenre.sports, 'Sky Sports Cricket'),
  HouseChannel('GB', ChannelGenre.sports, 'Sky Sports F1'),
  HouseChannel('GB', ChannelGenre.sports, 'Sky Sports Golf'),
  HouseChannel('GB', ChannelGenre.sports, 'Sky Sports Tennis'),
  HouseChannel('GB', ChannelGenre.sports, 'Sky Sports Racing'),
  HouseChannel('GB', ChannelGenre.sports, 'Sky Sports News'),
  HouseChannel('GB', ChannelGenre.sports, 'Sky Sports Mix'),
  HouseChannel('GB', ChannelGenre.sports, 'Sky Sports Action'),
  HouseChannel('GB', ChannelGenre.sports, 'Sky Sports+'),
  HouseChannel('GB', ChannelGenre.sports, 'TNT Sports 1'),
  HouseChannel('GB', ChannelGenre.sports, 'TNT Sports 2'),
  HouseChannel('GB', ChannelGenre.sports, 'TNT Sports 3'),
  HouseChannel('GB', ChannelGenre.sports, 'TNT Sports 4'),
  HouseChannel('GB', ChannelGenre.sports, 'Premier Sports 1'),
  HouseChannel('GB', ChannelGenre.sports, 'Premier Sports 2'),
  HouseChannel('GB', ChannelGenre.sports, 'LaLiga TV'),
  HouseChannel('GB', ChannelGenre.sports, 'Racing TV'),

  // GB, movies.
  HouseChannel('GB', ChannelGenre.movies, 'Film4', number: 14),
  HouseChannel('GB', ChannelGenre.movies, 'Sky Cinema Premiere'),
  HouseChannel('GB', ChannelGenre.movies, 'Sky Cinema Hits'),
  HouseChannel('GB', ChannelGenre.movies, 'Sky Cinema Action'),
  HouseChannel('GB', ChannelGenre.movies, 'Sky Cinema Comedy'),
  HouseChannel('GB', ChannelGenre.movies, 'Sky Cinema Family'),
  HouseChannel('GB', ChannelGenre.movies, 'Sky Cinema Thriller'),
  HouseChannel('GB', ChannelGenre.movies, 'Sky Cinema Drama'),
  HouseChannel('GB', ChannelGenre.movies, 'Sky Cinema Greats'),
  HouseChannel('GB', ChannelGenre.movies, 'Sky Cinema Sci-Fi Horror'),
  HouseChannel('GB', ChannelGenre.movies, 'Talking Pictures TV'),

  // GB, series.
  HouseChannel('GB', ChannelGenre.series, 'U&Drama', number: 20),
  HouseChannel('GB', ChannelGenre.series, 'U&W', number: 25),
  HouseChannel('GB', ChannelGenre.series, 'Sky Atlantic'),
  HouseChannel('GB', ChannelGenre.series, 'Sky Showcase'),
  HouseChannel('GB', ChannelGenre.series, 'Sky Max'),
  HouseChannel('GB', ChannelGenre.series, 'Sky Witness'),
  HouseChannel('GB', ChannelGenre.series, 'Sky Comedy'),
  HouseChannel('GB', ChannelGenre.series, 'Sky Crime'),
  HouseChannel('GB', ChannelGenre.series, 'U&Alibi'),

  // GB, kids.
  HouseChannel('GB', ChannelGenre.kids, 'CBBC'),
  HouseChannel('GB', ChannelGenre.kids, 'CBeebies'),
  HouseChannel('GB', ChannelGenre.kids, 'Sky Kids'),
  HouseChannel('GB', ChannelGenre.kids, 'Cartoon Network'),
  HouseChannel('GB', ChannelGenre.kids, 'Nickelodeon'),
  HouseChannel('GB', ChannelGenre.kids, 'Nick Jr.'),

  // GB, documentaries.
  HouseChannel('GB', ChannelGenre.documentaries, 'Quest', number: 17),
  HouseChannel('GB', ChannelGenre.documentaries, 'U&Yesterday', number: 27),
  HouseChannel('GB', ChannelGenre.documentaries, 'Sky History'),
  HouseChannel('GB', ChannelGenre.documentaries, 'Sky Documentaries'),
  HouseChannel('GB', ChannelGenre.documentaries, 'Sky Nature'),
  HouseChannel('GB', ChannelGenre.documentaries, 'Discovery Channel'),
  HouseChannel('GB', ChannelGenre.documentaries, 'National Geographic'),
  HouseChannel('GB', ChannelGenre.documentaries, 'Crime & Investigation'),

  // GB, entertainment.
  HouseChannel('GB', ChannelGenre.entertainment, 'TLC', number: 12),
  HouseChannel('GB', ChannelGenre.entertainment, 'More4', number: 18),
  HouseChannel('GB', ChannelGenre.entertainment, 'U&Dave', number: 19),
  HouseChannel('GB', ChannelGenre.entertainment, 'Sky Arts'),
  HouseChannel('GB', ChannelGenre.entertainment, 'Comedy Central'),
  HouseChannel('GB', ChannelGenre.entertainment, 'U&Gold'),
  HouseChannel('GB', ChannelGenre.entertainment, 'Really'),

  // DE, general.
  HouseChannel('DE', ChannelGenre.general, 'Das Erste', number: 1),
  HouseChannel('DE', ChannelGenre.general, 'ZDF', number: 2),
  HouseChannel('DE', ChannelGenre.general, 'RTL', number: 3),
  HouseChannel('DE', ChannelGenre.general, 'SAT.1', number: 4),
  HouseChannel('DE', ChannelGenre.general, 'ProSieben', number: 5),
  HouseChannel('DE', ChannelGenre.general, 'VOX', number: 6),
  HouseChannel('DE', ChannelGenre.general, 'kabel eins', number: 7),
  HouseChannel('DE', ChannelGenre.general, 'RTLZWEI', number: 8),
  HouseChannel('DE', ChannelGenre.general, 'Nitro'),
  HouseChannel('DE', ChannelGenre.general, 'sixx'),
  HouseChannel('DE', ChannelGenre.general, 'ProSieben MAXX'),
  HouseChannel('DE', ChannelGenre.general, 'SAT.1 Gold'),
  HouseChannel('DE', ChannelGenre.general, '3sat'),
  HouseChannel('DE', ChannelGenre.general, 'ARD-alpha'),
  HouseChannel('DE', ChannelGenre.general, 'ServusTV'),
  HouseChannel('DE', ChannelGenre.general, 'RTL Super'),

  // DE, news.
  HouseChannel('DE', ChannelGenre.news, 'tagesschau24'),
  HouseChannel('DE', ChannelGenre.news, 'phoenix'),
  HouseChannel('DE', ChannelGenre.news, 'n-tv'),
  HouseChannel('DE', ChannelGenre.news, 'WELT'),

  // DE, sports.
  HouseChannel('DE', ChannelGenre.sports, 'Sky Sport Bundesliga'),
  HouseChannel('DE', ChannelGenre.sports, 'Sky Sport Premier League'),
  HouseChannel('DE', ChannelGenre.sports, 'Sky Sport F1'),
  HouseChannel('DE', ChannelGenre.sports, 'Sky Sport Mix'),
  HouseChannel('DE', ChannelGenre.sports, 'Sky Sport News'),
  HouseChannel('DE', ChannelGenre.sports, 'Sky Sport Tennis'),
  HouseChannel('DE', ChannelGenre.sports, 'Sky Sport Golf'),
  HouseChannel('DE', ChannelGenre.sports, 'DAZN 1'),
  HouseChannel('DE', ChannelGenre.sports, 'DAZN 2'),
  HouseChannel('DE', ChannelGenre.sports, 'Eurosport 1'),
  HouseChannel('DE', ChannelGenre.sports, 'Eurosport 2'),
  HouseChannel('DE', ChannelGenre.sports, 'Sport1'),

  // DE, movies.
  HouseChannel('DE', ChannelGenre.movies, 'Sky Cinema Premieren'),
  HouseChannel('DE', ChannelGenre.movies, 'Sky Cinema Action'),
  HouseChannel('DE', ChannelGenre.movies, 'Sky Cinema Family'),
  HouseChannel('DE', ChannelGenre.movies, 'Sky Cinema Classics'),
  HouseChannel('DE', ChannelGenre.movies, 'Sky Cinema Special'),
  HouseChannel('DE', ChannelGenre.movies, 'Warner TV Film'),

  // DE, series.
  HouseChannel('DE', ChannelGenre.series, 'Sky Atlantic'),
  HouseChannel('DE', ChannelGenre.series, 'Sky One'),
  HouseChannel('DE', ChannelGenre.series, 'Sky Krimi'),
  HouseChannel('DE', ChannelGenre.series, 'Warner TV Serie'),
  HouseChannel('DE', ChannelGenre.series, 'Warner TV Comedy'),
  HouseChannel('DE', ChannelGenre.series, '13th Street'),
  HouseChannel('DE', ChannelGenre.series, 'Syfy'),
  HouseChannel('DE', ChannelGenre.series, 'Universal TV'),
  HouseChannel('DE', ChannelGenre.series, 'RTL Crime'),

  // DE, kids.
  HouseChannel('DE', ChannelGenre.kids, 'KiKA'),
  HouseChannel('DE', ChannelGenre.kids, 'TOGGO plus'),
  HouseChannel('DE', ChannelGenre.kids, 'Disney Channel'),
  HouseChannel('DE', ChannelGenre.kids, 'Nickelodeon'),
  HouseChannel('DE', ChannelGenre.kids, 'Cartoon Network'),

  // DE, documentaries.
  HouseChannel('DE', ChannelGenre.documentaries, 'ZDFinfo'),
  HouseChannel('DE', ChannelGenre.documentaries, 'kabel eins Doku'),
  HouseChannel('DE', ChannelGenre.documentaries, 'DMAX'),
  HouseChannel('DE', ChannelGenre.documentaries, 'N24 Doku'),
  HouseChannel('DE', ChannelGenre.documentaries, 'Discovery Channel'),
  HouseChannel('DE', ChannelGenre.documentaries, 'National Geographic'),
  HouseChannel('DE', ChannelGenre.documentaries, 'History'),
  HouseChannel('DE', ChannelGenre.documentaries, 'Sky Documentaries'),
  HouseChannel('DE', ChannelGenre.documentaries, 'Sky Nature'),
  HouseChannel('DE', ChannelGenre.documentaries, 'Spiegel Geschichte'),

  // DE, entertainment.
  HouseChannel('DE', ChannelGenre.entertainment, 'arte'),
  HouseChannel('DE', ChannelGenre.entertainment, 'TLC'),
  HouseChannel('DE', ChannelGenre.entertainment, 'Comedy Central'),
  HouseChannel('DE', ChannelGenre.entertainment, 'RTLup'),
  HouseChannel('DE', ChannelGenre.entertainment, 'Voxup'),
  HouseChannel('DE', ChannelGenre.entertainment, 'SAT.1 emotions'),
  HouseChannel('DE', ChannelGenre.entertainment, 'RTL Living'),
  HouseChannel('DE', ChannelGenre.entertainment, 'RTL Passion'),

  // DE, regional.
  HouseChannel('DE', ChannelGenre.regional, 'BR Fernsehen'),
  HouseChannel('DE', ChannelGenre.regional, 'hr-fernsehen'),
  HouseChannel('DE', ChannelGenre.regional, 'MDR Fernsehen'),
  HouseChannel('DE', ChannelGenre.regional, 'NDR Fernsehen'),
  HouseChannel('DE', ChannelGenre.regional, 'rbb Fernsehen'),
  HouseChannel('DE', ChannelGenre.regional, 'SR Fernsehen'),
  HouseChannel('DE', ChannelGenre.regional, 'SWR Fernsehen'),
  HouseChannel('DE', ChannelGenre.regional, 'WDR Fernsehen'),

  // IT, general.
  HouseChannel('IT', ChannelGenre.general, 'Rai 1', number: 1),
  HouseChannel('IT', ChannelGenre.general, 'Rai 2', number: 2),
  HouseChannel('IT', ChannelGenre.general, 'Rai 3', number: 3),
  HouseChannel('IT', ChannelGenre.general, 'Rete 4', number: 4),
  HouseChannel('IT', ChannelGenre.general, 'Canale 5', number: 5),
  HouseChannel('IT', ChannelGenre.general, 'Italia 1', number: 6),
  HouseChannel('IT', ChannelGenre.general, 'La7', number: 7),
  HouseChannel('IT', ChannelGenre.general, 'TV8', number: 8),
  HouseChannel('IT', ChannelGenre.general, 'Nove', number: 9),
  HouseChannel('IT', ChannelGenre.general, '20 Mediaset'),
  HouseChannel('IT', ChannelGenre.general, 'Rai 4'),
  HouseChannel('IT', ChannelGenre.general, 'Rai 5'),
  HouseChannel('IT', ChannelGenre.general, 'La5'),
  HouseChannel('IT', ChannelGenre.general, 'La7d'),
  HouseChannel('IT', ChannelGenre.general, 'Mediaset Extra'),

  // IT, news.
  HouseChannel('IT', ChannelGenre.news, 'Rai News 24'),
  HouseChannel('IT', ChannelGenre.news, 'Sky TG24'),
  HouseChannel('IT', ChannelGenre.news, 'TGCom24'),

  // IT, sports.
  HouseChannel('IT', ChannelGenre.sports, 'Rai Sport'),
  HouseChannel('IT', ChannelGenre.sports, 'Sky Sport Uno'),
  HouseChannel('IT', ChannelGenre.sports, 'Sky Sport Calcio'),
  HouseChannel('IT', ChannelGenre.sports, 'Sky Sport Arena'),
  HouseChannel('IT', ChannelGenre.sports, 'Sky Sport 24'),
  HouseChannel('IT', ChannelGenre.sports, 'Sky Sport F1'),
  HouseChannel('IT', ChannelGenre.sports, 'Sky Sport MotoGP'),
  HouseChannel('IT', ChannelGenre.sports, 'Sky Sport Tennis'),
  HouseChannel('IT', ChannelGenre.sports, 'Sky Sport Basket'),
  HouseChannel('IT', ChannelGenre.sports, 'Sky Sport Golf'),
  HouseChannel('IT', ChannelGenre.sports, 'Eurosport 1'),
  HouseChannel('IT', ChannelGenre.sports, 'Eurosport 2'),

  // IT, movies.
  HouseChannel('IT', ChannelGenre.movies, 'Sky Cinema Uno'),
  HouseChannel('IT', ChannelGenre.movies, 'Sky Cinema Due'),
  HouseChannel('IT', ChannelGenre.movies, 'Sky Cinema Action'),
  HouseChannel('IT', ChannelGenre.movies, 'Sky Cinema Comedy'),
  HouseChannel('IT', ChannelGenre.movies, 'Sky Cinema Family'),
  HouseChannel('IT', ChannelGenre.movies, 'Sky Cinema Romance'),
  HouseChannel('IT', ChannelGenre.movies, 'Sky Cinema Suspense'),
  HouseChannel('IT', ChannelGenre.movies, 'Sky Cinema Drama'),
  HouseChannel('IT', ChannelGenre.movies, 'Sky Cinema Collection'),
  HouseChannel('IT', ChannelGenre.movies, 'Rai Movie'),
  HouseChannel('IT', ChannelGenre.movies, 'Cine34'),
  HouseChannel('IT', ChannelGenre.movies, 'Iris'),
  HouseChannel('IT', ChannelGenre.movies, 'Cielo'),

  // IT, series.
  HouseChannel('IT', ChannelGenre.series, 'Sky Atlantic'),
  HouseChannel('IT', ChannelGenre.series, 'Sky Serie'),
  HouseChannel('IT', ChannelGenre.series, 'Sky Investigation'),
  HouseChannel('IT', ChannelGenre.series, 'Rai Premium'),
  HouseChannel('IT', ChannelGenre.series, 'Giallo'),
  HouseChannel('IT', ChannelGenre.series, 'Top Crime'),

  // IT, kids.
  HouseChannel('IT', ChannelGenre.kids, 'Rai Yoyo'),
  HouseChannel('IT', ChannelGenre.kids, 'Rai Gulp'),
  HouseChannel('IT', ChannelGenre.kids, 'Boing'),
  HouseChannel('IT', ChannelGenre.kids, 'Cartoonito'),
  HouseChannel('IT', ChannelGenre.kids, 'Frisbee'),
  HouseChannel('IT', ChannelGenre.kids, 'K2'),
  HouseChannel('IT', ChannelGenre.kids, 'DeA Kids'),
  HouseChannel('IT', ChannelGenre.kids, 'DeA Junior'),
  HouseChannel('IT', ChannelGenre.kids, 'Super!'),

  // IT, documentaries.
  HouseChannel('IT', ChannelGenre.documentaries, 'Rai Storia'),
  HouseChannel('IT', ChannelGenre.documentaries, 'Focus'),
  HouseChannel('IT', ChannelGenre.documentaries, 'DMAX'),
  HouseChannel('IT', ChannelGenre.documentaries, 'Real Time'),
  HouseChannel('IT', ChannelGenre.documentaries, 'Discovery Channel'),
  HouseChannel('IT', ChannelGenre.documentaries, 'History'),
  HouseChannel('IT', ChannelGenre.documentaries, 'Sky Documentaries'),
  HouseChannel('IT', ChannelGenre.documentaries, 'Sky Nature'),

  // IT, entertainment.
  HouseChannel('IT', ChannelGenre.entertainment, 'Sky Uno'),
  HouseChannel('IT', ChannelGenre.entertainment, 'Sky Arte'),
  HouseChannel('IT', ChannelGenre.entertainment, 'Comedy Central'),
  HouseChannel('IT', ChannelGenre.entertainment, 'Food Network'),

  // ES, general.
  HouseChannel('ES', ChannelGenre.general, 'La 1', number: 1),
  HouseChannel('ES', ChannelGenre.general, 'La 2', number: 2),
  HouseChannel('ES', ChannelGenre.general, 'Antena 3', number: 3),
  HouseChannel('ES', ChannelGenre.general, 'Cuatro', number: 4),
  HouseChannel('ES', ChannelGenre.general, 'Telecinco', number: 5),
  HouseChannel('ES', ChannelGenre.general, 'laSexta', number: 6),
  HouseChannel('ES', ChannelGenre.general, 'Neox'),
  HouseChannel('ES', ChannelGenre.general, 'Nova'),
  HouseChannel('ES', ChannelGenre.general, 'Mega'),
  HouseChannel('ES', ChannelGenre.general, 'Atreseries'),
  HouseChannel('ES', ChannelGenre.general, 'FDF'),
  HouseChannel('ES', ChannelGenre.general, 'Energy'),
  HouseChannel('ES', ChannelGenre.general, 'Divinity'),
  HouseChannel('ES', ChannelGenre.general, 'Be Mad'),
  HouseChannel('ES', ChannelGenre.general, 'Ten'),
  HouseChannel('ES', ChannelGenre.general, 'Trece'),

  // ES, news.
  HouseChannel('ES', ChannelGenre.news, '24 Horas'),

  // ES, sports.
  HouseChannel('ES', ChannelGenre.sports, 'Teledeporte'),
  HouseChannel('ES', ChannelGenre.sports, 'M+ Vamos'),
  HouseChannel('ES', ChannelGenre.sports, 'M+ LaLiga'),
  HouseChannel('ES', ChannelGenre.sports, 'DAZN LaLiga'),
  HouseChannel('ES', ChannelGenre.sports, 'DAZN 1'),
  HouseChannel('ES', ChannelGenre.sports, 'DAZN F1'),
  HouseChannel('ES', ChannelGenre.sports, 'Eurosport 1'),
  HouseChannel('ES', ChannelGenre.sports, 'Eurosport 2'),
  HouseChannel('ES', ChannelGenre.sports, 'GOL'),

  // ES, movies.
  HouseChannel('ES', ChannelGenre.movies, 'M+ Estrenos'),
  HouseChannel('ES', ChannelGenre.movies, 'M+ Acción'),
  HouseChannel('ES', ChannelGenre.movies, 'M+ Comedia'),
  HouseChannel('ES', ChannelGenre.movies, 'M+ Drama'),
  HouseChannel('ES', ChannelGenre.movies, 'M+ Clásicos'),
  HouseChannel('ES', ChannelGenre.movies, 'AMC'),
  HouseChannel('ES', ChannelGenre.movies, 'TCM'),
  HouseChannel('ES', ChannelGenre.movies, 'Hollywood'),

  // ES, series.
  HouseChannel('ES', ChannelGenre.series, 'M+ Series'),
  HouseChannel('ES', ChannelGenre.series, 'AXN'),
  HouseChannel('ES', ChannelGenre.series, 'Calle 13'),
  HouseChannel('ES', ChannelGenre.series, 'Cosmo'),
  HouseChannel('ES', ChannelGenre.series, 'Syfy'),
  HouseChannel('ES', ChannelGenre.series, 'TNT'),
  HouseChannel('ES', ChannelGenre.series, 'Star Channel'),

  // ES, kids.
  HouseChannel('ES', ChannelGenre.kids, 'Clan'),
  HouseChannel('ES', ChannelGenre.kids, 'Boing'),
  HouseChannel('ES', ChannelGenre.kids, 'Nickelodeon'),
  HouseChannel('ES', ChannelGenre.kids, 'Nick Jr.'),
  HouseChannel('ES', ChannelGenre.kids, 'Disney Junior'),

  // ES, documentaries.
  HouseChannel('ES', ChannelGenre.documentaries, 'DMAX'),
  HouseChannel('ES', ChannelGenre.documentaries, 'DKISS'),
  HouseChannel('ES', ChannelGenre.documentaries, 'Odisea'),
  HouseChannel('ES', ChannelGenre.documentaries, 'Historia'),
  HouseChannel('ES', ChannelGenre.documentaries, 'National Geographic'),
  HouseChannel('ES', ChannelGenre.documentaries, 'Discovery Channel'),
  HouseChannel('ES', ChannelGenre.documentaries, 'Canal Cocina'),

  // ES, entertainment.
  HouseChannel('ES', ChannelGenre.entertainment, 'Comedy Central'),
  HouseChannel('ES', ChannelGenre.entertainment, 'Paramount Network'),

  // ES, regional.
  HouseChannel('ES', ChannelGenre.regional, 'Telemadrid'),
  HouseChannel('ES', ChannelGenre.regional, 'TV3'),
  HouseChannel('ES', ChannelGenre.regional, 'Canal Sur'),
  HouseChannel('ES', ChannelGenre.regional, 'TVG'),
  HouseChannel('ES', ChannelGenre.regional, 'EiTB'),
  HouseChannel('ES', ChannelGenre.regional, 'À Punt'),

  // PT, general.
  HouseChannel('PT', ChannelGenre.general, 'RTP1', number: 1),
  HouseChannel('PT', ChannelGenre.general, 'RTP2', number: 2),
  HouseChannel('PT', ChannelGenre.general, 'SIC', number: 3),
  HouseChannel('PT', ChannelGenre.general, 'TVI', number: 4),
  HouseChannel('PT', ChannelGenre.general, 'RTP Memória'),

  // PT, news.
  HouseChannel('PT', ChannelGenre.news, 'RTP3'),
  HouseChannel('PT', ChannelGenre.news, 'SIC Notícias'),
  HouseChannel('PT', ChannelGenre.news, 'CNN Portugal'),
  HouseChannel('PT', ChannelGenre.news, 'CMTV'),
  HouseChannel('PT', ChannelGenre.news, 'ARTV'),

  // PT, sports.
  HouseChannel('PT', ChannelGenre.sports, 'Sport TV1'),
  HouseChannel('PT', ChannelGenre.sports, 'Sport TV2'),
  HouseChannel('PT', ChannelGenre.sports, 'Sport TV3'),
  HouseChannel('PT', ChannelGenre.sports, 'Sport TV4'),
  HouseChannel('PT', ChannelGenre.sports, 'Sport TV5'),
  HouseChannel('PT', ChannelGenre.sports, 'Sport TV+'),
  HouseChannel('PT', ChannelGenre.sports, 'Benfica TV'),
  HouseChannel('PT', ChannelGenre.sports, 'Sporting TV'),
  HouseChannel('PT', ChannelGenre.sports, 'A Bola TV'),
  HouseChannel('PT', ChannelGenre.sports, 'Canal 11'),
  HouseChannel('PT', ChannelGenre.sports, 'Eurosport 1'),
  HouseChannel('PT', ChannelGenre.sports, 'Eurosport 2'),

  // PT, movies.
  HouseChannel('PT', ChannelGenre.movies, 'TVCine Top'),
  HouseChannel('PT', ChannelGenre.movies, 'TVCine Edition'),
  HouseChannel('PT', ChannelGenre.movies, 'TVCine Emotion'),
  HouseChannel('PT', ChannelGenre.movies, 'TVCine Action'),
  HouseChannel('PT', ChannelGenre.movies, 'Hollywood'),
  HouseChannel('PT', ChannelGenre.movies, 'Cinemundo'),
  HouseChannel('PT', ChannelGenre.movies, 'AMC'),

  // PT, series.
  HouseChannel('PT', ChannelGenre.series, 'AXN'),
  HouseChannel('PT', ChannelGenre.series, 'Star Channel'),
  HouseChannel('PT', ChannelGenre.series, 'Star Crime'),
  HouseChannel('PT', ChannelGenre.series, 'Star Comedy'),
  HouseChannel('PT', ChannelGenre.series, 'Star Life'),

  // PT, kids.
  HouseChannel('PT', ChannelGenre.kids, 'Panda'),
  HouseChannel('PT', ChannelGenre.kids, 'Panda Kids'),
  HouseChannel('PT', ChannelGenre.kids, 'Disney Channel'),
  HouseChannel('PT', ChannelGenre.kids, 'Disney Junior'),
  HouseChannel('PT', ChannelGenre.kids, 'Nickelodeon'),
  HouseChannel('PT', ChannelGenre.kids, 'Cartoon Network'),
  HouseChannel('PT', ChannelGenre.kids, 'Biggs'),
  HouseChannel('PT', ChannelGenre.kids, 'SIC K'),

  // PT, documentaries.
  HouseChannel('PT', ChannelGenre.documentaries, 'Odisseia'),
  HouseChannel('PT', ChannelGenre.documentaries, 'História'),
  HouseChannel('PT', ChannelGenre.documentaries, 'Discovery Channel'),
  HouseChannel('PT', ChannelGenre.documentaries, 'National Geographic'),

  // PT, entertainment.
  HouseChannel('PT', ChannelGenre.entertainment, 'SIC Mulher'),
  HouseChannel('PT', ChannelGenre.entertainment, 'SIC Radical'),
  HouseChannel('PT', ChannelGenre.entertainment, 'SIC Caras'),
  HouseChannel('PT', ChannelGenre.entertainment, 'TVI Reality'),
  HouseChannel('PT', ChannelGenre.entertainment, '24Kitchen'),
  HouseChannel('PT', ChannelGenre.entertainment, 'Casa e Cozinha'),

  // PT, regional.
  HouseChannel('PT', ChannelGenre.regional, 'RTP Açores'),
  HouseChannel('PT', ChannelGenre.regional, 'RTP Madeira'),
  HouseChannel('PT', ChannelGenre.regional, 'Porto Canal'),

  // NL, general.
  HouseChannel('NL', ChannelGenre.general, 'NPO 1', number: 1),
  HouseChannel('NL', ChannelGenre.general, 'NPO 2', number: 2),
  HouseChannel('NL', ChannelGenre.general, 'NPO 3', number: 3),
  HouseChannel('NL', ChannelGenre.general, 'RTL 4', number: 4),
  HouseChannel('NL', ChannelGenre.general, 'RTL 5', number: 5),
  HouseChannel('NL', ChannelGenre.general, 'SBS6', number: 6),
  HouseChannel('NL', ChannelGenre.general, 'RTL 7', number: 7),
  HouseChannel('NL', ChannelGenre.general, 'Veronica', number: 8),
  HouseChannel('NL', ChannelGenre.general, 'Net5', number: 9),
  HouseChannel('NL', ChannelGenre.general, 'RTL 8', number: 10),
  HouseChannel('NL', ChannelGenre.general, 'SBS9'),

  // NL, news.
  HouseChannel('NL', ChannelGenre.news, 'NPO Politiek en Nieuws'),

  // NL, sports.
  HouseChannel('NL', ChannelGenre.sports, 'Ziggo Sport'),
  HouseChannel('NL', ChannelGenre.sports, 'Ziggo Sport 2'),
  HouseChannel('NL', ChannelGenre.sports, 'Ziggo Sport 3'),
  HouseChannel('NL', ChannelGenre.sports, 'Ziggo Sport 4'),
  HouseChannel('NL', ChannelGenre.sports, 'Ziggo Sport 5'),
  HouseChannel('NL', ChannelGenre.sports, 'Ziggo Sport 6'),
  HouseChannel('NL', ChannelGenre.sports, 'ESPN'),
  HouseChannel('NL', ChannelGenre.sports, 'ESPN 2'),
  HouseChannel('NL', ChannelGenre.sports, 'ESPN 3'),
  HouseChannel('NL', ChannelGenre.sports, 'ESPN 4'),
  HouseChannel('NL', ChannelGenre.sports, 'Eurosport 1'),
  HouseChannel('NL', ChannelGenre.sports, 'Eurosport 2'),

  // NL, movies.
  HouseChannel('NL', ChannelGenre.movies, 'Film1 Premiere'),
  HouseChannel('NL', ChannelGenre.movies, 'Film1 Action'),
  HouseChannel('NL', ChannelGenre.movies, 'Film1 Drama'),
  HouseChannel('NL', ChannelGenre.movies, 'Film1 Family'),

  // NL, series.
  HouseChannel('NL', ChannelGenre.series, 'BBC First'),
  HouseChannel('NL', ChannelGenre.series, 'Paramount Network'),
  HouseChannel('NL', ChannelGenre.series, 'Comedy Central'),
  HouseChannel('NL', ChannelGenre.series, 'RTL Crime'),

  // NL, kids.
  HouseChannel('NL', ChannelGenre.kids, 'Nickelodeon'),
  HouseChannel('NL', ChannelGenre.kids, 'Nick Jr.'),
  HouseChannel('NL', ChannelGenre.kids, 'Disney Channel'),
  HouseChannel('NL', ChannelGenre.kids, 'Cartoon Network'),
  HouseChannel('NL', ChannelGenre.kids, 'RTL Telekids'),

  // NL, documentaries.
  HouseChannel('NL', ChannelGenre.documentaries, 'Discovery Channel'),
  HouseChannel('NL', ChannelGenre.documentaries, 'National Geographic'),
  HouseChannel('NL', ChannelGenre.documentaries, 'History'),
  HouseChannel('NL', ChannelGenre.documentaries, '24Kitchen'),

  // SE, general.
  HouseChannel('SE', ChannelGenre.general, 'SVT1', number: 1),
  HouseChannel('SE', ChannelGenre.general, 'SVT2', number: 2),
  HouseChannel('SE', ChannelGenre.general, 'TV3', number: 3),
  HouseChannel('SE', ChannelGenre.general, 'TV4', number: 4),
  HouseChannel('SE', ChannelGenre.general, 'Kanal 5', number: 5),
  HouseChannel('SE', ChannelGenre.general, 'Sjuan', number: 7),
  HouseChannel('SE', ChannelGenre.general, 'Kanal 9', number: 9),
  HouseChannel('SE', ChannelGenre.general, 'TV10', number: 10),
  HouseChannel('SE', ChannelGenre.general, 'Kanal 11', number: 11),
  HouseChannel('SE', ChannelGenre.general, 'TV12', number: 12),

  // SE, sports.
  HouseChannel('SE', ChannelGenre.sports, 'TV4 Sportkanalen'),
  HouseChannel('SE', ChannelGenre.sports, 'TV4 Fotboll'),
  HouseChannel('SE', ChannelGenre.sports, 'TV4 Hockey'),
  HouseChannel('SE', ChannelGenre.sports, 'TV4 Motor'),
  HouseChannel('SE', ChannelGenre.sports, 'TV4 Tennis'),
  HouseChannel('SE', ChannelGenre.sports, 'TV3 Sport'),
  HouseChannel('SE', ChannelGenre.sports, 'Viaplay Sport'),
  HouseChannel('SE', ChannelGenre.sports, 'Viasat Sport'),
  HouseChannel('SE', ChannelGenre.sports, 'Viasat Fotboll'),
  HouseChannel('SE', ChannelGenre.sports, 'Viasat Golf'),
  HouseChannel('SE', ChannelGenre.sports, 'Eurosport 1'),
  HouseChannel('SE', ChannelGenre.sports, 'Eurosport 2'),

  // SE, movies.
  HouseChannel('SE', ChannelGenre.movies, 'TV4 Film'),
  HouseChannel('SE', ChannelGenre.movies, 'TV4 Hits'),
  HouseChannel('SE', ChannelGenre.movies, 'TV4 Stars'),
  HouseChannel('SE', ChannelGenre.movies, 'SF-kanalen'),

  // SE, kids.
  HouseChannel('SE', ChannelGenre.kids, 'Disney Channel'),
  HouseChannel('SE', ChannelGenre.kids, 'Nickelodeon'),
  HouseChannel('SE', ChannelGenre.kids, 'Cartoon Network'),

  // SE, documentaries.
  HouseChannel('SE', ChannelGenre.documentaries, 'TV4 Fakta'),
  HouseChannel('SE', ChannelGenre.documentaries, 'Discovery Channel'),
  HouseChannel('SE', ChannelGenre.documentaries, 'National Geographic'),
  HouseChannel('SE', ChannelGenre.documentaries, 'History'),
  HouseChannel('SE', ChannelGenre.documentaries, 'Animal Planet'),

  // DK, general.
  HouseChannel('DK', ChannelGenre.general, 'DR1', number: 1),
  HouseChannel('DK', ChannelGenre.general, 'DR2', number: 2),
  HouseChannel('DK', ChannelGenre.general, 'TV 2', number: 3),
  HouseChannel('DK', ChannelGenre.general, 'TV3', number: 4),
  HouseChannel('DK', ChannelGenre.general, 'Kanal 4', number: 5),
  HouseChannel('DK', ChannelGenre.general, 'Kanal 5', number: 6),
  HouseChannel('DK', ChannelGenre.general, "6'eren", number: 7),
  HouseChannel('DK', ChannelGenre.general, 'TV 2 Charlie'),
  HouseChannel('DK', ChannelGenre.general, 'TV 2 Fri'),

  // DK, news.
  HouseChannel('DK', ChannelGenre.news, 'TV 2 News'),

  // DK, sports.
  HouseChannel('DK', ChannelGenre.sports, 'TV3+'),
  HouseChannel('DK', ChannelGenre.sports, 'TV 2 Sport'),
  HouseChannel('DK', ChannelGenre.sports, 'TV 2 Sport X'),
  HouseChannel('DK', ChannelGenre.sports, 'TV3 Sport'),
  HouseChannel('DK', ChannelGenre.sports, 'Viasat Sport'),
  HouseChannel('DK', ChannelGenre.sports, 'Viasat Fotboll'),
  HouseChannel('DK', ChannelGenre.sports, 'Viasat Golf'),
  HouseChannel('DK', ChannelGenre.sports, 'Eurosport 1'),
  HouseChannel('DK', ChannelGenre.sports, 'Eurosport 2'),

  // DK, kids.
  HouseChannel('DK', ChannelGenre.kids, 'DR Ramasjang'),
  HouseChannel('DK', ChannelGenre.kids, 'Disney Channel'),
  HouseChannel('DK', ChannelGenre.kids, 'Cartoon Network'),

  // DK, documentaries.
  HouseChannel('DK', ChannelGenre.documentaries, 'Discovery Channel'),
  HouseChannel('DK', ChannelGenre.documentaries, 'Animal Planet'),

  // NO, general.
  HouseChannel('NO', ChannelGenre.general, 'NRK1', number: 1),
  HouseChannel('NO', ChannelGenre.general, 'NRK2', number: 2),
  HouseChannel('NO', ChannelGenre.general, 'TV 2 Direkte', number: 3),
  HouseChannel('NO', ChannelGenre.general, 'TVNorge', number: 4),
  HouseChannel('NO', ChannelGenre.general, 'TV3', number: 5),
  HouseChannel('NO', ChannelGenre.general, 'FEM'),
  HouseChannel('NO', ChannelGenre.general, 'MAX'),
  HouseChannel('NO', ChannelGenre.general, 'TV 2 Zebra'),
  HouseChannel('NO', ChannelGenre.general, 'TV 2 Livsstil'),

  // NO, news.
  HouseChannel('NO', ChannelGenre.news, 'TV 2 Nyheter'),

  // NO, sports.
  HouseChannel('NO', ChannelGenre.sports, 'TV 2 Sport 1'),
  HouseChannel('NO', ChannelGenre.sports, 'TV 2 Sport 2'),
  HouseChannel('NO', ChannelGenre.sports, 'TV 2 Sport Premium'),
  HouseChannel('NO', ChannelGenre.sports, 'Viasat Sport 1'),
  HouseChannel('NO', ChannelGenre.sports, 'Viasat Sport 2'),
  HouseChannel('NO', ChannelGenre.sports, 'Viasat Sport 3'),
  HouseChannel('NO', ChannelGenre.sports, 'Viasat Fotboll'),
  HouseChannel('NO', ChannelGenre.sports, 'Eurosport 1'),
  HouseChannel('NO', ChannelGenre.sports, 'Eurosport 2'),
  HouseChannel('NO', ChannelGenre.sports, 'Eurosport N'),

  // NO, kids.
  HouseChannel('NO', ChannelGenre.kids, 'NRK Super'),
  HouseChannel('NO', ChannelGenre.kids, 'Disney Channel'),
  HouseChannel('NO', ChannelGenre.kids, 'Nickelodeon'),

  // NO, documentaries.
  HouseChannel('NO', ChannelGenre.documentaries, 'Discovery Channel'),
  HouseChannel('NO', ChannelGenre.documentaries, 'National Geographic'),
  HouseChannel('NO', ChannelGenre.documentaries, 'History'),

  // PL, general.
  HouseChannel('PL', ChannelGenre.general, 'TVP1', number: 1),
  HouseChannel('PL', ChannelGenre.general, 'TVP2', number: 2),
  HouseChannel('PL', ChannelGenre.general, 'Polsat', number: 3),
  HouseChannel('PL', ChannelGenre.general, 'TVN', number: 4),
  HouseChannel('PL', ChannelGenre.general, 'TV4', number: 5),
  HouseChannel('PL', ChannelGenre.general, 'TV Puls', number: 6),
  HouseChannel('PL', ChannelGenre.general, 'TVN 7'),
  HouseChannel('PL', ChannelGenre.general, 'Polsat 2'),
  HouseChannel('PL', ChannelGenre.general, 'TV Puls 2'),
  HouseChannel('PL', ChannelGenre.general, 'Super Polsat'),
  HouseChannel('PL', ChannelGenre.general, 'TVP Polonia'),
  HouseChannel('PL', ChannelGenre.general, 'Metro'),
  HouseChannel('PL', ChannelGenre.general, 'Nowa TV'),

  // PL, news.
  HouseChannel('PL', ChannelGenre.news, 'TVP Info'),
  HouseChannel('PL', ChannelGenre.news, 'Polsat News'),
  HouseChannel('PL', ChannelGenre.news, 'TVN24'),
  HouseChannel('PL', ChannelGenre.news, 'TVN24 BiS'),
  HouseChannel('PL', ChannelGenre.news, 'TV Republika'),

  // PL, sports.
  HouseChannel('PL', ChannelGenre.sports, 'TVP Sport'),
  HouseChannel('PL', ChannelGenre.sports, 'Polsat Sport 1'),
  HouseChannel('PL', ChannelGenre.sports, 'Polsat Sport 2'),
  HouseChannel('PL', ChannelGenre.sports, 'Polsat Sport 3'),
  HouseChannel('PL', ChannelGenre.sports, 'Canal+ Sport'),
  HouseChannel('PL', ChannelGenre.sports, 'Canal+ Sport 2'),
  HouseChannel('PL', ChannelGenre.sports, 'Canal+ Sport 3'),
  HouseChannel('PL', ChannelGenre.sports, 'Eleven Sports 1'),
  HouseChannel('PL', ChannelGenre.sports, 'Eleven Sports 2'),
  HouseChannel('PL', ChannelGenre.sports, 'Eurosport 1'),
  HouseChannel('PL', ChannelGenre.sports, 'Eurosport 2'),

  // PL, movies.
  HouseChannel('PL', ChannelGenre.movies, 'Canal+ Premium'),
  HouseChannel('PL', ChannelGenre.movies, 'HBO'),
  HouseChannel('PL', ChannelGenre.movies, 'HBO 2'),
  HouseChannel('PL', ChannelGenre.movies, 'HBO 3'),
  HouseChannel('PL', ChannelGenre.movies, 'Filmbox Premium'),
  HouseChannel('PL', ChannelGenre.movies, 'Stopklatka TV'),
  HouseChannel('PL', ChannelGenre.movies, 'Kino Polska'),
  HouseChannel('PL', ChannelGenre.movies, 'Ale Kino+'),

  // PL, series.
  HouseChannel('PL', ChannelGenre.series, 'TVP Seriale'),
  HouseChannel('PL', ChannelGenre.series, 'TVN Fabuła'),
  HouseChannel('PL', ChannelGenre.series, 'AXN'),
  HouseChannel('PL', ChannelGenre.series, '13 Ulica'),
  HouseChannel('PL', ChannelGenre.series, 'Epic Drama'),

  // PL, kids.
  HouseChannel('PL', ChannelGenre.kids, 'TVP ABC'),
  HouseChannel('PL', ChannelGenre.kids, 'Teletoon+'),
  HouseChannel('PL', ChannelGenre.kids, 'Polsat JimJam'),
  HouseChannel('PL', ChannelGenre.kids, 'MiniMini+'),
  HouseChannel('PL', ChannelGenre.kids, 'Disney Channel'),
  HouseChannel('PL', ChannelGenre.kids, 'Nickelodeon'),
  HouseChannel('PL', ChannelGenre.kids, 'Cartoon Network'),

  // PL, documentaries.
  HouseChannel('PL', ChannelGenre.documentaries, 'TVP Historia'),
  HouseChannel('PL', ChannelGenre.documentaries, 'TVP Dokument'),
  HouseChannel('PL', ChannelGenre.documentaries, 'Polsat Doku'),
  HouseChannel('PL', ChannelGenre.documentaries, 'TVN Turbo'),
  HouseChannel('PL', ChannelGenre.documentaries, 'Discovery Channel'),
  HouseChannel('PL', ChannelGenre.documentaries, 'National Geographic'),
  HouseChannel('PL', ChannelGenre.documentaries, 'History'),
  HouseChannel('PL', ChannelGenre.documentaries, 'Animal Planet'),

  // PL, entertainment.
  HouseChannel('PL', ChannelGenre.entertainment, 'TVN Style'),
  HouseChannel('PL', ChannelGenre.entertainment, 'Polsat Cafe'),
  HouseChannel('PL', ChannelGenre.entertainment, 'TVP Kultura'),
  HouseChannel('PL', ChannelGenre.entertainment, 'TVP Rozrywka'),

  // PL, regional.
  HouseChannel('PL', ChannelGenre.regional, 'TVP3'),

  // GR, general.
  HouseChannel('GR', ChannelGenre.general, 'ERT1', number: 1),
  HouseChannel('GR', ChannelGenre.general, 'ERT2', number: 2),
  HouseChannel('GR', ChannelGenre.general, 'ERT3', number: 3),
  HouseChannel('GR', ChannelGenre.general, 'Mega', number: 4),
  HouseChannel('GR', ChannelGenre.general, 'ANT1', number: 5),
  HouseChannel('GR', ChannelGenre.general, 'Alpha', number: 6),
  HouseChannel('GR', ChannelGenre.general, 'Star', number: 7),
  HouseChannel('GR', ChannelGenre.general, 'Skai', number: 8),
  HouseChannel('GR', ChannelGenre.general, 'Open', number: 9),

  // GR, news.
  HouseChannel('GR', ChannelGenre.news, 'ERT News'),
  HouseChannel('GR', ChannelGenre.news, 'Action 24'),

  // GR, sports.
  HouseChannel('GR', ChannelGenre.sports, 'Novasports Prime'),
  HouseChannel('GR', ChannelGenre.sports, 'Novasports 1'),
  HouseChannel('GR', ChannelGenre.sports, 'Novasports 2'),
  HouseChannel('GR', ChannelGenre.sports, 'Novasports 3'),
  HouseChannel('GR', ChannelGenre.sports, 'Novasports 4'),
  HouseChannel('GR', ChannelGenre.sports, 'Novasports 5'),
  HouseChannel('GR', ChannelGenre.sports, 'Novasports 6'),
  HouseChannel('GR', ChannelGenre.sports, 'Novasports News'),

  // GR, movies.
  HouseChannel('GR', ChannelGenre.movies, 'Novacinema 1'),
  HouseChannel('GR', ChannelGenre.movies, 'Novacinema 2'),
  HouseChannel('GR', ChannelGenre.movies, 'Novacinema 3'),
  HouseChannel('GR', ChannelGenre.movies, 'Novacinema 4'),

  // GR, kids.
  HouseChannel('GR', ChannelGenre.kids, 'ERT Kids'),
  HouseChannel('GR', ChannelGenre.kids, 'Nickelodeon'),

  // GR, music.
  HouseChannel('GR', ChannelGenre.music, 'ERT Music'),

  // TR, general.
  HouseChannel('TR', ChannelGenre.general, 'TRT 1', number: 1),
  HouseChannel('TR', ChannelGenre.general, 'ATV', number: 2),
  HouseChannel('TR', ChannelGenre.general, 'Kanal D', number: 3),
  HouseChannel('TR', ChannelGenre.general, 'Show TV', number: 4),
  HouseChannel('TR', ChannelGenre.general, 'Star TV', number: 5),
  HouseChannel('TR', ChannelGenre.general, 'NOW', number: 6),
  HouseChannel('TR', ChannelGenre.general, 'TV8', number: 7),
  HouseChannel('TR', ChannelGenre.general, 'Kanal 7', number: 8),
  HouseChannel('TR', ChannelGenre.general, 'Beyaz TV', number: 9),
  HouseChannel('TR', ChannelGenre.general, 'Teve2', number: 10),
  HouseChannel('TR', ChannelGenre.general, 'TRT 2'),

  // TR, news.
  HouseChannel('TR', ChannelGenre.news, 'TRT Haber'),
  HouseChannel('TR', ChannelGenre.news, 'NTV'),
  HouseChannel('TR', ChannelGenre.news, 'CNN Türk'),
  HouseChannel('TR', ChannelGenre.news, 'Habertürk'),
  HouseChannel('TR', ChannelGenre.news, 'Halk TV'),
  HouseChannel('TR', ChannelGenre.news, 'TV100'),
  HouseChannel('TR', ChannelGenre.news, 'A Haber'),
  HouseChannel('TR', ChannelGenre.news, 'TGRT Haber'),
  HouseChannel('TR', ChannelGenre.news, 'Haber Global'),
  HouseChannel('TR', ChannelGenre.news, 'Bloomberg HT'),
  HouseChannel('TR', ChannelGenre.news, 'Ülke TV'),

  // TR, sports.
  HouseChannel('TR', ChannelGenre.sports, 'TRT Spor'),
  HouseChannel('TR', ChannelGenre.sports, 'TRT Spor Yıldız'),
  HouseChannel('TR', ChannelGenre.sports, 'A Spor'),
  HouseChannel('TR', ChannelGenre.sports, 'beIN SPORTS 1'),
  HouseChannel('TR', ChannelGenre.sports, 'beIN SPORTS 2'),
  HouseChannel('TR', ChannelGenre.sports, 'beIN SPORTS 3'),
  HouseChannel('TR', ChannelGenre.sports, 'beIN SPORTS 4'),
  HouseChannel('TR', ChannelGenre.sports, 'beIN SPORTS 5'),
  HouseChannel('TR', ChannelGenre.sports, 'S Sport'),
  HouseChannel('TR', ChannelGenre.sports, 'S Sport 2'),
  HouseChannel('TR', ChannelGenre.sports, 'Tivibu Spor'),

  // TR, kids.
  HouseChannel('TR', ChannelGenre.kids, 'TRT Çocuk'),
  HouseChannel('TR', ChannelGenre.kids, 'Minika Çocuk'),
  HouseChannel('TR', ChannelGenre.kids, 'Minika Go'),
  HouseChannel('TR', ChannelGenre.kids, 'Cartoon Network'),
  HouseChannel('TR', ChannelGenre.kids, 'Disney Channel'),

  // TR, documentaries.
  HouseChannel('TR', ChannelGenre.documentaries, 'TRT Belgesel'),
  HouseChannel('TR', ChannelGenre.documentaries, 'Discovery Channel'),
  HouseChannel('TR', ChannelGenre.documentaries, 'National Geographic'),
  HouseChannel('TR', ChannelGenre.documentaries, 'DMAX'),
  HouseChannel('TR', ChannelGenre.documentaries, 'TLC'),

  // BR, general.
  HouseChannel('BR', ChannelGenre.general, 'Globo', number: 1),
  HouseChannel('BR', ChannelGenre.general, 'SBT', number: 2),
  HouseChannel('BR', ChannelGenre.general, 'Record', number: 3),
  HouseChannel('BR', ChannelGenre.general, 'Band', number: 4),
  HouseChannel('BR', ChannelGenre.general, 'RedeTV!', number: 5),
  HouseChannel('BR', ChannelGenre.general, 'TV Cultura', number: 6),

  // BR, news.
  HouseChannel('BR', ChannelGenre.news, 'GloboNews'),
  HouseChannel('BR', ChannelGenre.news, 'CNN Brasil'),
  HouseChannel('BR', ChannelGenre.news, 'BandNews TV'),
  HouseChannel('BR', ChannelGenre.news, 'Record News'),
  HouseChannel('BR', ChannelGenre.news, 'Jovem Pan News'),

  // BR, sports.
  HouseChannel('BR', ChannelGenre.sports, 'SporTV'),
  HouseChannel('BR', ChannelGenre.sports, 'SporTV 2'),
  HouseChannel('BR', ChannelGenre.sports, 'SporTV 3'),
  HouseChannel('BR', ChannelGenre.sports, 'ESPN'),
  HouseChannel('BR', ChannelGenre.sports, 'ESPN 2'),
  HouseChannel('BR', ChannelGenre.sports, 'ESPN 3'),
  HouseChannel('BR', ChannelGenre.sports, 'ESPN 4'),
  HouseChannel('BR', ChannelGenre.sports, 'Premiere'),
  HouseChannel('BR', ChannelGenre.sports, 'Band Sports'),
  HouseChannel('BR', ChannelGenre.sports, 'Combate'),
  HouseChannel('BR', ChannelGenre.sports, 'CazéTV'),

  // BR, movies.
  HouseChannel('BR', ChannelGenre.movies, 'Telecine Premium'),
  HouseChannel('BR', ChannelGenre.movies, 'Telecine Action'),
  HouseChannel('BR', ChannelGenre.movies, 'Telecine Touch'),
  HouseChannel('BR', ChannelGenre.movies, 'Telecine Pipoca'),
  HouseChannel('BR', ChannelGenre.movies, 'Telecine Fun'),
  HouseChannel('BR', ChannelGenre.movies, 'Telecine Cult'),
  HouseChannel('BR', ChannelGenre.movies, 'HBO'),
  HouseChannel('BR', ChannelGenre.movies, 'HBO 2'),
  HouseChannel('BR', ChannelGenre.movies, 'HBO Family'),
  HouseChannel('BR', ChannelGenre.movies, 'Megapix'),
  HouseChannel('BR', ChannelGenre.movies, 'Cinemax'),
  HouseChannel('BR', ChannelGenre.movies, 'Space'),

  // BR, series.
  HouseChannel('BR', ChannelGenre.series, 'Universal TV'),
  HouseChannel('BR', ChannelGenre.series, 'Warner Channel'),
  HouseChannel('BR', ChannelGenre.series, 'AXN'),
  HouseChannel('BR', ChannelGenre.series, 'Sony'),
  HouseChannel('BR', ChannelGenre.series, 'TNT Séries'),

  // BR, kids.
  HouseChannel('BR', ChannelGenre.kids, 'Gloob'),
  HouseChannel('BR', ChannelGenre.kids, 'Discovery Kids'),
  HouseChannel('BR', ChannelGenre.kids, 'Cartoon Network'),
  HouseChannel('BR', ChannelGenre.kids, 'Nickelodeon'),
  HouseChannel('BR', ChannelGenre.kids, 'TV Rá-Tim-Bum'),

  // BR, documentaries.
  HouseChannel('BR', ChannelGenre.documentaries, 'Discovery Channel'),
  HouseChannel('BR', ChannelGenre.documentaries, 'History'),
  HouseChannel('BR', ChannelGenre.documentaries, 'Animal Planet'),

  // BR, entertainment.
  HouseChannel('BR', ChannelGenre.entertainment, 'Multishow'),
  HouseChannel('BR', ChannelGenre.entertainment, 'GNT'),
  HouseChannel('BR', ChannelGenre.entertainment, 'Canal Viva'),

  // US, general.
  HouseChannel('US', ChannelGenre.general, 'ABC', number: 1),
  HouseChannel('US', ChannelGenre.general, 'CBS', number: 2),
  HouseChannel('US', ChannelGenre.general, 'NBC', number: 3),
  HouseChannel('US', ChannelGenre.general, 'FOX', number: 4),
  HouseChannel('US', ChannelGenre.general, 'PBS', number: 5),
  HouseChannel('US', ChannelGenre.general, 'The CW', number: 6),
  HouseChannel('US', ChannelGenre.general, 'Telemundo'),
  HouseChannel('US', ChannelGenre.general, 'Univision'),

  // US, news.
  HouseChannel('US', ChannelGenre.news, 'CNN'),
  HouseChannel('US', ChannelGenre.news, 'Fox News'),
  HouseChannel('US', ChannelGenre.news, 'MSNBC'),
  HouseChannel('US', ChannelGenre.news, 'CNBC'),
  HouseChannel('US', ChannelGenre.news, 'Fox Business Network'),
  HouseChannel('US', ChannelGenre.news, 'Bloomberg TV'),
  HouseChannel('US', ChannelGenre.news, 'ABC News Live'),
  HouseChannel('US', ChannelGenre.news, 'C-SPAN'),

  // US, sports.
  HouseChannel('US', ChannelGenre.sports, 'ESPN'),
  HouseChannel('US', ChannelGenre.sports, 'ESPN2'),
  HouseChannel('US', ChannelGenre.sports, 'ESPNU'),
  HouseChannel('US', ChannelGenre.sports, 'ESPNews'),
  HouseChannel('US', ChannelGenre.sports, 'Fox Sports 1'),
  HouseChannel('US', ChannelGenre.sports, 'Fox Sports 2'),
  HouseChannel('US', ChannelGenre.sports, 'NFL Network'),
  HouseChannel('US', ChannelGenre.sports, 'NFL RedZone'),
  HouseChannel('US', ChannelGenre.sports, 'NBA TV'),
  HouseChannel('US', ChannelGenre.sports, 'MLB Network'),
  HouseChannel('US', ChannelGenre.sports, 'NHL Network'),
  HouseChannel('US', ChannelGenre.sports, 'Golf Channel'),
  HouseChannel('US', ChannelGenre.sports, 'Big Ten Network'),
  HouseChannel('US', ChannelGenre.sports, 'ACC Network'),
  HouseChannel('US', ChannelGenre.sports, 'SEC Network'),
  HouseChannel('US', ChannelGenre.sports, 'CBS Sports Network'),

  // US, movies.
  HouseChannel('US', ChannelGenre.movies, 'HBO'),
  HouseChannel('US', ChannelGenre.movies, 'HBO Comedy'),
  HouseChannel('US', ChannelGenre.movies, 'HBO Family'),
  HouseChannel('US', ChannelGenre.movies, 'HBO Signature'),
  HouseChannel('US', ChannelGenre.movies, 'HBO Zone'),
  HouseChannel('US', ChannelGenre.movies, 'Cinemax'),
  HouseChannel('US', ChannelGenre.movies, 'Showtime'),
  HouseChannel('US', ChannelGenre.movies, 'Starz'),
  HouseChannel('US', ChannelGenre.movies, 'MGM+'),
  HouseChannel('US', ChannelGenre.movies, 'TCM'),
  HouseChannel('US', ChannelGenre.movies, 'AMC'),
  HouseChannel('US', ChannelGenre.movies, 'FXM'),

  // US, series.
  HouseChannel('US', ChannelGenre.series, 'FX'),
  HouseChannel('US', ChannelGenre.series, 'FXX'),
  HouseChannel('US', ChannelGenre.series, 'TNT'),
  HouseChannel('US', ChannelGenre.series, 'TBS'),
  HouseChannel('US', ChannelGenre.series, 'USA Network'),
  HouseChannel('US', ChannelGenre.series, 'Syfy'),
  HouseChannel('US', ChannelGenre.series, 'Paramount Network'),
  HouseChannel('US', ChannelGenre.series, 'Lifetime'),
  HouseChannel('US', ChannelGenre.series, 'Hallmark Channel'),

  // US, kids.
  HouseChannel('US', ChannelGenre.kids, 'Disney Channel'),
  HouseChannel('US', ChannelGenre.kids, 'Disney Junior'),
  HouseChannel('US', ChannelGenre.kids, 'Disney XD'),
  HouseChannel('US', ChannelGenre.kids, 'Nickelodeon'),
  HouseChannel('US', ChannelGenre.kids, 'Nick Jr.'),
  HouseChannel('US', ChannelGenre.kids, 'Cartoon Network'),
  HouseChannel('US', ChannelGenre.kids, 'PBS Kids'),

  // US, documentaries.
  HouseChannel('US', ChannelGenre.documentaries, 'Discovery Channel'),
  HouseChannel('US', ChannelGenre.documentaries, 'History'),
  HouseChannel('US', ChannelGenre.documentaries, 'National Geographic'),
  HouseChannel('US', ChannelGenre.documentaries, 'Animal Planet'),
  HouseChannel('US', ChannelGenre.documentaries, 'Smithsonian Channel'),
  HouseChannel('US', ChannelGenre.documentaries, 'A&E'),
  HouseChannel('US', ChannelGenre.documentaries, 'Investigation Discovery'),

  // US, entertainment.
  HouseChannel('US', ChannelGenre.entertainment, 'Food Network'),
  HouseChannel('US', ChannelGenre.entertainment, 'HGTV'),
  HouseChannel('US', ChannelGenre.entertainment, 'TLC'),
  HouseChannel('US', ChannelGenre.entertainment, 'Bravo'),
  HouseChannel('US', ChannelGenre.entertainment, 'E!'),
  HouseChannel('US', ChannelGenre.entertainment, 'Comedy Central'),
  HouseChannel('US', ChannelGenre.entertainment, 'Freeform'),

  // CA, general.
  HouseChannel('CA', ChannelGenre.general, 'CBC', number: 1),
  HouseChannel('CA', ChannelGenre.general, 'CTV', number: 2),
  HouseChannel('CA', ChannelGenre.general, 'Global', number: 3),
  HouseChannel('CA', ChannelGenre.general, 'Citytv', number: 4),
  HouseChannel('CA', ChannelGenre.general, 'TVO'),

  // CA, news.
  HouseChannel('CA', ChannelGenre.news, 'CBC News Network'),
  HouseChannel('CA', ChannelGenre.news, 'CTV News Channel'),
  HouseChannel('CA', ChannelGenre.news, 'CP24'),

  // CA, sports.
  HouseChannel('CA', ChannelGenre.sports, 'TSN1'),
  HouseChannel('CA', ChannelGenre.sports, 'TSN2'),
  HouseChannel('CA', ChannelGenre.sports, 'TSN3'),
  HouseChannel('CA', ChannelGenre.sports, 'TSN4'),
  HouseChannel('CA', ChannelGenre.sports, 'TSN5'),
  HouseChannel('CA', ChannelGenre.sports, 'Sportsnet One'),
  HouseChannel('CA', ChannelGenre.sports, 'Sportsnet Ontario'),
  HouseChannel('CA', ChannelGenre.sports, 'Sportsnet East'),
  HouseChannel('CA', ChannelGenre.sports, 'Sportsnet West'),
  HouseChannel('CA', ChannelGenre.sports, 'Sportsnet Pacific'),

  // CA, movies.
  HouseChannel('CA', ChannelGenre.movies, 'Crave 1'),
  HouseChannel('CA', ChannelGenre.movies, 'Crave 2'),
  HouseChannel('CA', ChannelGenre.movies, 'Crave 3'),
  HouseChannel('CA', ChannelGenre.movies, 'Crave 4'),

  // CA, kids.
  HouseChannel('CA', ChannelGenre.kids, 'Treehouse'),
  HouseChannel('CA', ChannelGenre.kids, 'YTV'),
  HouseChannel('CA', ChannelGenre.kids, 'Family Channel'),

  // CA, documentaries.
  HouseChannel('CA', ChannelGenre.documentaries, 'Discovery Channel'),
  HouseChannel('CA', ChannelGenre.documentaries, 'History'),
];

/// Variants of names found in real lists, by country: the key of the
/// variant (`nameKey`), then the dictionary name it stands for. They are
/// those of the prototype (`ALIASES` in `outils/rangement/rangement.py`):
/// a test checks it.
const houseAliases = <String, Map<String, String>>{
  'FR': {
    '13emerue': '13e Rue',
    '13emeruee': '13e Rue',
    'nationalgeo': 'National Geographic',
    'rmcsports1': 'RMC Sport 1',
    'rmcsports2': 'RMC Sport 2',
    'rmcsports3': 'RMC Sport 3',
    'rmcsports4': 'RMC Sport 4',
    'canalplus360': 'Canal+ Sport 360',
    'canalpluscinema': 'Canal+ Cinéma(s)',
    'franceinfo': 'franceinfo',
    'bfmtv': 'BFMTV',
    'tv5monde': 'TV5Monde',
    'euronewsfrench': 'Euronews',
    'i24news': 'i24NEWS',
    'lcp100': 'LCP',
    'piwiplus': 'Piwi+',
    'cineplusoocs': 'Ciné+ OCS',
    'ocsgeants': 'OCS Géants',
    'sciencetvie': 'Science & Vie TV',
    'toutelhistoire': "Toute l'Histoire",
    'ushuaiatv': 'Ushuaïa TV',
    'ushuaia': 'Ushuaïa TV',
    'comedieplus': 'Comédie+',
    'nickelodeon': 'Nickelodeon',
    'nickelodeonjunior': 'Nickelodeon Junior',
    'nickelodeonteen': 'Nickelodeon Teen',
    'planeteplus': 'Planète+',
    'planetepluscrime': 'Planète+ Crime',
    'planeteplusaventure': 'Planète+ Aventure',
    'rmcdecouverte': 'RMC Découverte',
    'mtvfrance': 'MTV',
    'scifi': 'Syfy',
    'tf1seriesfilm': 'TF1 Séries Films',
    'tcmcinema': 'TCM Cinéma',
    'lequipe': 'L’Équipe',
    'publicsenat': 'Public Sénat',
  },
  'GB': {
    'bbc1': 'BBC One',
    'bbc2': 'BBC Two',
    'bbctwoengland': 'BBC Two',
    'bbc3': 'BBC Three',
    'bbc3cbbc': 'BBC Three',
    'bbc4': 'BBC Four',
    'bbc4cbeebies': 'BBC Four',
    'itv': 'ITV1',
    'dave': 'U&Dave',
    'drama': 'U&Drama',
    'yesterday': 'U&Yesterday',
    'gold': 'U&Gold',
    'alibi': 'U&Alibi',
    'w': 'U&W',
    'tntsport1': 'TNT Sports 1',
    'tntsport2': 'TNT Sports 2',
    'tntsport3': 'TNT Sports 3',
    'tntsport4': 'TNT Sports 4',
    'skysportsnflaction': 'Sky Sports Action',
    'racinguk': 'Racing TV',
    'natgeo': 'National Geographic',
    'natgeographic': 'National Geographic',
  },
  'DE': {
    'pro7': 'ProSieben',
    'pro7maxx': 'ProSieben MAXX',
    'rtl2': 'RTLZWEI',
    'rtlii': 'RTLZWEI',
    'rtliizwei': 'RTLZWEI',
    'natgeo': 'National Geographic',
    'brfernsehensud': 'BR Fernsehen',
    'mdr': 'MDR Fernsehen',
    'ndr': 'NDR Fernsehen',
    'rbbberlin': 'rbb Fernsehen',
    'swr': 'SWR Fernsehen',
    'wdr': 'WDR Fernsehen',
  },
  'IT': {
    '20': '20 Mediaset',
    'la5mediaset': 'La5',
    'mediasetiris': 'Iris',
    'skyseries': 'Sky Serie',
    'discoveryk2': 'K2',
    'discoveryrealtime': 'Real Time',
  },
  'ES': {
    'atresseries': 'Atreseries',
    'factoriadeficcion': 'FDF',
    'canal24horas': '24 Horas',
    'clantve': 'Clan',
    'canalodisea': 'Odisea',
    'natgeo': 'National Geographic',
    'natgeographic': 'National Geographic',
    'canalsura': 'Canal Sur',
    'canalsurandalucia': 'Canal Sur',
    'tvgalicia': 'TVG',
    'tv3cat': 'TV3',
    'paramountchannel': 'Paramount Network',
  },
  'PT': {
    'star': 'Star Channel',
    'canalpanda': 'Panda',
    'discovery': 'Discovery Channel',
    'natgeo': 'National Geographic',
    'rtpnoticias': 'RTP3',
  },
  'NL': {
    'veronicadisneyxd': 'Veronica',
    'npopolitieknieuws': 'NPO Politiek en Nieuws',
    'historychannel': 'History',
    'natgeo': 'National Geographic',
  },
  'SE': {'natgeo': 'National Geographic'},
  'NO': {
    'tv2': 'TV 2 Direkte',
    'tv2norge': 'TV 2 Direkte',
    'tv2sportpremium1': 'TV 2 Sport Premium',
    'tv2nyhetskanalen': 'TV 2 Nyheter',
    'natgeo': 'National Geographic',
  },
  'PL': {
    'hbo1': 'HBO',
    'tvnfabula': 'TVN Fabuła',
    'discovery': 'Discovery Channel',
    'animalplane': 'Animal Planet',
  },
  'GR': {
    'ept1': 'ERT1',
    'ept2': 'ERT2',
    'ept3': 'ERT3',
    'eptnews': 'ERT News',
    'openbeyond': 'Open',
    'novasport1': 'Novasports 1',
    'novasport2': 'Novasports 2',
    'novasport3': 'Novasports 3',
    'novasport4': 'Novasports 4',
    'novasport5': 'Novasports 5',
    'novasport6': 'Novasports 6',
    'novasportprime': 'Novasports Prime',
    'novasportnews': 'Novasports News',
  },
  'TR': {
    'nowtv': 'NOW',
    'foxtv': 'NOW',
    'trtsporyildiz': 'TRT Spor Yıldız',
    'discovery': 'Discovery Channel',
    'natgeo': 'National Geographic',
  },
  'BR': {
    'globorj': 'Globo',
    'bandsp': 'Band',
    'sportv1': 'SporTV',
    'premiereclubes': 'Premiere',
    'universalchannel': 'Universal TV',
    'historychannel': 'History',
    'viva': 'Canal Viva',
    'bandnews': 'BandNews TV',
  },
  'US': {
    'abc07wabcnewyork': 'ABC',
    'cbs02wcbsnewyork': 'CBS',
    'nbc04wnbcnewyork': 'NBC',
    'fox05wnywnewyork': 'FOX',
    'pbs13wnetnewyork': 'PBS',
    'cw11pixwpixnewyork': 'The CW',
    'foxbusiness': 'Fox Business Network',
    'bloomberg': 'Bloomberg TV',
    'cspan1': 'C-SPAN',
    'hboeast': 'HBO',
    'hbocomedyeast': 'HBO Comedy',
    'hbosignatureeast': 'HBO Signature',
    'cinemaxeast': 'Cinemax',
    'showtimeeast': 'Showtime',
    'starzeast': 'Starz',
    'mgmpluseast': 'MGM+',
    'fxxeast': 'FXX',
    'tnteast': 'TNT',
    'tbseast': 'TBS',
    'syfyeast': 'Syfy',
    'nickelodeoneast': 'Nickelodeon',
    'nickjreast': 'Nick Jr.',
    'cartoonnetworkeast': 'Cartoon Network',
    'disneyjunioreast': 'Disney Junior',
    'discoverychanneleast': 'Discovery Channel',
    'smithsonianchanneleast': 'Smithsonian Channel',
    'idinvestigationdiscovery': 'Investigation Discovery',
    'hgtveast': 'HGTV',
    'tlceast': 'TLC',
    'bravoeast': 'Bravo',
    'freeformeast': 'Freeform',
    'eentertainmenteast': 'E!',
    'comedycentraleast': 'Comedy Central',
  },
  'CA': {
    'cbctelevision': 'CBC',
    'cbctoronto': 'CBC',
    'cbctorontoon': 'CBC',
    'ctvtoronto': 'CTV',
    'globaltoronto': 'Global',
    'citytoronto': 'Citytv',
    'cp24news': 'CP24',
    'ytveast': 'YTV',
    'discoverycanada': 'Discovery Channel',
    'historychannel': 'History',
  },
};

/// The channels that [country] numbers, by number: the TNT in France, 1 to
/// 25. « Mes chaînes » begins with them. Empty for a country that the
/// dictionary does not number.
List<HouseChannel> countryNumbering(String country) =>
    _numbering[country] ?? const [];

/// The numbered channels of the dictionary, by country and number.
final Map<String, List<HouseChannel>> _numbering = () {
  final byCountry = <String, List<HouseChannel>>{};
  for (final channel in houseChannels) {
    if (channel.number != null) {
      (byCountry[channel.country] ??= []).add(channel);
    }
  }
  for (final channels in byCountry.values) {
    channels.sort((a, b) => a.number!.compareTo(b.number!));
  }
  return byCountry;
}();

/// Pay channels among the most watched in each country, suggested for
/// « Mes chaînes » after its numbered channels, in this order: the
/// screens show those that the provider has, nine at most.
const myChannelsSuggestions = <String, List<String>>{
  'FR': [
    'Canal+',
    'beIN SPORTS 1',
    'Ciné+ Premier',
    'TCM Cinéma',
    'Série Club',
    'Planète+',
    'Paris Première',
    'RMC Sport 1',
    'Eurosport 1',
    'Canal+ Sport',
    'OCS Max',
    'Eurosport 2',
  ],
  'QC': [
    'RDS',
    'TVA Sports',
    'LCN',
    'ICI RDI',
    'Super Écran 1',
    'Séries+',
    'Z',
    'Canal D',
    'Historia',
    'Canal Vie',
  ],
  'GB': [
    'Sky Sports Premier League',
    'Sky Sports Football',
    'Sky Atlantic',
    'Sky Cinema Premiere',
    'TNT Sports 1',
    'Sky News',
    'Sky Showcase',
    'Sky Max',
    'Sky Sports F1',
    'Sky Cinema Hits',
    'Sky History',
    'Sky Comedy',
  ],
  'DE': [
    'Sky Sport Bundesliga',
    'Sky Cinema Premieren',
    'Sky Atlantic',
    'Sky Sport Premier League',
    'DAZN 1',
    'Sky One',
    'n-tv',
    'Eurosport 1',
    'Sky Sport F1',
    'Warner TV Serie',
    'Sky Krimi',
    'Sport1',
  ],
  'IT': [
    'Sky Sport Uno',
    'Sky Cinema Uno',
    'Sky Atlantic',
    'Sky Sport Calcio',
    'Sky Uno',
    'Sky TG24',
    'Sky Serie',
    'Sky Cinema Due',
    'Sky Sport F1',
    'Rai Sport',
    'Eurosport 1',
    'Sky Investigation',
  ],
  'ES': [
    'M+ LaLiga',
    'M+ Vamos',
    'M+ Estrenos',
    'DAZN LaLiga',
    'M+ Series',
    'Teledeporte',
    '24 Horas',
    'Eurosport 1',
    'AXN',
    'TNT',
    'M+ Acción',
    'Calle 13',
  ],
  'PT': [
    'Sport TV1',
    'Sport TV2',
    'SIC Notícias',
    'CNN Portugal',
    'RTP3',
    'TVCine Top',
    'Benfica TV',
    'Star Channel',
    'AXN',
    'Hollywood',
    'TVCine Edition',
    'Eurosport 1',
  ],
  'NL': [
    'Ziggo Sport',
    'ESPN',
    'Film1 Premiere',
    'NPO Politiek en Nieuws',
    'Comedy Central',
    'Discovery Channel',
    'BBC First',
    'Ziggo Sport 2',
    'ESPN 2',
    'National Geographic',
    'Film1 Action',
    'Eurosport 1',
  ],
  'SE': [
    'TV4 Sportkanalen',
    'TV4 Fotboll',
    'Viaplay Sport',
    'TV4 Film',
    'TV4 Hits',
    'TV3 Sport',
    'Viasat Sport',
    'TV4 Fakta',
    'Discovery Channel',
    'Eurosport 1',
    'National Geographic',
    'Disney Channel',
  ],
  'DK': [
    'TV 2 News',
    'TV3+',
    'TV 2 Sport',
    'TV 2 Charlie',
    'TV 2 Fri',
    'TV3 Sport',
    'Viasat Sport',
    'DR Ramasjang',
    'Discovery Channel',
    'Eurosport 1',
  ],
  'NO': [
    'TV 2 Nyheter',
    'TV 2 Sport 1',
    'TV 2 Sport 2',
    'TV 2 Zebra',
    'TV 2 Livsstil',
    'FEM',
    'MAX',
    'Viasat Sport 1',
    'NRK Super',
    'Discovery Channel',
    'Eurosport N',
  ],
  'PL': [
    'TVN24',
    'Polsat News',
    'TVP Info',
    'TVP Sport',
    'Polsat Sport 1',
    'Canal+ Sport',
    'TVN 7',
    'Polsat 2',
    'HBO',
    'Canal+ Premium',
    'Eleven Sports 1',
    'Discovery Channel',
  ],
  'GR': [
    'ERT News',
    'Novasports Prime',
    'Novasports 1',
    'Novacinema 1',
    'Action 24',
    'Novacinema 2',
    'Novasports 2',
    'ERT Kids',
  ],
  'TR': [
    'NTV',
    'CNN Türk',
    'Habertürk',
    'TRT Haber',
    'TRT Spor',
    'beIN SPORTS 1',
    'A Spor',
    'S Sport',
    'TRT Belgesel',
    'TRT Çocuk',
    'Halk TV',
    'TRT 2',
  ],
  'BR': [
    'GloboNews',
    'SporTV',
    'CNN Brasil',
    'Premiere',
    'Telecine Premium',
    'ESPN',
    'Multishow',
    'HBO',
    'GNT',
    'BandNews TV',
    'Gloob',
    'Discovery Channel',
  ],
  'US': [
    'CNN',
    'Fox News',
    'ESPN',
    'HBO',
    'TNT',
    'NFL Network',
    'AMC',
    'USA Network',
    'Discovery Channel',
    'Food Network',
    'History',
    'Comedy Central',
  ],
  'CA': [
    'CBC News Network',
    'CTV News Channel',
    'TSN1',
    'Sportsnet One',
    'Crave 1',
    'CP24',
    'TSN2',
    'Discovery Channel',
    'History',
    'YTV',
  ],
};
