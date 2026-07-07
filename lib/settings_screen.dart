import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // משתנים לשמירת בחירות המשתמש
  String _selectedTimeframe = '1h'; // ברירת מחדל: נרות שעה
  double _minMarketCap = 2.0; // ברירת מחדל: 2 מיליארד דולר

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'הגדרות אלגוריתם',
                style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              
              _buildSectionTitle('סגנון מסחר (Timeframe)'),
              const SizedBox(height: 12),
              _buildTimeframeCard(
                title: 'תוך-יומי (Day Trading)',
                subtitle: 'התראות מבוססות נרות של 15 דקות. מתאים לעסקאות מהירות.',
                value: '15m',
                icon: Icons.bolt,
              ),
              _buildTimeframeCard(
                title: 'סווינג קצר (Short Swing)',
                subtitle: 'התראות מבוססות נרות של שעה 1. עסקאות למספר ימים.',
                value: '1h',
                icon: Icons.trending_up,
              ),
              _buildTimeframeCard(
                title: 'סווינג ארוך / פוזיציה',
                subtitle: 'התראות מבוססות נרות יומיים. מהלכים גדולים של שבועות.',
                value: '1d',
                icon: Icons.calendar_month,
              ),

              const SizedBox(height: 32),
              _buildSectionTitle('סינון איכות חברה (Market Cap)'),
              const SizedBox(height: 8),
              Text(
                'הצג התראות רק לחברות בעלות שווי שוק מעל: ${_minMarketCap.toInt()} מיליארד \$',
                style: const TextStyle(color: Colors.cyanAccent, fontSize: 14),
              ),
              Slider(
                value: _minMarketCap,
                min: 0,
                max: 10,
                divisions: 10,
                activeColor: Colors.greenAccent,
                inactiveColor: Colors.grey[800],
                onChanged: (value) {
                  setState(() {
                    _minMarketCap = value;
                  });
                },
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('כל החברות', style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                    Text('מגה-קאפ בלבד', style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                  ],
                ),
              ),
              
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.greenAccent,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    // כאן נוסיף בעתיד את השמירה המקומית בטלפון
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('ההגדרות נשמרו בהצלחה!'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  },
                  child: const Text('שמור הגדרות', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
    );
  }

  Widget _buildTimeframeCard({required String title, required String subtitle, required String value, required IconData icon}) {
    final isSelected = _selectedTimeframe == value;
    
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTimeframe = value;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? Colors.greenAccent.withOpacity(0.1) : const Color(0xFF111726),
          border: Border.all(
            color: isSelected ? Colors.greenAccent : const Color(0xFF1E293B),
            width: 2,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? Colors.greenAccent : Colors.grey[600], size: 32),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(color: isSelected ? Colors.white : Colors.grey[300], fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(subtitle, style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                ],
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle, color: Colors.greenAccent),
          ],
        ),
      ),
    );
  }
}