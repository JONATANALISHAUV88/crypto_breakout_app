import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';

class StripeService {
  static Future<void> init() async {
    // TODO: הכנס כאן את ה-Publishable Key שלך מסביבת ה-Test ב-Stripe
    Stripe.publishableKey = 'pk_test_YOUR_STRIPE_TEST_KEY';
    await Stripe.instance.applySettings();
  }

  static Future<bool> presentPaymentSheet(BuildContext context) async {
    try {
      // בעולם האמיתי (פרודקשן), כאן תהיה קריאת HTTP לשרת הפייתון שלך 
      // כדי לייצר PaymentIntent ולהחזיר את ה-ClientSecret.
      // לצורך ההדגמה וה-Test Mode, אנחנו מדמים הצלחה.
      
      const mockClientSecret = 'pi_test_mock_secret'; 

      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: const SetupPaymentSheetParameters(
          paymentIntentClientSecret: mockClientSecret,
          merchantDisplayName: 'Quantum Breakout Terminal',
          style: ThemeMode.dark,
        ),
      );

      await Stripe.instance.presentPaymentSheet();
      return true; // התשלום עבר בהצלחה
    } catch (e) {
      debugPrint('❌ שגיאה בתשלום: $e');
      return false; // התשלום בוטל או נכשל
    }
  }
}