import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class DashboardScreen extends StatefulWidget {
  final VoidCallback onSimulateExpire;
  const DashboardScreen({super.key, required this.onSimulateExpire});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _selectedIndexFilter = "כל המדדים";
  String _selectedSectorFilter = "כל הסקטורים";
  String _selectedSort = "פופולריות";
  String _searchQuery = "";

  // יצירת חיבור לתיקיית המניות שיצרת בסקריפט פייתון
  final DatabaseReference _stocksRef = FirebaseDatabase.instance.ref('alerts/stocks');

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            _buildSearchBar(),
            
            // שורת המסננים והמיון
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Row(
                children: [
                  _buildSortDropdown(),
                  const Spacer(),
                  _buildFilterDropdown(
                    label: "סקטור", 
                    currentValue: _selectedSectorFilter,
                    options: ["כל הסקטורים", "טכנולוגיה", "שבבים (Semiconductors)", "רכבים ואנרגיה", "בריאות (Healthcare)", "כללי / פיננסים"],
                    onSelected: (val) => setState(() => _selectedSectorFilter = val),
                  ),
                  const SizedBox(width: 8),
                  _buildFilterDropdown(
                    label: "מדד", 
                    currentValue: _selectedIndexFilter,
                    options: ["כל המדדים", "S&P 500", "S&P 500 / NASDAQ", "S&P 500 / Russell 2000"],
                    onSelected: (val) => setState(() => _selectedIndexFilter = val),
                  ),
                ],
              ),
            ),
            
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Text(
                'תוצאות סריקה מזמן אמת',
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            
            // כאן קורה הקסם - מאזינים ל-Firebase
            Expanded(
              child: StreamBuilder<DatabaseEvent>(
                stream: _stocksRef.onValue,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Center(child: Text('שגיאה בטעינת נתונים', style: TextStyle(color: Colors.redAccent)));
                  }
                  
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator(color: Colors.greenAccent));
                  }

                  if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
                    return const Center(child: Text('אין מניות כרגע במערכת', style: TextStyle(color: Colors.grey)));
                  }

                  // המרת הנתונים מ-Firebase לרשימה
                  final Map<dynamic, dynamic> dataMap = snapshot.data!.snapshot.value as Map<dynamic, dynamic>;
                  List<Map<String, dynamic>> stocksList = [];
                  
                  dataMap.forEach((key, value) {
                    stocksList.add(Map<String, dynamic>.from(value));
                  });

                  // סינון הרשימה לפי החיפוש, הסקטור והמדד
                  var filteredStocks = stocksList.where((stock) {
                    final symbol = (stock['symbol'] ?? '').toString().toLowerCase();
                    final name = (stock['name'] ?? '').toString().toLowerCase();
                    final sector = stock['sector'] ?? '';
                    final index = stock['index'] ?? '';

                    final matchesSearch = _searchQuery.isEmpty || 
                                          symbol.contains(_searchQuery.toLowerCase()) || 
                                          name.contains(_searchQuery.toLowerCase());
                    
                    final matchesSector = _selectedSectorFilter == "כל הסקטורים" || sector == _selectedSectorFilter;
                    final matchesIndex = _selectedIndexFilter == "כל המדדים" || index == _selectedIndexFilter;

                    return matchesSearch && matchesSector && matchesIndex;
                  }).toList();

                  // מיון הרשימה
                  _applySorting(filteredStocks);

                  if (filteredStocks.isEmpty) {
                    return const Center(child: Text('לא נמצאו מניות התואמות לחיפוש', style: TextStyle(color: Colors.grey)));
                  }

                  // בניית התצוגה
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    itemCount: filteredStocks.length,
                    itemBuilder: (context, index) {
                      return _buildStockRow(filteredStocks[index]);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // פונקציית העזר למיון הרשימה
  void _applySorting(List<Map<String, dynamic>> stocks) {
    stocks.sort((a, b) {
      double parsePrice(dynamic p) => double.tryParse(p.toString().replaceAll('\$', '')) ?? 0.0;
      double parseChange(dynamic c) => double.tryParse(c.toString().replaceAll('%', '').replaceAll('+', '')) ?? 0.0;

      switch (_selectedSort) {
        case "מחיר: גבוה לנמוך":
          return parsePrice(b['price']).compareTo(parsePrice(a['price']));
        case "מחיר: נמוך לגבוה":
          return parsePrice(a['price']).compareTo(parsePrice(b['price']));
        case "עליות (%)":
          return parseChange(b['change']).compareTo(parseChange(a['change']));
        case "ירידות (%)":
          return parseChange(a['change']).compareTo(parseChange(b['change']));
        case "פופולריות":
        default:
          return (a['symbol'] as String).compareTo(b['symbol'] as String);
      }
    });
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Row(
            children: [
              Icon(Icons.radar, color: Colors.greenAccent),
              SizedBox(width: 8),
              Text('MARKET SCANNER', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.5, fontSize: 16, color: Colors.white)),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.redAccent, size: 22),
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: TextField(
        onChanged: (value) => setState(() => _searchQuery = value),
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: 'חפש מניה, סימול או חברה...',
          hintStyle: TextStyle(color: Colors.grey[500], fontSize: 14),
          prefixIcon: const Icon(Icons.search, color: Colors.grey),
          filled: true,
          fillColor: const Color(0xFF111726),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          contentPadding: const EdgeInsets.symmetric(vertical: 0),
        ),
      ),
    );
  }

  Widget _buildSortDropdown() {
    return PopupMenuButton<String>(
      color: const Color(0xFF1E293B),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      onSelected: (String value) {
        setState(() => _selectedSort = value);
      },
      itemBuilder: (BuildContext context) => [
        _buildPopupMenuItem("פופולריות", _selectedSort),
        _buildPopupMenuItem("מחיר: גבוה לנמוך", _selectedSort),
        _buildPopupMenuItem("מחיר: נמוך לגבוה", _selectedSort),
        _buildPopupMenuItem("עליות (%)", _selectedSort),
        _buildPopupMenuItem("ירידות (%)", _selectedSort),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey[800]!),
        ),
        child: Row(
          children: [
            const Icon(Icons.sort, color: Colors.cyanAccent, size: 16),
            const SizedBox(width: 6),
            Text(_selectedSort, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterDropdown({required String label, required String currentValue, required List<String> options, required Function(String) onSelected}) {
    bool isDefault = currentValue.startsWith("כל ה");
    
    return PopupMenuButton<String>(
      color: const Color(0xFF1E293B),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      onSelected: onSelected,
      itemBuilder: (BuildContext context) => options.map((String option) {
        return _buildPopupMenuItem(option, currentValue);
      }).toList(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isDefault ? const Color(0xFF111726) : Colors.greenAccent.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: isDefault ? Colors.grey[800]! : Colors.greenAccent),
        ),
        child: Row(
          children: [
            Text(
              isDefault ? label : currentValue, 
              style: TextStyle(
                color: isDefault ? Colors.grey[400] : Colors.greenAccent, 
                fontSize: 13, 
                fontWeight: isDefault ? FontWeight.normal : FontWeight.bold
              )
            ),
            const SizedBox(width: 4),
            Icon(Icons.keyboard_arrow_down, color: isDefault ? Colors.grey[400] : Colors.greenAccent, size: 16),
          ],
        ),
      ),
    );
  }

  PopupMenuItem<String> _buildPopupMenuItem(String text, String selectedValue) {
    bool isSelected = text == selectedValue;
    return PopupMenuItem<String>(
      value: text,
      child: Text(
        text, 
        style: TextStyle(
          color: isSelected ? Colors.greenAccent : Colors.white, 
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal
        )
      ),
    );
  }

  Widget _buildStockRow(Map<String, dynamic> stock) {
    // מפענחים את הנתונים שמגיעים מהשרת שלך
    final symbol = stock['symbol'] ?? 'N/A';
    final name = stock['name'] ?? 'N/A';
    final priceStr = stock['price'] ?? '\$0.00';
    final changeStr = stock['change'] ?? '0.00%';
    final indicator = stock['indicator'] ?? '';
    
    // בדיקה האם המניה בעלייה לפי המינוס
    final isUp = !changeStr.toString().contains('-');
    final color = isUp ? Colors.greenAccent : Colors.redAccent;
    final icon = isUp ? Icons.arrow_drop_up : Icons.arrow_drop_down;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF111726),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF1E293B)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFF1E293B),
                  radius: 20,
                  child: Text(symbol.isNotEmpty ? symbol[0] : '?', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(symbol, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                      Text(name, style: TextStyle(color: Colors.grey[500], fontSize: 12), overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(priceStr, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
              Row(
                children: [
                  Text(indicator, style: TextStyle(color: Colors.grey[600], fontSize: 11)),
                  const SizedBox(width: 6),
                  Icon(icon, color: color, size: 18),
                  Text(changeStr, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13)),
                ],
              ),
            ],
          )
        ],
      ),
    );
  }
}