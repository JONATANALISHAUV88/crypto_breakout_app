import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'widgets/breakout_chart.dart'; 

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final DatabaseReference stocksRef = FirebaseDatabase.instance.ref('alerts/timeframes/15m');

    return SafeArea(
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            
            Expanded(
              child: StreamBuilder<DatabaseEvent>(
                stream: stocksRef.onValue,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Column(
                      children: [
                        _buildTopDashboard(0),
                        const Expanded(child: Center(child: CircularProgressIndicator(color: Color(0xFF10B981)))),
                      ],
                    );
                  }

                  if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
                    return Column(
                      children: [
                        _buildTopDashboard(0),
                        const Expanded(
                          child: Center(
                            child: Text('האלגוריתם במצב צלף. ממתין לפריצות...', 
                            style: TextStyle(color: Colors.grey, fontSize: 16)),
                          ),
                        ),
                      ],
                    );
                  }

                  final Map<dynamic, dynamic> dataMap = snapshot.data!.snapshot.value as Map<dynamic, dynamic>;
                  List<Map<String, dynamic>> alertsList = [];
                  
                  dataMap.forEach((key, value) {
                    alertsList.add(Map<String, dynamic>.from(value));
                  });

                  alertsList.sort((a, b) {
                    double valA = double.tryParse((a['change'] ?? '0').replaceAll('%', '').replaceAll('+', '')) ?? 0.0;
                    double valB = double.tryParse((b['change'] ?? '0').replaceAll('%', '').replaceAll('+', '')) ?? 0.0;
                    return valB.compareTo(valA);
                  });

                  return Column(
                    children: [
                      _buildTopDashboard(alertsList.length),
                      const SizedBox(height: 16),
                      
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          itemCount: alertsList.length,
                          itemBuilder: (context, index) {
                            return _buildExpandableAlertCard(alertsList[index]);
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'סורק שוק',
                style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0x2210B981),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0x5510B981)),
                ),
                child: Row(
                  children: [
                    Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFF10B981), shape: BoxShape.circle)),
                    const SizedBox(width: 6),
                    const Text('חי', style: TextStyle(color: Color(0xFF10B981), fontSize: 12, fontWeight: FontWeight.bold)),
                  ],
                ),
              )
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'אלגוריתם Confluence — פריצת התנגדות, אישור VWAP וווליום מוסדי',
            style: TextStyle(color: Colors.grey[500], fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildTopDashboard(int activeAlerts) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        children: [
          Expanded(child: _buildStatCard('מניות במעקב', '847', Icons.radar)),
          const SizedBox(width: 8),
          Expanded(child: _buildStatCard('דיוק (30 יום)', '78%', Icons.analytics_outlined)),
          const SizedBox(width: 8),
          Expanded(child: _buildStatCard('פריצות פעילות', '$activeAlerts', Icons.bolt, color: const Color(0xFF10B981))),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, {Color? color}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF18181B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF27272A), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: Colors.grey[500]),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(color: Colors.grey[400], fontSize: 11),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              color: color ?? Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpandableAlertCard(Map<String, dynamic> alert) {
    final symbol = alert['symbol'] ?? 'N/A';
    final name = alert['name'] ?? 'חברה לא ידועה';
    final price = alert['price'] ?? '\$0.00';
    final change = alert['change'] ?? '0.00%';
    final vol = alert['vol'] ?? 'N/A';
    final marketCap = alert['market_cap'] ?? 'N/A';
    
    final setup = alert['setup'] ?? {};
    final entry = setup['entry'] ?? price;
    final stopLoss = setup['stop_loss'] ?? 'N/A';
    final tp1 = setup['tp1'] ?? 'N/A';
    final tp2 = setup['tp2'] ?? 'N/A';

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
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0x2210B981),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: const Color(0x5510B981)),
                          ),
                          child: const Text('פריצה ⚡', style: TextStyle(color: Color(0xFF10B981), fontSize: 10, fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(width: 8),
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
                    Text('ווליום: $vol', style: TextStyle(color: Colors.grey[400], fontSize: 12)),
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
              _buildSetupItem('סטופ לוס', stopLoss, const Color(0xFFEF4444), Icons.shield_outlined),
              _buildSetupItem('יעד 1 (1:2)', tp1, const Color(0xFF10B981), Icons.track_changes),
              _buildSetupItem('יעד 2 (1:3)', tp2, const Color(0xFF10B981), Icons.track_changes),
              _buildSetupItem('כניסה', entry, Colors.white, Icons.login),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSetupItem(String title, String value, Color color, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Row(
          children: [
            Icon(icon, size: 12, color: Colors.grey[500]),
            const SizedBox(width: 4),
            Text(title, style: const TextStyle(color: Colors.grey, fontSize: 11)),
          ],
        ),
        const SizedBox(height: 6),
        Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 14)),
      ],
    );
  }
}