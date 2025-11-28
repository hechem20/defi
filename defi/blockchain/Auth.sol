// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract AuthSystem {

    struct User {
        string email;
        bytes32 passwordHash;
        bool exists;
    }

    mapping(address => User) private users;
    mapping(string => address) private emailToAddress;

    event UserRegistered(address user, string email);
    event UserLoggedIn(address user);

    // Sign Up
    function register(string memory email, string memory password) public {
        require(!users[msg.sender].exists, "User already registered");

        bytes32 hashPass = keccak256(abi.encodePacked(password));

        users[msg.sender] = User(email, hashPass, true);
        emailToAddress[email] = msg.sender;

        emit UserRegistered(msg.sender, email);
    }

    // Sign In
    function login(string memory email, string memory password) public view returns (bool) {
        address userAddr = emailToAddress[email];
        require(userAddr != address(0), "Email not found");

        bytes32 hashPass = keccak256(abi.encodePacked(password));

        return users[userAddr].passwordHash == hashPass;
    }
}
