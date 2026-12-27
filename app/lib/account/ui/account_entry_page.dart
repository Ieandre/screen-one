import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/account/state/account_access.dart';
import 'package:screen_one/account/state/device_account.dart';
import 'package:screen_one/account/ui/account_arrival.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/navigation/go_back.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// What an [AccountEntryPage] is for.
enum AccountTask {
  /// « Se connecter ».
  signIn,

  /// « Créer un compte ».
  create,

  /// « Changer le mot de passe ».
  changePassword,

  /// « Supprimer mon compte ».
  delete,
}

enum _Field { email, password, next }

/// The account on a computer, typed with its keyboard: signing in and
/// creating an account, side by side; or changing its password, or deleting
/// it, from the settings.
class AccountEntryPage extends ConsumerStatefulWidget {
  /// The screen of [task], opened from [from].
  const new({required this.from, required this.task, super.key});

  /// Where it was opened from.
  final AccountFrom from;

  /// What it is for, at first.
  final AccountTask task;

  @override
  ConsumerState<AccountEntryPage> createState() => _AccountEntryPageState();
}

class _AccountEntryPageState extends ConsumerState<AccountEntryPage>
    with AccountArrival {
  final Map<_Field, TextEditingController> _typed = {
    for (final field in _Field.values) field: TextEditingController(),
  };
  final Map<_Field, FocusNode> _nodes = {
    for (final field in _Field.values) field: FocusNode(),
  };

  late AccountTask _task = widget.task;

  static const _longest = 256;

  @override
  AccountFrom get from => widget.from;

  List<_Field> get _fields => switch (_task) {
    AccountTask.signIn ||
    AccountTask.create => const [_Field.email, _Field.password],
    AccountTask.changePassword => const [_Field.password, _Field.next],
    AccountTask.delete => const [_Field.password],
  };

  /// Whether the password typed in [field] is a new one.
  bool _chosen(_Field field) =>
      field == _Field.next ||
      (field == _Field.password && _task == AccountTask.create);

  @override
  void initState() {
    super.initState();
    _nodes[_fields.first]!.requestFocus();
  }

  @override
  void dispose() {
    for (final typed in _typed.values) {
      typed.dispose();
    }
    for (final node in _nodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  String _of(_Field field) => _typed[field]!.text;

  void _missing(_Field field, String message) {
    say(message);
    _nodes[field]!.requestFocus();
  }

  /// Whether what is typed can be sent; else says what is missing.
  bool _complete(AppLocalizations text) {
    for (final field in _fields) {
      final value = _of(field);
      if (value.trim().isEmpty) {
        _missing(
          field,
          field == _Field.email
              ? text.accountEmailMissing
              : text.accountPasswordMissing,
        );
        return false;
      }
      if (_chosen(field) && value.length < accountPasswordMinLength) {
        _missing(field, text.accountPasswordShort(accountPasswordMinLength));
        return false;
      }
    }
    return true;
  }

  Future<void> _send(AppLocalizations text) async {
    if (!_complete(text)) return;
    final access = ref.read(accountAccessProvider.notifier);
    final account = ref.read(deviceAccountProvider.notifier);
    final email = _of(_Field.email);
    final password = _of(_Field.password);
    switch (_task) {
      case AccountTask.signIn:
        await arrive(() => access.signIn(email, password));
      case AccountTask.create:
        await arrive(() => access.create(email, password));
      case AccountTask.changePassword:
        final done = await ask(
          () =>
              account.changePassword(current: password, next: _of(_Field.next)),
          wrong: text.accountWrongPassword,
        );
        if (done && mounted) context.pop(text.settingsAccountChanged);
      case AccountTask.delete:
        final done = await ask(
          () => account.delete(password),
          wrong: text.accountWrongPassword,
        );
        if (done && mounted) context.pop(text.settingsAccountDeleted);
    }
  }

  Future<void> _sendLink(AppLocalizations text) async {
    final email = _of(_Field.email).trim();
    if (email.isEmpty) {
      _missing(_Field.email, text.accountEmailMissing);
      return;
    }
    final sent = await ask(
      () => ref
          .read(accountServiceProvider)
          .sendPasswordLink(email, language: text.localeName),
    );
    if (sent) say(text.accountLinkSent(email));
  }

  void _show(AccountTask task) {
    setState(() => _task = task);
    _nodes[_Field.email]!.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final signing = _task == AccountTask.signIn || _task == AccountTask.create;
    return FirstLaunchFrame(
      logo: ScreenOneLogo.small(text.appTitle),
      child: EntryLayout(
        title: switch (_task) {
          AccountTask.changePassword => text.settingsAccountPassword,
          AccountTask.delete => text.settingsAccountDelete,
          _ => switch (from) {
            AccountFrom.setup => text.accountOfferTitle,
            AccountFrom.closed => text.accountAgainTitle,
            _ => text.accountEntryTitle,
          },
        },
        tabs: [
          if (signing)
            for (final (task, label) in [
              (AccountTask.signIn, text.accountSignInTab),
              (AccountTask.create, text.accountCreateTab),
            ])
              ChoiceTab(
                label: label,
                current: task == _task,
                onPressed: () => _show(task),
              ),
        ],
        fields: [for (final field in _fields) _field(text, field)],
        actions: ButtonRow(
          children: [
            NotReady(
              ready: !busy,
              child: PrimaryButton(
                label: switch (_task) {
                  AccountTask.signIn => text.accountSignInTab,
                  AccountTask.create => text.accountCreate,
                  AccountTask.changePassword => text.settingsSave,
                  AccountTask.delete => text.settingsAccountDelete,
                },
                icon: null,
                onPressed: () => unawaited(_send(text)),
              ),
            ),
            if (_task == AccountTask.signIn)
              GlassButton(
                label: text.accountForgotten,
                onPressed: () => unawaited(_sendLink(text)),
              ),
            if (from == AccountFrom.setup || from == AccountFrom.closed)
              GlassButton(
                label: text.accountLater,
                onPressed: () => unawaited(later()),
              )
            else if (!signing)
              GlassButton(label: text.settingsCancel, onPressed: context.pop),
          ],
        ),
        notification: notification,
      ),
    );
  }

  Widget _field(AppLocalizations text, _Field field) => TypedField.typed(
    key: ValueKey(field),
    label: switch (field) {
      _Field.email => text.accountEmail,
      _Field.next => text.settingsAccountNew,
      _Field.password when _task == AccountTask.changePassword =>
        text.settingsAccountCurrent,
      _Field.password => text.accountPassword,
    },
    placeholder: _chosen(field)
        ? text.accountPasswordHint(accountPasswordMinLength)
        : null,
    focusNode: _nodes[field],
    input: (style, caret) => ScreenOneTextInput(
      controller: _typed[field]!,
      focusNode: _nodes[field]!,
      style: style,
      caretHeight: caret,
      longest: _longest,
      hidden: field != _Field.email,
      onSubmitted: () {
        final next = _fields.indexOf(field) + 1;
        if (next < _fields.length) {
          _nodes[_fields[next]]!.requestFocus();
        } else {
          unawaited(_send(text));
        }
      },
      onCancel: () => Actions.maybeInvoke(context, const GoBackIntent()),
    ),
  );
}
