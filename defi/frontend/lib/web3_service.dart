import 'package:web3dart/web3dart.dart';
import 'package:http/http.dart';

class Web3AuthService {
  final String rpcUrl = "http://127.0.0.1:7545";
  final String privateKey = "0xfde120d832ac4f7f153b87004950435a9344170bbdb5ddd6955ef7de3f6bdde8";

  final String contractAddress = "0x17e52c2B226F32Ef8aCF46E5b08aD0744b37729D";
  late Web3Client client;
  late EthPrivateKey credentials;
  late DeployedContract contract;

  Web3AuthService() {
    client = Web3Client(rpcUrl, Client());
    credentials = EthPrivateKey.fromHex(privateKey);

    contract = DeployedContract(
      ContractAbi.fromJson(abi, "AuthSystem"),
      EthereumAddress.fromHex(contractAddress),
    );
  }

  final String abi = '''[
	{
		"anonymous": false,
		"inputs": [
			{
				"indexed": false,
				"internalType": "address",
				"name": "user",
				"type": "address"
			}
		],
		"name": "UserLoggedIn",
		"type": "event"
	},
	{
		"anonymous": false,
		"inputs": [
			{
				"indexed": false,
				"internalType": "address",
				"name": "user",
				"type": "address"
			},
			{
				"indexed": false,
				"internalType": "string",
				"name": "email",
				"type": "string"
			}
		],
		"name": "UserRegistered",
		"type": "event"
	},
	{
		"inputs": [
			{
				"internalType": "string",
				"name": "email",
				"type": "string"
			},
			{
				"internalType": "string",
				"name": "password",
				"type": "string"
			}
		],
		"name": "login",
		"outputs": [
			{
				"internalType": "bool",
				"name": "",
				"type": "bool"
			}
		],
		"stateMutability": "view",
		"type": "function"
	},
	{
		"inputs": [
			{
				"internalType": "string",
				"name": "email",
				"type": "string"
			},
			{
				"internalType": "string",
				"name": "password",
				"type": "string"
			}
		],
		"name": "register",
		"outputs": [],
		"stateMutability": "nonpayable",
		"type": "function"
	}
]''';

  // ----------------------------- SIGN UP ---------------------------------

  Future<String> registerUser(String email, String password) async {
    final registerFunction = contract.function("register");

    final txHash = await client.sendTransaction(
      credentials,
      Transaction.callContract(
        contract: contract,
        function: registerFunction,
        parameters: [email, password],
      ),
      chainId: 1337, // SEPOLIA
    );

    return txHash;
  }

  // ----------------------------- SIGN IN ---------------------------------

  Future<bool> loginUser(String email, String password) async {
    final loginFunction = contract.function("login");

    final result = await client.call(
      contract: contract,
      function: loginFunction,
      params: [email, password],
    );

    return result[0] as bool;
  }
}
