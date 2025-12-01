// SPDX-License-Identifier: MIT
// On indique la version voulu de pragma : supérieur à 0.8.26
pragma solidity ^0.8.26;

//On importe les interfaces
import "./IERC20.sol";

// On initialise les variables
contract MyToken is IERC20 {
    string public name;
    string public symbol;
    uint8 public decimals;
// elle est en private parce qu'elle ne sera utilisé que par le contrat
    uint256 private _totalSupply;

// C'est des pointers comme en C
    mapping(address => uint256) public _balances;
    mapping(address => mapping(address => uint256)) public allowance;
    address public owner;

// On initialise également les event
    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);
    
// On vérifie le propriétaire
    modifier onlyOwner() {
        require(msg.sender == owner, "Seul le proprietaire peut executer cette fonction");
        _;
    }

// On rempli les variables
    constructor() {
        name = "montoken";
        symbol = "vme";
        decimals = 18;
        owner = msg.sender; // On récupère le owner du contrat
        uint256 initialSupply = 1_000_000 * 10**uint256(decimals); // On converti la valeur dans une valeur lisible par la blockchain
        _totalSupply = initialSupply;
        _balances[msg.sender] = initialSupply;
        // On trigger l'event Transfer
        emit Transfer(address(0), msg.sender, initialSupply); //On affiche le supply
    }
    
    function totalSupply() external view override returns (uint256) {
        return _totalSupply;
    }

// On cherche le solde de l'adresse indiqué dans account
    function balanceOf(address account) external view override returns (uint256) {
        return _balances[account];
    }

// On transfert de notre compte vers celui d'un autre
    function transfer(address recipient, uint256 amount) external override returns (bool) {
// On indique les vérifications de la fonction, que le transfert se fasse entre 2 adresses valable, supérieur à 0 et que la valeur envoyé par le sender soit supérieur à sa balance
        require(msg.sender != address(0), "Transfer depuis l'adresse zero interdite");
        require(recipient != address(0), "Transfer vers l'adresse zero interdite");
        require(_balances[msg.sender] >= amount, "Solde insuffisant");
        _balances[msg.sender] -= amount;
        _balances[recipient] += amount;
// On trigger l'event transfert
        emit Transfer(msg.sender, recipient, amount);
        return true;
    }

// On crée la fonction d'allowance
    function approve(address spender, uint256 amount) external override returns (bool) {
        require(spender != address(0), "Approbation vers l'adresse zero interdite");
        allowance[msg.sender][spender] = amount;
        emit Approval(msg.sender, spender, amount);
        return true;
    }

// On transfert d'un compte à un autre
    function transferFrom(address sender, address recipient, uint256 amount) external override returns (bool) {
// Même vérification que pour transfer mais en vérifiant 
        require(sender != address(0), "Transfer depuis l'adresse zero interdite");
        require(recipient != address(0), "Transfer vers l'adresse zero interdite");
        require(_balances[sender] >= amount, "Solde insuffisant");
        require(allowance[sender][msg.sender] >= amount, "Allowance insuffisante");
        _balances[sender] -= amount;
        _balances[recipient] += amount;
        allowance[sender][msg.sender] -= amount;
        emit Transfer(sender, recipient, amount);
        return true;
    }

// On transfère le droit de propriétaire
    function transferOwnership(address newOwner) external onlyOwner {
        require(newOwner != address(0), "Nouveau proprietaire invalide");
        owner = newOwner;
    }
}
