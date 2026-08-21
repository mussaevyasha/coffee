import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/error_localizer.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/buttons.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../providers/auth_providers.dart';
import 'otp_screen.dart';

/// Formats Kazakhstan numbers as `+7 777 000 00 00`.
class KzPhoneFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    var digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final hasPlusPrefix = newValue.text.trimLeft().startsWith('+');
    // Strip the country code: always when the text keeps the '+7' prefix,
    // otherwise only when a full 11-digit number was pasted.
    if ((hasPlusPrefix || digits.length >= 11) &&
        (digits.startsWith('7') || digits.startsWith('8'))) {
      digits = digits.substring(1);
    }
    if (digits.length > 10) digits = digits.substring(0, 10);

    final buf = StringBuffer('+7');
    if (digits.isNotEmpty) buf.write(' ${digits.substring(0, digits.length.clamp(0, 3))}');
    if (digits.length > 3) buf.write(' ${digits.substring(3, digits.length.clamp(3, 6))}');
    if (digits.length > 6) buf.write(' ${digits.substring(6, digits.length.clamp(6, 8))}');
    if (digits.length > 8) buf.write(' ${digits.substring(8)}');

    final text = buf.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  /// `+7 777 000 00 00` → `+77770000000` (E.164).
  static String toE164(String masked) =>
      '+7${masked.replaceAll(RegExp(r'\D'), '').replaceFirst(RegExp(r'^7'), '')}';

  static bool isComplete(String masked) =>
      masked.replaceAll(RegExp(r'\D'), '').length == 11;
}

class PhoneScreen extends ConsumerStatefulWidget {
  const PhoneScreen({super.key});

  @override
  ConsumerState<PhoneScreen> createState() => _PhoneScreenState();
}

class _PhoneScreenState extends ConsumerState<PhoneScreen> {
  final _controller = TextEditingController(text: '+7');
  bool _loading = false;

  bool get _valid => KzPhoneFormatter.isComplete(_controller.text);

  Future<void> _requestCode() async {
    setState(() => _loading = true);
    final phone = KzPhoneFormatter.toE164(_controller.text);
    try {
      final result = await ref.read(authApiProvider).requestOtp(phone);
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => OtpScreen(
            phoneMasked: _controller.text,
            phoneE164: phone,
            resendAfterSeconds: result.resendAfterSeconds,
            devCode: result.devCode,
          ),
        ),
      );
    } catch (e) {
      if (mounted) showErrorSnack(context, e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(color: AppColors.muted),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              Container(
                width: 64,
                height: 64,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text('📞', style: TextStyle(fontSize: 28)),
              ),
              const SizedBox(height: 20),
              Text(l10n.phoneTitle, style: AppText.heading(size: 28)),
              const SizedBox(height: 8),
              Text(
                l10n.phoneSubtitle,
                style: AppText.body(color: AppColors.muted, size: 14),
              ),
              const SizedBox(height: 32),
              TextField(
                controller: _controller,
                keyboardType: TextInputType.phone,
                autofocus: true,
                inputFormatters: [KzPhoneFormatter()],
                onChanged: (_) => setState(() {}),
                style: AppText.body(size: 18, weight: FontWeight.w600),
                decoration: const InputDecoration(
                  hintText: '+7 777 000 00 00',
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: PrimaryButton(
                  label: l10n.phoneGetCode,
                  loading: _loading,
                  onPressed: _valid ? _requestCode : null,
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
