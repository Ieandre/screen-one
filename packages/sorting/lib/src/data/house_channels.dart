import 'package:screen_one_core/screen_one_core.dart';

/// A main channel of a country, as the house dictionary knows it.
final class HouseChannel {
  /// Creates an entry of the dictionary.
  const new(this.country, this.genre, this.name, {this.tnt});

  /// The country, as the sorting writes it.
  final String country;

  /// Its genre: the dictionary is the surest source of it.
  final ChannelGenre genre;

  /// Its official name, as the screens show it.
  final String name;

  /// Its number on French digital terrestrial television, if any.
  final int? tnt;
}

/// The house dictionary: the main channels of the countries that the
/// sorting knows best, with their official name, genre and TNT number.
///
/// It comes before the provider's categories to set the genre. A later
/// entry replaces an earlier one with the same country and name key.
const houseChannels = <HouseChannel>[
  // FR, general.
  HouseChannel('FR', ChannelGenre.general, 'TF1', tnt: 1),
  HouseChannel('FR', ChannelGenre.general, 'France 2', tnt: 2),
  HouseChannel('FR', ChannelGenre.general, 'France 3', tnt: 3),
  HouseChannel('FR', ChannelGenre.general, 'France 4', tnt: 4),
  HouseChannel('FR', ChannelGenre.general, 'France 5', tnt: 5),
  HouseChannel('FR', ChannelGenre.general, 'M6', tnt: 6),
  HouseChannel('FR', ChannelGenre.general, 'Arte', tnt: 7),
  HouseChannel('FR', ChannelGenre.general, 'W9', tnt: 9),
  HouseChannel('FR', ChannelGenre.general, 'TMC', tnt: 10),
  HouseChannel('FR', ChannelGenre.general, 'TFX', tnt: 11),
  HouseChannel('FR', ChannelGenre.general, 'T18', tnt: 18),
  HouseChannel('FR', ChannelGenre.general, 'Novo19', tnt: 19),
  HouseChannel('FR', ChannelGenre.general, '6ter', tnt: 22),
  HouseChannel('FR', ChannelGenre.general, 'RMC Story', tnt: 23),
  HouseChannel('FR', ChannelGenre.general, 'Canal+'),

  // FR, news.
  HouseChannel('FR', ChannelGenre.news, 'BFMTV', tnt: 13),
  HouseChannel('FR', ChannelGenre.news, 'CNews', tnt: 14),
  HouseChannel('FR', ChannelGenre.news, 'LCI', tnt: 15),
  HouseChannel('FR', ChannelGenre.news, 'franceinfo', tnt: 16),
  HouseChannel('FR', ChannelGenre.news, 'LCP', tnt: 8),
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
  HouseChannel('FR', ChannelGenre.sports, 'L’Équipe', tnt: 21),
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
  HouseChannel('FR', ChannelGenre.series, 'TF1 Séries Films', tnt: 20),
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
  HouseChannel('FR', ChannelGenre.kids, 'Gulli', tnt: 12),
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
  HouseChannel('FR', ChannelGenre.documentaries, 'RMC Découverte', tnt: 24),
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
  HouseChannel('FR', ChannelGenre.music, 'CStar', tnt: 17),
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
  HouseChannel('FR', ChannelGenre.entertainment, 'RMC Life', tnt: 25),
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
  HouseChannel('QC', ChannelGenre.general, 'ICI Radio-Canada Télé'),
  HouseChannel('QC', ChannelGenre.general, 'TVA'),
  HouseChannel('QC', ChannelGenre.general, 'Noovo'),
  HouseChannel('QC', ChannelGenre.general, 'Télé-Québec'),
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
];

/// The channels of French digital terrestrial television (TNT), by their
/// number, 1 to 25: « Mes chaînes » begins with them.
final List<HouseChannel> frenchTnt = [
  for (final channel in houseChannels)
    if (channel.country == 'FR' && channel.tnt != null) channel,
]..sort((a, b) => a.tnt!.compareTo(b.tnt!));

/// French pay channels among the most watched, suggested for « Mes
/// chaînes » after the TNT, in this order: the screens show those that
/// the provider has, nine at most.
const myChannelsSuggestions = [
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
];
