import 'package:web3dart/web3dart.dart';
import 'package:http/http.dart';

class BlockchainService {
  final String rpcUrl = "HTTP://127.0.0.1:7545";
  final String privateKey = "0xfde120d832ac4f7f153b87004950435a9344170bbdb5ddd6955ef7de3f6bdde8";
  final String contractAddr = "0x2Fd6dd7f6DF769a985b5faE357C283697D45eBFA";
  final String abi = '''[
	{
		"inputs": [
			{
				"internalType": "address",
				"name": "_usdt",
				"type": "address"
			}
		],
		"stateMutability": "nonpayable",
		"type": "constructor"
	},
	{
		"anonymous": false,
		"inputs": [
			{
				"indexed": true,
				"internalType": "address",
				"name": "user",
				"type": "address"
			},
			{
				"indexed": false,
				"internalType": "string",
				"name": "symbol",
				"type": "string"
			},
			{
				"indexed": false,
				"internalType": "uint256",
				"name": "usdtValue",
				"type": "uint256"
			},
			{
				"indexed": false,
				"internalType": "uint256",
				"name": "cryptoAmount",
				"type": "uint256"
			}
		],
		"name": "Converted",
		"type": "event"
	},
	{
		"anonymous": false,
		"inputs": [
			{
				"indexed": true,
				"internalType": "address",
				"name": "user",
				"type": "address"
			},
			{
				"indexed": false,
				"internalType": "uint256",
				"name": "amount",
				"type": "uint256"
			}
		],
		"name": "Deposit",
		"type": "event"
	},
	{
		"anonymous": false,
		"inputs": [
			{
				"indexed": true,
				"internalType": "address",
				"name": "user",
				"type": "address"
			},
			{
				"indexed": false,
				"internalType": "uint256",
				"name": "amount",
				"type": "uint256"
			}
		],
		"name": "Withdraw",
		"type": "event"
	},
	{
		"inputs": [
			{
				"internalType": "address",
				"name": "",
				"type": "address"
			},
			{
				"internalType": "uint256",
				"name": "",
				"type": "uint256"
			}
		],
		"name": "allocations",
		"outputs": [
			{
				"internalType": "string",
				"name": "symbol",
				"type": "string"
			},
			{
				"internalType": "uint256",
				"name": "usdtValue",
				"type": "uint256"
			},
			{
				"internalType": "uint256",
				"name": "cryptoAmount",
				"type": "uint256"
			},
			{
				"internalType": "uint256",
				"name": "timestamp",
				"type": "uint256"
			}
		],
		"stateMutability": "view",
		"type": "function"
	},
	{
		"inputs": [
			{
				"internalType": "uint256",
				"name": "amount",
				"type": "uint256"
			}
		],
		"name": "depositUSDT",
		"outputs": [],
		"stateMutability": "nonpayable",
		"type": "function"
	},
	{
		"inputs": [
			{
				"internalType": "address",
				"name": "user",
				"type": "address"
			}
		],
		"name": "getAllocations",
		"outputs": [
			{
				"components": [
					{
						"internalType": "string",
						"name": "symbol",
						"type": "string"
					},
					{
						"internalType": "uint256",
						"name": "usdtValue",
						"type": "uint256"
					},
					{
						"internalType": "uint256",
						"name": "cryptoAmount",
						"type": "uint256"
					},
					{
						"internalType": "uint256",
						"name": "timestamp",
						"type": "uint256"
					}
				],
				"internalType": "struct IAWallet.CryptoAllocation[]",
				"name": "",
				"type": "tuple[]"
			}
		],
		"stateMutability": "view",
		"type": "function"
	},
	{
		"inputs": [
			{
				"internalType": "string",
				"name": "symbol",
				"type": "string"
			},
			{
				"internalType": "uint256",
				"name": "usdtValue",
				"type": "uint256"
			},
			{
				"internalType": "uint256",
				"name": "cryptoAmount",
				"type": "uint256"
			}
		],
		"name": "storeConversion",
		"outputs": [],
		"stateMutability": "nonpayable",
		"type": "function"
	},
	{
		"inputs": [],
		"name": "usdt",
		"outputs": [
			{
				"internalType": "contract IERC20",
				"name": "",
				"type": "address"
			}
		],
		"stateMutability": "view",
		"type": "function"
	},
	{
		"inputs": [
			{
				"internalType": "address",
				"name": "",
				"type": "address"
			}
		],
		"name": "usdtBalance",
		"outputs": [
			{
				"internalType": "uint256",
				"name": "",
				"type": "uint256"
			}
		],
		"stateMutability": "view",
		"type": "function"
	},
	{
		"inputs": [
			{
				"internalType": "uint256",
				"name": "amount",
				"type": "uint256"
			}
		],
		"name": "withdrawUSDT",
		"outputs": [],
		"stateMutability": "nonpayable",
		"type": "function"
	}
] ''';

  late Web3Client client;
  late EthPrivateKey creds;
  late DeployedContract contract;

  BlockchainService() {
    client = Web3Client(rpcUrl, Client());
    creds = EthPrivateKey.fromHex(privateKey);

    contract = DeployedContract(
      ContractAbi.fromJson(abi, "IAWallet"),
      EthereumAddress.fromHex(contractAddr),
    );
  }

 Future depositUSDT(double amount) async {
    final fn = contract.function("depositUSDT");

    await client.sendTransaction(
      creds,
      Transaction.callContract(
        contract: contract,
        function: fn,
        parameters: [BigInt.from((amount * 1e6).toInt())],
        maxGas: 100000,
      ),
      chainId: 1337, // Ganache
    );
  }
Future storeConversion(String sym, double usdt, double crypto) async {
  final fn = contract.function("storeConversion");

  await client.sendTransaction(
    creds,
    Transaction.callContract(
      contract: contract,
      function: fn,
      parameters: [
        creds.address, // 🔥 Adresse de l'utilisateur
        sym,
        BigInt.from((usdt * 1e6).toInt()),
        BigInt.from((crypto * 1e6).toInt()),
      ],
      maxGas: 200000,
    ),
    chainId: 1337,
  );
}

}