import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sources/src/xmltv/xmltv_values.dart';
import 'package:xml/xml_events.dart';

/// Reads a TV guide in the XMLTV format, one event at a time.
///
/// A provider's guide can weigh 80 MB: it is never held whole, and only the
/// channels and programs asked for are kept (DECISIONS.md, point 3).
///
/// - Programs that end before `from` or start at `until` or later are left
///   out.
/// - Channels and programs of a channel that `keepChannel` refuses are left
///   out.
/// - Programs without a channel, a valid start or a title are skipped and
///   counted in [skipped].
final class XmltvReader {
  /// Creates a reader that keeps the programs between `from` and `until`.
  new({required this._from, required this._until, this._keepChannel});

  final DateTime _from;
  final DateTime _until;
  final bool Function(String channelId)? _keepChannel;

  /// Number of programs that could not be read.
  int get skipped => _skipped;
  var _skipped = 0;

  /// Number of elements open around the current event.
  var _depth = 0;

  /// While an element is skipped, the depth to come back to.
  int? _skipTo;
  var _sawRoot = false;
  var _rootClosed = false;

  _ChannelDraft? _channel;
  _ProgramDraft? _program;

  /// Name of the element being read inside a channel or a program.
  String? _field;
  String? _fieldSystem;
  final _text = StringBuffer();

  /// Reads [events], and returns the channels and programs they complete.
  ///
  /// Throws a [FormatException] when the data is not an XMLTV guide.
  List<GuideItem> add(List<XmlEvent> events) {
    final items = <GuideItem>[];
    for (final event in events) {
      switch (event) {
        case XmlStartElementEvent():
          _start(event, items);
        case XmlEndElementEvent():
          _end(items);
        case XmlTextEvent(:final value) || XmlCDATAEvent(:final value):
          if (_field != null && _skipTo == null) _text.write(value);
        default:
        // Declarations, comments and doctypes carry nothing.
      }
    }
    return items;
  }

  /// Checks that the data read was a whole guide.
  void close() {
    if (!_sawRoot) throw const FormatException('Not an XMLTV guide.');
    if (!_rootClosed) throw const FormatException('Truncated XMLTV guide.');
  }

  void _start(XmlStartElementEvent event, List<GuideItem> items) {
    final level = _depth;
    if (!event.isSelfClosing) _depth++;
    if (_skipTo != null) return;
    switch (level) {
      case 0:
        if (_sawRoot) {
          // Anything after the guide is left out.
          _skip(event);
          return;
        }
        if (event.name != 'tv') {
          throw const FormatException('Not an XMLTV guide.');
        }
        _sawRoot = true;
      case 1:
        _startItem(event);
        if (event.isSelfClosing) _endItem(items);
      case 2:
        _startField(event);
        if (event.isSelfClosing) _endField();
    }
  }

  void _end(List<GuideItem> items) {
    if (_depth == 0) return; // A stray end tag.
    _depth--;
    if (_skipTo != null) {
      if (_depth == _skipTo) _skipTo = null;
      return;
    }
    switch (_depth) {
      case 0:
        _rootClosed = true;
      case 1:
        _endItem(items);
      case 2:
        _endField();
    }
  }

  void _startItem(XmlStartElementEvent event) {
    switch (event.name) {
      case 'channel':
        final id = _attribute(event, 'id');
        if (id != null && (_keepChannel?.call(id) ?? true)) {
          _channel = _ChannelDraft(id);
          return;
        }
      case 'programme':
        _program = _programDraft(event);
        if (_program != null) return;
    }
    _skip(event);
  }

  _ProgramDraft? _programDraft(XmlStartElementEvent event) {
    final channelId = _attribute(event, 'channel');
    final start = readXmltvTime(_attribute(event, 'start') ?? '');
    if (channelId == null || start == null) {
      _skipped++;
      return null;
    }
    final stop = readXmltvTime(_attribute(event, 'stop') ?? '');
    final end = stop != null && stop.isAfter(start) ? stop : null;
    final inWindow = (end ?? start).isAfter(_from) && start.isBefore(_until);
    if (!inWindow || !(_keepChannel?.call(channelId) ?? true)) return null;
    return _ProgramDraft(channelId, start, end);
  }

  void _endItem(List<GuideItem> items) {
    if (_channel case final channel?) {
      items.add(
        GuideChannel(id: channel.id, names: channel.names, logo: channel.logo),
      );
    } else if (_program case final program?) {
      final title = program.title;
      if (title == null) {
        _skipped++;
      } else {
        items.add(program.build(title));
      }
    }
    _channel = null;
    _program = null;
  }

  void _startField(XmlStartElementEvent event) {
    _field = event.name;
    _fieldSystem = _attribute(event, 'system');
    _text.clear();
    final icon = event.name == 'icon'
        ? readWebAddress(_attribute(event, 'src'))
        : null;
    if (_channel case final channel?) {
      channel.logo ??= icon;
    } else if (_program case final program?) {
      program.image ??= icon;
      if (event.name == 'new' || event.name == 'premiere') {
        program.isNew = true;
      }
    }
  }

  void _endField() {
    final text = _text.toString().trim();
    _text.clear();
    final field = _field;
    _field = null;
    if (text.isEmpty) return;
    if (_channel case final channel?) {
      if (field == 'display-name' && !channel.names.contains(text)) {
        channel.names.add(text);
      }
    } else if (_program case final program?) {
      program.read(field, text, _fieldSystem);
    }
  }

  void _skip(XmlStartElementEvent event) {
    if (!event.isSelfClosing) _skipTo = _depth - 1;
  }
}

String? _attribute(XmlStartElementEvent event, String name) {
  for (final attribute in event.attributes) {
    if (attribute.name == name) {
      final value = attribute.value.trim();
      return value.isEmpty ? null : value;
    }
  }
  return null;
}

final class _ChannelDraft {
  new(this.id);

  final String id;
  final names = <String>[];
  Uri? logo;
}

final class _ProgramDraft {
  new(this.channelId, this.start, this.end);

  final String channelId;
  final DateTime start;
  final DateTime? end;
  String? title;
  String? subtitle;
  String? description;
  final categories = <String>[];
  int? season;
  int? episode;
  int? year;
  String? rating;
  bool isNew = false;
  Uri? image;

  /// Reads the text of the element [field]. The first value of each field
  /// wins: guides give the main language first.
  void read(String? field, String text, String? system) {
    switch (field) {
      case 'title':
        title ??= text;
      case 'sub-title':
        subtitle ??= text;
      case 'desc':
        description ??= text;
      case 'category':
        if (!categories.contains(text)) categories.add(text);
      case 'episode-num':
        final (newSeason, newEpisode) = readEpisode(text, system);
        season ??= newSeason;
        episode ??= newEpisode;
      case 'date':
        year ??= readYear(text);
      case 'rating':
        rating ??= text;
      case 'image':
        image ??= readWebAddress(text);
    }
  }

  GuideProgram build(String title) => GuideProgram(
    channelId: channelId,
    start: start,
    end: end,
    title: title,
    subtitle: subtitle,
    description: description,
    categories: categories,
    season: season,
    episode: episode,
    year: year,
    rating: rating,
    isNew: isNew,
    image: image,
  );
}
