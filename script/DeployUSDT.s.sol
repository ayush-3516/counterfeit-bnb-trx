// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Script, console} from "forge-std/Script.sol";
import {USDT} from "../src/USDT.sol";

/**
 * @title DeployUSDT
 * @dev Deployment script for USDT token on Binance Smart Chain
 * @author Counterfeit BNB TRX
 */
contract DeployUSDT is Script {
    USDT public usdt;
    
    // BSC Mainnet configuration
    uint256 public constant BSC_MAINNET_CHAIN_ID = 56;
    uint256 public constant BSC_TESTNET_CHAIN_ID = 97;
    
    // Initial supply (6 decimals like real USDT)
    uint256 public constant INITIAL_SUPPLY = 1000000 * 10**6; // 1M USDT
    
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerPrivateKey);
        
        console.log("Deploying USDT contract...");
        console.log("Deployer address:", deployer);
        console.log("Deployer balance:", deployer.balance);
        
        vm.startBroadcast(deployerPrivateKey);
        
        // Deploy USDT contract
        usdt = new USDT();
        
        // Mint initial supply to deployer
        usdt.mint(deployer, INITIAL_SUPPLY);
        
        vm.stopBroadcast();
        
        console.log("USDT contract deployed at:", address(usdt));
        console.log("Initial supply minted:", INITIAL_SUPPLY);
        console.log("Deployer USDT balance:", usdt.balanceOf(deployer));
        
        // Save deployment info
        _saveDeploymentInfo();
    }
    
    function _saveDeploymentInfo() internal {
        string memory deploymentInfo = string(abi.encodePacked(
            "USDT Deployment Information\n",
            "==========================\n",
            "Contract Address: ", vm.toString(address(usdt)), "\n",
            "Deployer: ", vm.toString(msg.sender), "\n",
            "Initial Supply: ", vm.toString(INITIAL_SUPPLY), "\n",
            "Token Name: ", usdt.name(), "\n",
            "Token Symbol: ", usdt.symbol(), "\n",
            "Decimals: ", vm.toString(usdt.decimals()), "\n",
            "Owner: ", vm.toString(usdt.getOwner()), "\n"
        ));
        
        vm.writeFile("deployment-info.txt", deploymentInfo);
        console.log("Deployment info saved to deployment-info.txt");
    }
}
