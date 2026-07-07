import 'package:flutter/material.dart';
import 'services/stripe_service.dart';

class PaywallScreen extends StatefulWidget {
  final VoidCallback onPaymentSuccess;

  const PaywallScreen({super.key, required this.onPaymentSuccess});

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  bool _isProcessing = false;

  Future<void> _processPayment() async {
    setState(() => _isProcessing = true);
    
    // מפעיל את חלון התשלום של Stripe
    final success = await StripeService.presentPaymentSheet(context);
    
    setState(() => _isProcessing = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('💳 התשלום עבר בהצלחה! ברוך הבא ל-PRO'),
          backgroundColor: Colors.green,
        ),
      );
      widget.onPaymentSuccess();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(),
                const Icon(Icons.workspace_premium, size: 90, color: Colors.amberAccent),
                const SizedBox(height: 24),
                const Text(
                  'מנוי PRO לפרמיות ופריצות',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 12),
                const Text(
                  'תקופת הניסיון של 3 הימים הסתיימה.\nכדי להמשיך לקבל התראות פריצה בזמן אמת מול כסף גדול בשוק, הצטרף למנוי השנתי.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: Colors.grey, height: 1.5),
                ),
                const SizedBox(height: 32),
                
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey[900],
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.amberAccent.withOpacity(0.3)),
                  ),
                  child: const Column(
                    children: [
                      _BenefitRow(icon: Icons.bolt, text: 'סריקה חכמה ומיידית כל 5 דקות'),
                      SizedBox(height: 12),
                      _BenefitRow(icon: Icons.trending_up, text: 'זיהוי פריצות התנגדות עם ווליום חריג'),
                      SizedBox(height: 12),
                      _BenefitRow(icon: Icons.security, text: 'התראות פוש (FCM) ישירות לנייד'),
                    ],
                  ),
                ),
                
                const Spacer(),
                
                const Text(
                  '₪199 / לחודש',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.amberAccent),
                ),
                const Text(
                  'הוראת קבע חודשית - ניתן לבטל בכל עת',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 24),
                
                ElevatedButton(
                  onPressed: _isProcessing ? null : _processPayment,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amberAccent,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 5,
                  ),
                  child: _isProcessing
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2),
                        )
                      : const Text(
                          'הפעל מנוי מאובטח (Stripe)',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BenefitRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _BenefitRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: Colors.amberAccent, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }
}