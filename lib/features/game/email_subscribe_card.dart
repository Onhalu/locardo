import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/brand_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../core/providers.dart';
import '../../services/analytics_service.dart';
import '../../services/email_subscribe_service.dart';
import '../../shared/widgets/locardo_button.dart';
import 'open_link.dart';

const privacyPolicyUrl =
    'https://www.limitlessdreams.cz/ochrana-osobnich-udaju/';

final emailSubscribeServiceProvider = Provider<EmailSubscribeService>(
  (ref) => EmailSubscribeService(),
);

enum EmailLeaveTarget { playAgain, menu }

enum _SubmitPhase { idle, loading, success, error }

/// End-of-run email capture with a mandatory unchecked GDPR checkbox.
class EmailSubscribeCard extends ConsumerStatefulWidget {
  const EmailSubscribeCard({
    super.key,
    required this.leaveTarget,
    required this.onContinue,
  });

  final EmailLeaveTarget leaveTarget;
  final VoidCallback onContinue;

  @override
  ConsumerState<EmailSubscribeCard> createState() => _EmailSubscribeCardState();
}

class _EmailSubscribeCardState extends ConsumerState<EmailSubscribeCard> {
  final _email = TextEditingController();
  bool _consent = false;
  bool _emailTouched = false;
  _SubmitPhase _phase = _SubmitPhase.idle;
  String? _errorText;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  bool get _emailValid => EmailSubscribeService.isValidEmail(_email.text);

  bool get _canSubmit =>
      _emailValid && _consent && _phase != _SubmitPhase.loading;

  Future<void> _submit() async {
    if (!_canSubmit) return;
    setState(() {
      _phase = _SubmitPhase.loading;
      _errorText = null;
    });
    final result = await ref
        .read(emailSubscribeServiceProvider)
        .subscribe(
          EmailSubscribeRequest(email: _email.text, consent: _consent),
        );
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      if (result.isSuccess) {
        _phase = _SubmitPhase.success;
        ref.read(analyticsProvider.notifier).trackSignUp(
          language: ref.read(localeProvider).languageCode,
        );
      } else {
        _phase = _SubmitPhase.error;
        _errorText = switch (result.status) {
          EmailSubscribeStatus.notConfigured => l10n.emailErrorNotConfigured,
          EmailSubscribeStatus.invalid => l10n.emailInvalid,
          _ => l10n.emailErrorGeneric,
        };
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final showEmailError = _emailTouched && !_emailValid && _email.text.isNotEmpty;
    final skipLabel = widget.leaveTarget == EmailLeaveTarget.playAgain
        ? l10n.emailSkipPlayAgain
        : l10n.emailSkipMenu;
    final continueLabel = widget.leaveTarget == EmailLeaveTarget.playAgain
        ? l10n.playAgain
        : l10n.emailContinueMenu;

    return Column(
      key: const Key('email-subscribe-card'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.emailCaptureHeadline,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        if (_phase == _SubmitPhase.success) ...[
          Text(
            l10n.emailSuccess,
            key: const Key('email-subscribe-success'),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          Center(
            child: LocardoButton(
              key: const Key('email-subscribe-continue'),
              label: continueLabel,
              lockAfterPress: false,
              onPressed: widget.onContinue,
            ),
          ),
        ] else ...[
          TextField(
            key: const Key('email-subscribe-field'),
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            textInputAction: TextInputAction.done,
            onChanged: (_) => setState(() => _emailTouched = true),
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: l10n.emailFieldLabel,
              errorText: showEmailError ? l10n.emailInvalid : null,
              filled: true,
              fillColor: BrandColors.cream,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: BrandColors.beige),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: BrandColors.forest,
                  width: 1.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          _ConsentRow(
            value: _consent,
            onChanged: (value) => setState(() => _consent = value),
          ),
          if (_errorText != null) ...[
            const SizedBox(height: 8),
            Text(
              _errorText!,
              key: const Key('email-subscribe-error'),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: BrandColors.error,
              ),
            ),
          ],
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: LocardoButton(
              key: const Key('email-subscribe-submit'),
              label: l10n.emailSubmit,
              loading: _phase == _SubmitPhase.loading,
              lockAfterPress: false,
              onPressed: _canSubmit ? _submit : null,
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: LocardoButton(
              key: const Key('email-subscribe-skip'),
              variant: LocardoButtonVariant.tertiary,
              label: skipLabel,
              lockAfterPress: false,
              onPressed: widget.onContinue,
            ),
          ),
        ],
      ],
    );
  }
}

class _ConsentRow extends StatelessWidget {
  const _ConsentRow({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final body = onest(fontSize: 13, height: 1.35);
    final linkStyle = body.copyWith(
      fontWeight: FontWeight.w700,
      decoration: TextDecoration.underline,
      decorationColor: BrandColors.forest,
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Checkbox(
          key: const Key('email-gdpr-checkbox'),
          value: value,
          onChanged: (next) => onChanged(next ?? false),
          fillColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return BrandColors.forest;
            }
            return BrandColors.neutral;
          }),
          checkColor: BrandColors.cream,
          side: const BorderSide(color: BrandColors.forest, width: 1.5),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    style: body,
                    children: [
                      TextSpan(text: l10n.emailConsentBeforeLink),
                      WidgetSpan(
                        alignment: PlaceholderAlignment.baseline,
                        baseline: TextBaseline.alphabetic,
                        child: GestureDetector(
                          key: const Key('email-privacy-link'),
                          onTap: () => openExternalLink(privacyPolicyUrl),
                          child: Text(
                            l10n.emailPrivacyLinkLabel,
                            style: linkStyle,
                          ),
                        ),
                      ),
                      TextSpan(text: l10n.emailConsentAfterLink),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.emailDoubleOptInNote,
                  style: onest(
                    fontSize: 12,
                    color: BrandColors.bark,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
