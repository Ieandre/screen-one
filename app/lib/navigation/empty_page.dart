import 'package:flutter/widgets.dart';

/// A page still to be built: nothing in it, but it can be selected, so that
/// the remote goes from it to the menu and back.
class EmptyPage extends StatelessWidget {
  /// An empty page.
  const new({super.key});

  @override
  Widget build(BuildContext context) =>
      const Focus(autofocus: true, child: SizedBox.expand());
}
