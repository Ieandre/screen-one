import 'dart:convert';

import 'package:screen_one/device/device_text.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// The pages the TV serves to the phone (`SaisieTelephone.dc.html`): the
/// form to send a subscription, and the step that asks for the code of the
/// TV when the page was opened without the QR code.
///
/// Every text comes from [text], and is escaped: the name of the TV is the
/// user's.
final class PhonePages {
  /// The pages, in the language of [text], for the TV [tvName].
  const new(this.text, {this.tvName});

  /// The texts of the app, in its language.
  final AppLocalizations text;

  /// The name of the TV, when it has one.
  final String? tvName;

  /// The form, which sends what is typed along with [code]. [nonce] lets
  /// its style and its script run, and nothing else.
  String form({required String code, required String nonce}) {
    final name = tvName;
    final forTv = name == null
        ? ''
        : '<p class="lead">${_e(text.phoneForDevice(name))}</p>';
    final next = text.phoneNextHere(name);
    return _page(
      nonce: nonce,
      script: _script,
      body:
          '''
<section id="form-view">
  <h1>${_e(text.phoneTitle)}</h1>
  $forTv
  <div class="tabs" role="tablist">
    ${_tab(0, text.phoneCredentialsTab, selected: true)}
    ${_tab(1, text.phoneLinkTab, selected: false)}
  </div>
  <form id="form" novalidate data-code="${_e(code)}">
    <div class="fields" id="panel-0" role="tabpanel" aria-labelledby="tab-0"
      data-kind="credentials">
      ${_field('server', text.phoneServer, keyboard: 'url')}
      ${_field('username', text.phoneUsername)}
      ${_field('password', text.phonePassword, password: true)}
    </div>
    <div class="fields" id="panel-1" role="tabpanel" aria-labelledby="tab-1"
      data-kind="link" hidden>
      ${_field('playlist', text.phonePlaylist, keyboard: 'url')}
      ${_field('guide', text.phoneGuide, keyboard: 'url', optional: true)}
    </div>
    <button class="send" type="submit">
      <span class="spin" hidden></span>
      <span id="send">${_e(text.phoneSendHere)}</span>
      <span id="sending" hidden>${_e(text.phoneSending)}</span>
    </button>
  </form>
  $_note
</section>
<section id="done-view" class="done" hidden>
  <h1>${ScreenOnePhonePage.checkIcon}${_e(text.phoneSent)}</h1>
  <p class="lead">${_e(next)}</p>
  <p class="after">${_e(text.phoneCanClose)}</p>
  <button class="again" id="again" type="button">
    ${_e(text.phoneAddAnother)}
  </button>
</section>
<div class="toast" id="toast" role="status" hidden>
  ${_e(text.phoneLostHere)}
</div>''',
    );
  }

  /// The step that asks for the code of the TV, saying the one typed was
  /// [wrong]. [nonce] lets its style apply.
  String codeStep({required bool wrong, required String nonce}) => _page(
    nonce: nonce,
    body:
        '''
<section>
  <h1>${_e(text.phoneCodeTitleHere)}</h1>
  <p class="lead">${_e(text.phoneCodeLeadHere)}</p>
  <form method="get" action="/" class="fields">
    <div class="field${wrong ? ' missing' : ''}">
      <label for="code">${_e(text.phoneCode)}</label>
      <div class="box">
        <input id="code" name="code" inputmode="numeric" pattern="[0-9]*"
          maxlength="4" autocomplete="one-time-code" required autofocus>
      </div>
      ${wrong ? '<span class="message">${_e(text.phoneCodeWrongHere)}</span>' : ''}
    </div>
    <button class="send" type="submit">${_e(text.phoneContinue)}</button>
  </form>
  $_note
</section>''',
  );

  String get _note =>
      '''
<p class="note">${ScreenOnePhonePage.lockIcon}
  <span>${_e(text.phoneLocalOnlyHere)}</span></p>''';

  String _page({required String nonce, required String body, String? script}) =>
      '''
<!doctype html>
<html lang="${_e(text.localeName)}">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${_e(text.appTitle)}</title>
<style nonce="$nonce">${ScreenOnePhonePage.style}</style>
</head>
<body>
<main>
<div class="brand" role="img" aria-label="${_e(text.appTitle)}">${ScreenOnePhonePage.logo}</div>
$body
</main>
${script == null ? '' : '<script nonce="$nonce">$script</script>'}
</body>
</html>
''';

