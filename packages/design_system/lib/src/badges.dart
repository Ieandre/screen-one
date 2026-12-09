import 'package:flutter/widgets.dart';
import 'package:screen_one_design_system/src/colors.dart';
import 'package:screen_one_design_system/src/icons/icons.dart';
import 'package:screen_one_design_system/src/shapes.dart';
import 'package:screen_one_design_system/src/text.dart';

/// The badges of a version, outlined: « 4K », « HDR », « VF ».
class VersionBadges extends StatelessWidget {
  /// A badge for each of [labels], in their order.
  const new(this.labels, {super.key});

  /// What the badges say.
  final List<String> labels;

  static const _gap = 10.0;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: _gap,
    runSpacing: _gap,
    children: [
      for (final label in labels)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
          decoration: BoxDecoration(
            border: Border.all(color: ScreenOneColors.badgeEdge, width: 1.5),
            borderRadius: BorderRadius.circular(ScreenOneRadius.badge),
          ),
          child: Text(label, style: ScreenOnePictureText.badge),
        ),
    ],
  );
}

/// The rating of a title, well in view: a champagne star, the [score], and
/// a [detail]: « ★ 8,0 sur 10 · 5 903 votes ».
class RatingLine extends StatelessWidget {
  /// The rating [score], followed by [detail] if any.
  const new({required this.score, this.detail, super.key});

  /// The score: « 8,0 ».
  final String score;

  /// After the score: « sur 10 · 5 903 votes ».
  final String? detail;

  static const _gap = 8.0;
  static const _star = 24.0;

  @override
  Widget build(BuildContext context) {
    final detail = this.detail;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: _gap,
      children: [
        const ScreenOneIcon(
          ScreenOneIcons.star,
          size: _star,
          color: ScreenOneColors.champagne,
        ),
        Text(score, style: ScreenOnePictureText.rating),
        if (detail != null)
          Text(detail, style: ScreenOnePictureText.ratingDetail),
      ],
    );
  }
}
