// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Test, console} from "forge-std/Test.sol";
import {USDT} from "../src/USDT.sol";

/**
 * @title USDTTest
 * @dev Comprehensive test suite for USDT token
 * @author Counterfeit BNB TRX
 */
contract USDTTest is Test {
    USDT public usdt;
    address public owner;
    address public user1;
    address public user2;
    address public user3;
    
    uint256 public constant INITIAL_SUPPLY = 1000000 * 10**6; // 1M USDT
    uint256 public constant MINT_AMOUNT = 100000 * 10**6; // 100K USDT
    uint256 public constant TRANSFER_AMOUNT = 10000 * 10**6; // 10K USDT
    
    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    event Paused(address account);
    event Unpaused(address account);
    event Mint(address indexed to, uint256 amount);
    event Burn(address indexed from, uint256 amount);
    
    function setUp() public {
        owner = address(this);
        user1 = makeAddr("user1");
        user2 = makeAddr("user2");
        user3 = makeAddr("user3");
        
        usdt = new USDT();
        
        // Mint initial supply to owner
        usdt.mint(owner, INITIAL_SUPPLY);
    }
    
    // ============ Constructor Tests ============
    
    function testConstructor() public {
        assertEq(usdt.name(), "Tether USD");
        assertEq(usdt.symbol(), "USDT");
        assertEq(usdt.decimals(), 6);
        assertEq(usdt.getOwner(), owner);
        assertEq(usdt.totalSupply(), INITIAL_SUPPLY);
        assertEq(usdt.balanceOf(owner), INITIAL_SUPPLY);
        assertFalse(usdt.isPaused());
    }
    
    // ============ Basic ERC-20 Tests ============
    
    function testTransfer() public {
        uint256 amount = TRANSFER_AMOUNT;
        
        vm.expectEmit(true, true, false, true);
        emit Transfer(owner, user1, amount);
        
        bool success = usdt.transfer(user1, amount);
        assertTrue(success);
        assertEq(usdt.balanceOf(owner), INITIAL_SUPPLY - amount);
        assertEq(usdt.balanceOf(user1), amount);
    }
    
    function testTransferInsufficientBalance() public {
        uint256 amount = INITIAL_SUPPLY + 1;
        
        vm.expectRevert("USDT: insufficient balance");
        usdt.transfer(user1, amount);
    }
    
    function testTransferToZeroAddress() public {
        vm.expectRevert("USDT: zero address");
        usdt.transfer(address(0), TRANSFER_AMOUNT);
    }
    
    function testTransferFrom() public {
        uint256 amount = TRANSFER_AMOUNT;
        
        // First approve
        usdt.approve(user1, amount);
        assertEq(usdt.allowance(owner, user1), amount);
        
        // Transfer from
        vm.prank(user1);
        vm.expectEmit(true, true, false, true);
        emit Transfer(owner, user2, amount);
        
        bool success = usdt.transferFrom(owner, user2, amount);
        assertTrue(success);
        assertEq(usdt.balanceOf(owner), INITIAL_SUPPLY - amount);
        assertEq(usdt.balanceOf(user2), amount);
        assertEq(usdt.allowance(owner, user1), 0);
    }
    
    function testTransferFromInsufficientAllowance() public {
        uint256 amount = TRANSFER_AMOUNT;
        
        usdt.approve(user1, amount - 1);
        
        vm.prank(user1);
        vm.expectRevert("USDT: insufficient allowance");
        usdt.transferFrom(owner, user2, amount);
    }
    
    function testApprove() public {
        uint256 amount = TRANSFER_AMOUNT;
        
        vm.expectEmit(true, true, false, true);
        emit Approval(owner, user1, amount);
        
        bool success = usdt.approve(user1, amount);
        assertTrue(success);
        assertEq(usdt.allowance(owner, user1), amount);
    }
    
    function testIncreaseAllowance() public {
        uint256 initialAmount = 1000 * 10**6;
        uint256 increaseAmount = 500 * 10**6;
        
        usdt.approve(user1, initialAmount);
        
        vm.expectEmit(true, true, false, true);
        emit Approval(owner, user1, initialAmount + increaseAmount);
        
        bool success = usdt.increaseAllowance(user1, increaseAmount);
        assertTrue(success);
        assertEq(usdt.allowance(owner, user1), initialAmount + increaseAmount);
    }
    
    function testDecreaseAllowance() public {
        uint256 initialAmount = 1000 * 10**6;
        uint256 decreaseAmount = 300 * 10**6;
        
        usdt.approve(user1, initialAmount);
        
        vm.expectEmit(true, true, false, true);
        emit Approval(owner, user1, initialAmount - decreaseAmount);
        
        bool success = usdt.decreaseAllowance(user1, decreaseAmount);
        assertTrue(success);
        assertEq(usdt.allowance(owner, user1), initialAmount - decreaseAmount);
    }
    
    function testDecreaseAllowanceBelowZero() public {
        uint256 initialAmount = 1000 * 10**6;
        uint256 decreaseAmount = 1500 * 10**6;
        
        usdt.approve(user1, initialAmount);
        
        vm.expectRevert("USDT: decreased allowance below zero");
        usdt.decreaseAllowance(user1, decreaseAmount);
    }
    
    // ============ Mint and Burn Tests ============
    
    function testMint() public {
        uint256 amount = MINT_AMOUNT;
        
        vm.expectEmit(true, false, false, true);
        emit Mint(user1, amount);
        
        vm.expectEmit(true, true, false, true);
        emit Transfer(address(0), user1, amount);
        
        usdt.mint(user1, amount);
        assertEq(usdt.balanceOf(user1), amount);
        assertEq(usdt.totalSupply(), INITIAL_SUPPLY + amount);
    }
    
    function testMintOnlyOwner() public {
        vm.prank(user1);
        vm.expectRevert("USDT: caller is not the owner");
        usdt.mint(user2, MINT_AMOUNT);
    }
    
    function testBurn() public {
        uint256 amount = TRANSFER_AMOUNT;
        
        // First transfer some tokens to user1
        usdt.transfer(user1, amount);
        
        vm.expectEmit(true, false, false, true);
        emit Burn(user1, amount);
        
        vm.expectEmit(true, true, false, true);
        emit Transfer(user1, address(0), amount);
        
        usdt.burn(user1, amount);
        assertEq(usdt.balanceOf(user1), 0);
        assertEq(usdt.totalSupply(), INITIAL_SUPPLY - amount);
    }
    
    function testBurnInsufficientBalance() public {
        uint256 amount = INITIAL_SUPPLY + 1;
        
        vm.expectRevert("USDT: insufficient balance to burn");
        usdt.burn(user1, amount);
    }
    
    function testBurnOnlyOwner() public {
        vm.prank(user1);
        vm.expectRevert("USDT: caller is not the owner");
        usdt.burn(user2, TRANSFER_AMOUNT);
    }
    
    // ============ Pause/Unpause Tests ============
    
    function testPause() public {
        vm.expectEmit(true, false, false, true);
        emit Paused(owner);
        
        usdt.pause();
        assertTrue(usdt.isPaused());
    }
    
    function testPauseOnlyOwner() public {
        vm.prank(user1);
        vm.expectRevert("USDT: caller is not the owner");
        usdt.pause();
    }
    
    function testPauseAlreadyPaused() public {
        usdt.pause();
        
        vm.expectRevert("USDT: token is already paused");
        usdt.pause();
    }
    
    function testUnpause() public {
        usdt.pause();
        
        vm.expectEmit(true, false, false, true);
        emit Unpaused(owner);
        
        usdt.unpause();
        assertFalse(usdt.isPaused());
    }
    
    function testUnpauseOnlyOwner() public {
        usdt.pause();
        
        vm.prank(user1);
        vm.expectRevert("USDT: caller is not the owner");
        usdt.unpause();
    }
    
    function testUnpauseNotPaused() public {
        vm.expectRevert("USDT: token is not paused");
        usdt.unpause();
    }
    
    function testTransferWhenPaused() public {
        usdt.pause();
        
        vm.expectRevert("USDT: token transfer while paused");
        usdt.transfer(user1, TRANSFER_AMOUNT);
    }
    
    function testTransferFromWhenPaused() public {
        usdt.approve(user1, TRANSFER_AMOUNT);
        usdt.pause();
        
        vm.prank(user1);
        vm.expectRevert("USDT: token transfer while paused");
        usdt.transferFrom(owner, user2, TRANSFER_AMOUNT);
    }
    
    function testApproveWhenPaused() public {
        usdt.pause();
        
        vm.expectRevert("USDT: token transfer while paused");
        usdt.approve(user1, TRANSFER_AMOUNT);
    }
    
    // ============ Ownership Tests ============
    
    function testTransferOwnership() public {
        vm.expectEmit(true, true, false, true);
        emit OwnershipTransferred(owner, user1);
        
        usdt.transferOwnership(user1);
        assertEq(usdt.getOwner(), user1);
    }
    
    function testTransferOwnershipOnlyOwner() public {
        vm.prank(user1);
        vm.expectRevert("USDT: caller is not the owner");
        usdt.transferOwnership(user2);
    }
    
    function testTransferOwnershipToZero() public {
        vm.expectRevert("USDT: zero address");
        usdt.transferOwnership(address(0));
    }
    
    function testRenounceOwnership() public {
        vm.expectEmit(true, true, false, true);
        emit OwnershipTransferred(owner, address(0));
        
        usdt.renounceOwnership();
        assertEq(usdt.getOwner(), address(0));
    }
    
    function testRenounceOwnershipOnlyOwner() public {
        vm.prank(user1);
        vm.expectRevert("USDT: caller is not the owner");
        usdt.renounceOwnership();
    }
    
    // ============ Edge Cases and Fuzz Tests ============
    
    function testFuzzTransfer(uint256 amount) public {
        amount = bound(amount, 1, INITIAL_SUPPLY);
        
        bool success = usdt.transfer(user1, amount);
        assertTrue(success);
        assertEq(usdt.balanceOf(user1), amount);
        assertEq(usdt.balanceOf(owner), INITIAL_SUPPLY - amount);
    }
    
    function testFuzzMint(uint256 amount) public {
        amount = bound(amount, 1, type(uint256).max - INITIAL_SUPPLY);
        
        usdt.mint(user1, amount);
        assertEq(usdt.balanceOf(user1), amount);
        assertEq(usdt.totalSupply(), INITIAL_SUPPLY + amount);
    }
    
    function testFuzzBurn(uint256 amount) public {
        amount = bound(amount, 1, INITIAL_SUPPLY);
        
        usdt.burn(owner, amount);
        assertEq(usdt.balanceOf(owner), INITIAL_SUPPLY - amount);
        assertEq(usdt.totalSupply(), INITIAL_SUPPLY - amount);
    }
    
    // ============ Integration Tests ============
    
    function testCompleteFlow() public {
        uint256 amount = TRANSFER_AMOUNT;
        
        // 1. Transfer to user1
        usdt.transfer(user1, amount);
        assertEq(usdt.balanceOf(user1), amount);
        
        // 2. User1 approves user2
        vm.prank(user1);
        usdt.approve(user2, amount);
        
        // 3. User2 transfers from user1 to user3
        vm.prank(user2);
        usdt.transferFrom(user1, user3, amount);
        
        assertEq(usdt.balanceOf(user1), 0);
        assertEq(usdt.balanceOf(user3), amount);
        assertEq(usdt.allowance(user1, user2), 0);
    }
    
    function testPauseUnpauseFlow() public {
        uint256 amount = TRANSFER_AMOUNT;
        
        // Transfer before pause
        usdt.transfer(user1, amount);
        assertEq(usdt.balanceOf(user1), amount);
        
        // Pause
        usdt.pause();
        assertTrue(usdt.isPaused());
        
        // Try to transfer while paused (should fail)
        vm.expectRevert("USDT: token transfer while paused");
        usdt.transfer(user2, amount);
        
        // Unpause
        usdt.unpause();
        assertFalse(usdt.isPaused());
        
        // Transfer after unpause (should work)
        usdt.transfer(user2, amount);
        assertEq(usdt.balanceOf(user2), amount);
    }
}
