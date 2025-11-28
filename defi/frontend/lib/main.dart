import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart' as charts;
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../api_service.dart';
import '../Wallet IA.dart'; // service IA
import '../web3_service.dart';
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class Crypto {
  final String id;
  final String name;
  final double value;
  final List<double> history;
  final double changePercent;

  Crypto({
    required this.id,
    required this.name,
    required this.value,
    required this.history,
    required this.changePercent,
  });
}

class _HomePageState extends State<HomePage> {
  List<Crypto> cryptoList = [];
  final ApiService apiService = ApiService();
  Web3AuthService web3 = Web3AuthService();
bool isLoggedIn = false; // après login, ce sera true

  @override
  void initState() {
    super.initState();
    fetchCryptoData();
  }

  Future<void> fetchCryptoData() async {
    const url =
        "https://api.coingecko.com/api/v3/coins/markets?vs_currency=usd&order=market_cap_desc&per_page=5&page=1&sparkline=true";

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      List data = jsonDecode(response.body);

      setState(() {
        cryptoList = data.map((item) {
          List<double> sparkline =
              List<double>.from(item['sparkline_in_7d']['price'].take(20));

          return Crypto(
            id: item['id'],
            name: item['name'],
            value: (item['current_price'] ?? 0).toDouble(),
            history: sparkline,
            changePercent:
                (item['price_change_percentage_24h'] ?? 0).toDouble(),
          );
        }).toList();
      });
    }
  }

  void showCryptoDetails(Crypto crypto) async {
int aiScore = await apiService.getAIScore(
    crypto.history,        // ⚡️ envoyer la vraie courbe
    crypto.changePercent,  // ⚡️ envoyer le % change
  );
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("${crypto.name} - Détails"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Valeur actuelle : \$${crypto.value.toStringAsFixed(2)}"),
            Text("Evolution 24h : ${crypto.changePercent.toStringAsFixed(2)}%"),
            const SizedBox(height: 10),
            Text("Score IA : $aiScore"),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Fermer"),
          )
        ],
      ),
    );
  }
  Future<bool> signupUser(String email, String password) async {
  try {
    String hash = await web3.registerUser(email, password);
    print("User registered. TxHash = $hash");
    return true;                       // 🔥 important
  } catch (e) {
    print("Erreur SignUp: $e");
    return false;
  }
}
Future<bool> loginUser(String email, String password) async {
  try {
    bool ok = await web3.loginUser(email, password);

    if (ok) {
      print("Connexion réussie !");
      return true;                     // 🔥 important
    } else {
      print("Email ou mot de passe incorrect");
      return false;
    }

  } catch (e) {
    print("Erreur SignIn: $e");
    return false;
  }
}
void showAuthDialog() {
  showDialog(
    context: context,
    builder: (dialogContext) {
      String email = "";
      String password = "";
      bool isLogin = true;

      return StatefulBuilder(
        builder: (context, setDialogState) {   // <---- RENOMMÉ
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            title: Text(isLogin ? "Sign In" : "Sign Up"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  decoration: const InputDecoration(labelText: "Email"),
                  onChanged: (v) => email = v,
                ),
                TextField(
                  decoration: const InputDecoration(labelText: "Password"),
                  obscureText: true,
                  onChanged: (v) => password = v,
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () {
                    setDialogState(() => isLogin = !isLogin); // <-- OK
                  },
                  child: Text(isLogin
                      ? "Créer un compte"
                      : "J'ai déjà un compte"),
                )
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text("Annuler"),
              ),
              ElevatedButton(
                onPressed: () async {
                  bool success;

                  if (isLogin) {
                    success = await loginUser(email, password);
                  } else {
                    success = await signupUser(email, password);
                  }

                  if (success) {
                    Navigator.pop(dialogContext);

                    // 🔥 Ce setState est maintenant celui de HomePage !
                    setState(() {
                      isLoggedIn = true;
                    });
                  }
                },
                child: Text(isLogin ? "Sign In" : "Sign Up"),
              ),
            ],
          );
        },
      );
    },
  );
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Tableau des Cryptos + IA"),   actions: [
         if (!isLoggedIn)
    TextButton(
       
      onPressed: () => showAuthDialog(),
      child: const Text(
        "Sign In / Sign Up",
        style: TextStyle(color: Color.fromARGB(255, 228, 3, 3)),
      ),
    ),
    if (isLoggedIn)
      TextButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => WalletPage()),
          );
        },
        child: const Text(
          "Wallet",
          style: TextStyle(color: Colors.white),
        ),
        style: TextButton.styleFrom(
          backgroundColor: Colors.black,
        ),
      ),
  ],),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: cryptoList.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('Crypto')),
                    DataColumn(label: Text('Valeur (\$)')),
                    DataColumn(label: Text('Courbe')),
                    DataColumn(label: Text('Évolution (%)')),
                  ],
                  rows: cryptoList.map((crypto) {
                    return DataRow(
                      cells: [
                        DataCell(
                          Text(crypto.name),
                          onTap: () => showCryptoDetails(crypto),
                        ),
                        DataCell(Text(crypto.value.toStringAsFixed(2))),
                        DataCell(
                         SizedBox(
  width: 120,
  height: 50,
  child: charts.LineChart(
    charts.LineChartData(
      gridData: charts.FlGridData(show: false),
      borderData: charts.FlBorderData(show: false),
      titlesData: charts.FlTitlesData(show: false),
      lineBarsData: [
        charts.LineChartBarData(
          isCurved: true,
          barWidth: 2,
          spots: List.generate(
            crypto.history.length,
            (i) => charts.FlSpot(i.toDouble(), crypto.history[i]),
          ),
        )
      ],
    ),
  ),
)
                        ),
                        DataCell(
                          Text(
                            "${crypto.changePercent.toStringAsFixed(2)}%",
                            style: TextStyle(
                              color: crypto.changePercent >= 0
                                  ? Colors.green
                                  : Colors.red,
                            ),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
      ),
    );
  }
}
void main() {
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomePage(),
    ),
  );
}


