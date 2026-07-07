import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // ניהול מצב לסינונים
  String _selectedRisk = 'הכל';
  String _selectedIndex = 'S&P 500';
  String _selectedMarketCap = '+2B\$';

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: const Color(0xFF09090B), // הרקע השחור המדויק
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              _buildFiltersBar(),
              const SizedBox(height: 16),
              _buildSectionTitle('הזדמנויות כניסה (Setups)'),
              const SizedBox(height: 8),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  children: [
                    _buildTerminalCard(
                      symbol: 'NVDA',
                      name: 'NVIDIA Corp',
                      price: '\$129.40',
                      change: '4.82%+',
                      volume: '312M',
                      marketCap: '3.2T',
                      entry: '\$129.40',
                      tp1: '\$134.50',
                      tp2: '\$137.05',
                      stopLoss: '\$126.85',
                      time: '14:32',
                      isSetup: true,
                    ),
                    _buildTerminalCard(
                      symbol: 'PLTR',
                      name: 'Palantir Technologies',
                      price: '\$49.60',
                      change: '3.43%+',
                      volume: '98M',
                      marketCap: '112B',
                      entry: '\$49.60',
                      tp1: '\$52.10',
                      tp2: '\$53.35',
                      stopLoss: '\$48.35',
                      time: '14:17',
                      isSetup: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- הדר עליון ---
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('מבט שוק', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
              SizedBox(height: 4),
              Text('איתור נקודות כניסה וסינון חכם', style: TextStyle(color: Colors.grey, fontSize: 14)),
            ],
          ),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF18181B),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF27272A)),
            ),
            child: const Icon(Icons.tune, color: Color(0xFF10B981)),
          ),
        ],
      ),
    );
  }

  // --- שורת הסינונים (Filters) ---
  Widget _buildFiltersBar() {
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _buildFilterChip('מדד', _selectedIndex, [
            'S&P 500', 'NASDAQ', 'DOW'
          ], (val) => setState(() => _selectedIndex = val)),
          
          _buildFilterChip('רמת סיכון', _selectedIndex, [
            'הכל', 'נמוך', 'בינוני', 'גבוה'
          ], (val) => setState(() => _selectedRisk = val)),
          
          _buildFilterChip('שווי שוק', _selectedMarketCap, [
            'הכל', '+2B\$', '+10B\$', 'Mega Cap'
          ], (val) => setState(() => _selectedMarketCap = val)),
          
          _buildFilterChip('מחיר', 'הכל', [
            'הכל', 'מתחת ל-$50', '$50 - $200', 'מעל $200'
          ], (val) {}),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String currentValue, List<String> options, Function(String) onChanged) {
    return Container(
      margin: const EdgeInsets.only(left: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF18181B),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF27272A)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: options.contains(currentValue) ? currentValue : options.first,
          dropdownColor: const Color(0xFF18181B),
          icon: const Icon(Icons.keyboard_arrow_down, color: Colors.grey, size: 16),
          style: const TextStyle(color: Colors.white, fontSize: 13),
          items: options.map((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text('$label: $value'),
            );
          }).toList(),
          onChanged: (val) {
            if (val != null) onChanged(val);
          },
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Text(
        title,
        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  // --- הכרטיסייה המדויקת מהתמונה שלך ---
  Widget _buildTerminalCard({
    required String symbol, required String name, required String price, required String change,
    required String volume, required String marketCap, required String entry, required String tp1,
    required String tp2, required String stopLoss, required String time, required bool isSetup,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF18181B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF27272A), width: 1.5),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (isSetup)
                          Container(
                            margin: const EdgeInsets.only(left: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0x2210B981),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: const Color(0x5510B981)),
                            ),
                            child: const Text('הזדמנות', style: TextStyle(color: Color(0xFF10B981), fontSize: 10, fontWeight: FontWeight.bold)),
                          ),
                        Text(symbol, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(name, style: TextStyle(color: Colors.grey[500], fontSize: 12), overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text('ווליום: $volume', style: TextStyle(color: Colors.grey[400], fontSize: 12)),
                    const SizedBox(height: 4),
                    Text('שווי: $marketCap', style: TextStyle(color: Colors.grey[400], fontSize: 12)),
                  ],
                ),
              ),
              Expanded(
                flex: 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(price, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                    const SizedBox(height: 4),
                    Text(change, style: const TextStyle(color: Color(0xFF10B981), fontWeight: FontWeight.bold, fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12.0),
            child: Divider(color: Color(0xFF27272A), height: 1, thickness: 1),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildSetupStat('סטופ לוס', stopLoss, const Color(0xFFEF4444)),
              _buildSetupStat('יעד 1 (1:2)', tp1, const Color(0xFF10B981)),
              _buildSetupStat('יעד 2 (1:3)', tp2, const Color(0xFF10B981)),
              _buildSetupStat('כניסה', entry, Colors.white),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSetupStat(String title, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(title, style: const TextStyle(color: Colors.grey, fontSize: 11)),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 14)),
      ],
    );
  }
}