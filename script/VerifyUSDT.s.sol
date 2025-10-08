// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Script, console} from "forge-std/Script.sol";

/**
 * @title VerifyUSDT
 * @dev Verification script for USDT contract on BSC
 * @author Counterfeit BNB TRX
 */
contract VerifyUSDT is Script {
    
    function run() external {
        string memory contractAddress = vm.envString("CONTRACT_ADDRESS");
        string memory rpcUrl = vm.envString("BSC_RPC_URL");
        
        console.log("Verifying USDT contract...");
        console.log("Contract Address:", contractAddress);
        console.log("RPC URL:", rpcUrl);
        
        // Build verification command
        string[] memory verifyCmd = new string[](8);
        verifyCmd[0] = "forge";
        verifyCmd[1] = "verify-contract";
        verifyCmd[2] = contractAddress;
        verifyCmd[3] = "USDT";
        verifyCmd[4] = "--rpc-url";
        verifyCmd[5] = rpcUrl;
        verifyCmd[6] = "--etherscan-api-key";
        verifyCmd[7] = vm.envString("BSCSCAN_API_KEY");
        
        // Execute verification
        vm.ffi(verifyCmd);
        
        console.log("Contract verification completed!");
        console.log("Check BSCScan for verification status");
    }
    
    function verifyWithConstructorArgs() external {
        string memory contractAddress = vm.envString("CONTRACT_ADDRESS");
        string memory rpcUrl = vm.envString("BSC_RPC_URL");
        
        console.log("Verifying USDT contract with constructor args...");
        
        // Build verification command with constructor args
        string[] memory verifyCmd = new string[](10);
        verifyCmd[0] = "forge";
        verifyCmd[1] = "verify-contract";
        verifyCmd[2] = contractAddress;
        verifyCmd[3] = "USDT";
        verifyCmd[4] = "--rpc-url";
        verifyCmd[5] = rpcUrl;
        verifyCmd[6] = "--etherscan-api-key";
        verifyCmd[7] = vm.envString("BSCSCAN_API_KEY");
        verifyCmd[8] = "--constructor-args";
        verifyCmd[9] = "0x"; // No constructor args for USDT
        
        // Execute verification
        vm.ffi(verifyCmd);
        
        console.log("Contract verification with constructor args completed!");
    }
}
