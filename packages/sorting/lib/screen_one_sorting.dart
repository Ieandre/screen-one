/// Channel sorting, clean titles and badges of Screen One.
library;

export 'src/categories.dart' show Continent, Regions, continents;
export 'src/channel_sorting.dart'
    show SortingResult, SortingSummary, sortChannels;
export 'src/data/house_channels.dart'
    show HouseChannel, countryNumbering, myChannelsSuggestions;
export 'src/examples.dart' show maxExampleEntries, pickExamples;
export 'src/matches.dart' show MatchClocks;
export 'src/references.dart' show ReferenceChannel, ReferenceChannels;
export 'src/text.dart' show nameKey, simplify;
export 'src/title_genres.dart' show genresOf;
export 'src/title_matching.dart'
    show
        TitleMatch,
        bestMatch,
        minimumMatchConfidence,
        minimumSimilarity,
        sameWork;
export 'src/titles.dart' show cleanTitle, titleKeyOf;
export 'src/works.dart' show groupMovies, groupSeries;