  static String _tab(int index, String label, {required bool selected}) =>
      '''
<button type="button" role="tab" id="tab-$index" aria-controls="panel-$index"
  aria-selected="$selected">${_e(label)}</button>''';

  String _field(
    String name,
    String label, {
    String keyboard = 'text',
    bool password = false,
    bool optional = false,
  }) {
    final type = password ? 'password' : 'text';
    final hint = optional ? ' placeholder="${_e(text.phoneOptional)}"' : '';
    final message = optional
        ? ''
        : '<span class="message" hidden>${_e(text.phoneMissing)}</span>';
    return '''
<div class="field"${optional ? '' : ' data-required'}>
  <label for="$name">${_e(label)}</label>
  <div class="box">
    <input id="$name" name="$name" type="$type" inputmode="$keyboard"
      autocomplete="off" autocapitalize="off" autocorrect="off"
      spellcheck="false"$hint>
    ${password ? _eye : ''}
  </div>
  $message
</div>''';
  }

  String get _eye =>
      '''
<button type="button" class="eye" aria-label="${_e(text.phoneShowPassword)}"
  data-show="${_e(text.phoneShowPassword)}"
  data-hide="${_e(text.phoneHidePassword)}">${ScreenOnePhonePage.eyeIcon}</button>''';

  static String _e(String value) => const HtmlEscape().convert(value);

  /// Tabs, the eye of the password, the fields left empty, and the sending:
  /// what the page does on the phone.
  static const _script = '''
(function () {
  var form = document.getElementById('form');
  var tabs = Array.prototype.slice.call(
    document.querySelectorAll('[role=tab]'));
  var panels = Array.prototype.slice.call(
    document.querySelectorAll('[role=tabpanel]'));
  var formView = document.getElementById('form-view');
  var doneView = document.getElementById('done-view');
  var toast = document.getElementById('toast');
  var spin = form.querySelector('.spin');
  var current = 0;
  var busy = false;
  var toastTimer = 0;

  function mark(field, empty) {
    field.classList.toggle('missing', empty);
    var message = field.querySelector('.message');
    if (message) message.hidden = !empty;
  }

  function choose(index) {
    current = index;
    tabs.forEach(function (tab, i) {
      tab.setAttribute('aria-selected', String(i === index));
      panels[i].hidden = i !== index;
    });
    form.querySelectorAll('.field').forEach(function (field) {
      mark(field, false);
    });
  }

  function sending(on) {
    busy = on;
    spin.hidden = !on;
    document.getElementById('send').hidden = on;
    document.getElementById('sending').hidden = !on;
  }

  function lost() {
    clearTimeout(toastTimer);
    toast.hidden = false;
    toastTimer = setTimeout(function () { toast.hidden = true; }, 4000);
  }

  function hidePasswords() {
    form.querySelectorAll('.eye').forEach(function (eye) {
      eye.parentNode.querySelector('input').type = 'password';
      eye.setAttribute('aria-label', eye.dataset.show);
    });
  }

  tabs.forEach(function (tab, i) {
    tab.addEventListener('click', function () { choose(i); });
  });

  form.querySelectorAll('.eye').forEach(function (eye) {
    eye.addEventListener('click', function () {
      var input = eye.parentNode.querySelector('input');
      var shown = input.type === 'text';
      input.type = shown ? 'password' : 'text';
      eye.setAttribute('aria-label',
        shown ? eye.dataset.show : eye.dataset.hide);
    });
  });

  form.addEventListener('submit', function (event) {
    event.preventDefault();
    if (busy) return;
    var panel = panels[current];
    var values = { code: form.dataset.code, kind: panel.dataset.kind };
    var first = null;
    panel.querySelectorAll('.field').forEach(function (field) {
      var input = field.querySelector('input');
      var value = input.value.trim();
      var empty = field.hasAttribute('data-required') && !value;
      values[input.name] = value;
      mark(field, empty);
      if (empty && !first) first = input;
    });
    if (first) {
      first.focus();
      return;
    }
    sending(true);
    fetch('/send', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(values)
    }).then(function (response) {
      if (response.status === 204) {
        formView.hidden = true;
        doneView.hidden = false;
      } else if (response.status === 403) {
        location.replace('/');
      } else {
        lost();
      }
    }, lost).then(function () { sending(false); });
  });

  document.getElementById('again').addEventListener('click', function () {
    form.reset();
    hidePasswords();
    choose(0);
    doneView.hidden = true;
    formView.hidden = false;
  });
})();
''';
}
