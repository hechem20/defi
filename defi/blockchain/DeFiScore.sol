// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

interface IERC20 {
    function transferFrom(address sender, address recipient, uint amount) external returns (bool);
    function transfer(address to, uint amount) external returns (bool);
    function balanceOf(address account) external view returns (uint);
}

contract IAWallet {

    IERC20 public usdt;

    constructor(address _usdt) {
        usdt = IERC20(_usdt);
    }

    // Solde USDT par utilisateur
    mapping(address => uint256) public usdtBalance;

    struct CryptoAllocation {
        string symbol;
        uint256 usdtValue;
        uint256 cryptoAmount;
        uint256 timestamp;
    }

    mapping(address => CryptoAllocation[]) public allocations;

    event Deposit(address indexed user, uint256 amount);
    event Withdraw(address indexed user, uint256 amount);
    event Converted(
        address indexed user,
        string symbol,
        uint256 usdtValue,
        uint256 cryptoAmount
    );

    // Déposer USDT pour un wallet spécifique
    function depositUSDT(address user, uint256 amount) external {
        require(amount > 0, "Montant invalide");
        require(user != address(0), "Adresse invalide");

        usdt.transferFrom(user, address(this), amount);
        usdtBalance[user] += amount;

        emit Deposit(user, amount);
    }

    // Retirer USDT par l'utilisateur lui-même
    function withdrawUSDT(uint256 amount) external {
        require(usdtBalance[msg.sender] >= amount, "Solde insuffisant");

        usdtBalance[msg.sender] -= amount;
        usdt.transfer(msg.sender, amount);

        emit Withdraw(msg.sender, amount);
    }

    // Stocker allocation IA pour un wallet spécifique
    function storeConversion(address user, string calldata symbol, uint256 usdtValue, uint256 cryptoAmount) external {
        require(usdtBalance[user] >= usdtValue, "Pas assez d'USDT");
        require(user != address(0), "Adresse invalide");

        usdtBalance[user] -= usdtValue;

        allocations[user].push(
            CryptoAllocation(
                symbol,
                usdtValue,
                cryptoAmount,
                block.timestamp
            )
        );

        emit Converted(user, symbol, usdtValue, cryptoAmount);
    }

    // Lire allocations IA d'un user
    function getAllocations(address user)
        external
        view
        returns (CryptoAllocation[] memory)
    {
        return allocations[user];
    }
}
