// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Script, console} from "forge-std/Script.sol";
import {USDT} from "../src/USDT.sol";

/**
 * @title InteractWithUSDT
 * @dev Script to interact with deployed USDT contract
 * @author Counterfeit BNB TRX
 */
contract InteractWithUSDT is Script {
    USDT public usdt;
    
    function run() external {
        address contractAddress = vm.envAddress("CONTRACT_ADDRESS");
        uint256 privateKey = vm.envUint("PRIVATE_KEY");
        address user = vm.addr(privateKey);
        
        console.log("=== USDT Contract Interaction ===");
        console.log("Contract Address:", contractAddress);
        console.log("User:", user);
        
        // Connect to deployed contract
        usdt = USDT(contractAddress);
        
        vm.startBroadcast(privateKey);
        
        // Display contract information
        _displayContractInfo();
        
        // Example interactions (uncomment as needed)
        // _exampleInteractions();
        
        vm.stopBroadcast();
    }
    
    function _displayContractInfo() internal view {
        console.log("\n=== Contract Information ===");
        console.log("Name:", usdt.name());
        console.log("Symbol:", usdt.symbol());
        console.log("Decimals:", usdt.decimals());
        console.log("Total Supply:", usdt.totalSupply() / 1e6, "USDT");
        console.log("Owner:", usdt.getOwner());
        console.log("Paused:", usdt.isPaused());
        console.log("User Balance:", usdt.balanceOf(msg.sender) / 1e6, "USDT");
    }
    
    function _exampleInteractions() internal {
        console.log("\n=== Example Interactions ===");
        
        // Example 1: Transfer tokens
        address recipient = makeAddr("recipient");
        uint256 transferAmount = 1000 * 10**6; // 1000 USDT
        
        if (usdt.balanceOf(msg.sender) >= transferAmount) {
            usdt.transfer(recipient, transferAmount);
            console.log("Transferred", transferAmount / 1e6, "USDT to", recipient);
        } else {
            console.log("Insufficient balance for transfer");
        }
        
        // Example 2: Approve tokens
        address spender = makeAddr("spender");
        uint256 approveAmount = 5000 * 10**6; // 5000 USDT
        
        usdt.approve(spender, approveAmount);
        console.log("Approved", approveAmount / 1e6, "USDT for", spender);
        
        // Example 3: Mint tokens (owner only)
        if (msg.sender == usdt.getOwner()) {
            address mintTo = makeAddr("mintTo");
            uint256 mintAmount = 10000 * 10**6; // 10000 USDT
            
            usdt.mint(mintTo, mintAmount);
            console.log("Minted", mintAmount / 1e6, "USDT to", mintTo);
        } else {
            console.log("Only owner can mint tokens");
        }
    }
    
    // Function to pause the contract (owner only)
    function pauseContract() external {
        uint256 privateKey = vm.envUint("PRIVATE_KEY");
        address user = vm.addr(privateKey);
        
        require(user == usdt.getOwner(), "Only owner can pause");
        
        vm.startBroadcast(privateKey);
        usdt.pause();
        vm.stopBroadcast();
        
        console.log("Contract paused successfully");
    }
    
    // Function to unpause the contract (owner only)
    function unpauseContract() external {
        uint256 privateKey = vm.envUint("PRIVATE_KEY");
        address user = vm.addr(privateKey);
        
        require(user == usdt.getOwner(), "Only owner can unpause");
        
        vm.startBroadcast(privateKey);
        usdt.unpause();
        vm.stopBroadcast();
        
        console.log("Contract unpaused successfully");
    }
    
    // Function to mint tokens (owner only)
    function mintTokens(address to, uint256 amount) external {
        uint256 privateKey = vm.envUint("PRIVATE_KEY");
        address user = vm.addr(privateKey);
        
        require(user == usdt.getOwner(), "Only owner can mint");
        
        vm.startBroadcast(privateKey);
        usdt.mint(to, amount);
        vm.stopBroadcast();
        
        console.log("Minted", amount / 1e6, "USDT to", to);
    }
    
    // Function to burn tokens (owner only)
    function burnTokens(address from, uint256 amount) external {
        uint256 privateKey = vm.envUint("PRIVATE_KEY");
        address user = vm.addr(privateKey);
        
        require(user == usdt.getOwner(), "Only owner can burn");
        
        vm.startBroadcast(privateKey);
        usdt.burn(from, amount);
        vm.stopBroadcast();
        
        console.log("Burned", amount / 1e6, "USDT from", from);
    }
}
