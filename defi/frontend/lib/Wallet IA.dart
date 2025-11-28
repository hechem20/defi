import 'package:flutter/material.dart';
import '../api_service.dart';
import '../blockchain_service.dart';

class WalletPage extends StatefulWidget {
  @override
  State<WalletPage> createState() => _WalletPageState();
}

class _WalletPageState extends State<WalletPage> {
  final usdtCtrl = TextEditingController();
  final api = ApiService();
  final chain = BlockchainService();
  Map<String, dynamic> allocation = {};

 

@override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(title: const Text("AI Wallet DeFi")),
    body: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          TextField(
            controller: usdtCtrl,
            keyboardType: TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: "Montant USDT",
              border: OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 20),

          ElevatedButton(
            onPressed: () async {
              double amt = double.tryParse(usdtCtrl.text) ?? 0;
              if (amt <= 0) return;

              // Déposer USDT sur la blockchain
              await chain.depositUSDT(amt);
            },
            child: const Text("Déposer USDT"),
          ),

          const SizedBox(height: 20),

          ElevatedButton(
            onPressed: () async {
              double usdt = double.tryParse(usdtCtrl.text) ?? 0;
              if (usdt <= 0) return;

              // Appel API pour la conversion IA
              var res = await api.allocate(usdt, {});
              setState(() => allocation = res["allocation"]);

              // Enregistrement blockchain pour chaque crypto
              for (var entry in allocation.entries) {
                await chain.storeConversion(
                  entry.key,
                  entry.value["usdt"].toDouble(),
                  entry.value["crypto"].toDouble(),
                );
              }
            },
            child: const Text("Conversion IA"),
          ),

          const SizedBox(height: 20),

          if (allocation.isNotEmpty)
            Expanded(
              child: ListView(
                children: allocation.entries.map((e) {
                  return Card(
                    child: ListTile(
                      title: Text(e.key),
                      subtitle: Text(
                        "USDT investi : ${e.value['usdt']}\n"
                        "Crypto reçue : ${e.value['crypto']}\n"
                        "Score IA : ${e.value['score']}\n"
                        "Change 24h : ${e.value['change'].toStringAsFixed(2)}%",
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    ),
  );
}

}
