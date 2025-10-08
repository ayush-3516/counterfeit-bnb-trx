// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Script, console} from "forge-std/Script.sol";
import {USDT} from "../src/USDT.sol";

/**
 * @title DeployToBSC
 * @dev Deployment script specifically for BSC networks
 * @author Counterfeit BNB TRX
 */
contract DeployToBSC is Script {
    USDT public usdt;
    
    // Network configurations
    uint256 public constant BSC_MAINNET_CHAIN_ID = 56;
    uint256 public constant BSC_TESTNET_CHAIN_ID = 97;
    
    // Token configuration
    uint256 public constant INITIAL_SUPPLY = 1000000 * 10**6; // 1M USDT
    uint256 public constant MINT_AMOUNT = 500000 * 10**6; // 500K USDT for additional minting
    
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerPrivateKey);
        uint256 chainId = block.chainid;
        
        console.log("=== BSC USDT Deployment ===");
        console.log("Chain ID:", chainId);
        console.log("Deployer:", deployer);
        console.log("Deployer balance:", deployer.balance / 1e18, "BNB");
        
        // Check if we have enough BNB for deployment
        require(deployer.balance >= 0.01 ether, "Insufficient BNB for deployment");
        
        vm.startBroadcast(deployerPrivateKey);
        
        // Deploy USDT contract
        usdt = new USDT();
        console.log("USDT contract deployed at:", address(usdt));
        
        // Mint initial supply to deployer
        usdt.mint(deployer, INITIAL_SUPPLY);
        console.log("Initial supply minted:", INITIAL_SUPPLY / 1e6, "USDT");
        
        // Mint additional supply for testing
        usdt.mint(deployer, MINT_AMOUNT);
        console.log("Additional supply minted:", MINT_AMOUNT / 1e6, "USDT");
        
        vm.stopBroadcast();
        
        // Display final information
        console.log("\n=== Deployment Summary ===");
        console.log("Contract Address:", address(usdt));
        console.log("Total Supply:", usdt.totalSupply() / 1e6, "USDT");
        console.log("Deployer Balance:", usdt.balanceOf(deployer) / 1e6, "USDT");
        console.log("Owner:", usdt.getOwner());
        console.log("Paused:", usdt.isPaused());
        
        // Save deployment information
        _saveDeploymentInfo();
        
        // Display next steps
        console.log("\n=== Next Steps ===");
        console.log("1. Verify contract on BSCScan");
        console.log("2. Set CONTRACT_ADDRESS in .env file");
        console.log("3. Run verification script");
    }
    
    function _saveDeploymentInfo() internal {
        string memory deploymentInfo = string(abi.encodePacked(
            "BSC USDT Deployment Information\n",
            "===============================\n",
            "Network: ", _getNetworkName(), "\n",
            "Chain ID: ", vm.toString(block.chainid), "\n",
            "Contract Address: ", vm.toString(address(usdt)), "\n",
            "Deployer: ", vm.toString(msg.sender), "\n",
            "Deployment Block: ", vm.toString(block.number), "\n",
            "Deployment Time: ", vm.toString(block.timestamp), "\n",
            "Gas Used: ", vm.toString(gasleft()), "\n",
            "Token Name: ", usdt.name(), "\n",
            "Token Symbol: ", usdt.symbol(), "\n",
            "Decimals: ", vm.toString(usdt.decimals()), "\n",
            "Total Supply: ", vm.toString(usdt.totalSupply() / 1e6), " USDT\n",
            "Owner: ", vm.toString(usdt.getOwner()), "\n",
            "Paused: ", usdt.isPaused() ? "Yes" : "No", "\n"
        ));
        
        vm.writeFile("bsc-deployment-info.txt", deploymentInfo);
        console.log("Deployment info saved to bsc-deployment-info.txt");
    }
    
    function _getNetworkName() internal view returns (string memory) {
        if (block.chainid == BSC_MAINNET_CHAIN_ID) {
            return "BSC Mainnet";
        } else if (block.chainid == BSC_TESTNET_CHAIN_ID) {
            return "BSC Testnet";
        } else {
            return "Unknown Network";
        }
    }
}
