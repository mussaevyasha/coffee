import 'package:brewclub/features/auth/ui/phone_screen.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('KzPhoneFormatter masks digits as +7 777 000 00 00', () {
    final formatter = KzPhoneFormatter();
    final result = formatter.formatEditUpdate(
      TextEditingValue.empty,
      const TextEditingValue(text: '7770001122'),
    );
    expect(result.text, '+7 777 000 11 22');
    expect(KzPhoneFormatter.isComplete(result.text), isTrue);
    expect(KzPhoneFormatter.toE164(result.text), '+77770001122');
  });
}
