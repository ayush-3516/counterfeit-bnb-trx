// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

/**
 * @title USDT (Tether USD) - BEP-20 Token
 * @dev A complete replica of USDT with all standard ERC-20 and BEP-20 functions
 * @author Counterfeit BNB TRX
 */
contract USDT {
    string public constant name = "Tether USD";
    string public constant symbol = "USDT";
    uint8 public constant decimals = 6;
    uint256 public totalSupply;
    
    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;
    
    address public owner;
    bool public paused = false;
    
    // Events
    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    event Paused(address account);
    event Unpaused(address account);
    event Mint(address indexed to, uint256 amount);
    event Burn(address indexed from, uint256 amount);
    
    // Modifiers
    modifier onlyOwner() {
        require(msg.sender == owner, "USDT: caller is not the owner");
        _;
    }
    
    modifier whenNotPaused() {
        require(!paused, "USDT: token transfer while paused");
        _;
    }
    
    modifier validAddress(address addr) {
        require(addr != address(0), "USDT: zero address");
        _;
    }
    
    constructor() {
        owner = msg.sender;
        totalSupply = 0;
    }
    
    // totalSupply and balanceOf are already available as public state variables
    
    /**
     * @dev Transfer tokens to a specified address
     * @param to The address to transfer to
     * @param amount The amount to be transferred
     * @return success True if the transfer was successful
     */
    function transfer(address to, uint256 amount) external whenNotPaused validAddress(to) returns (bool) {
        require(balanceOf[msg.sender] >= amount, "USDT: insufficient balance");
        
        balanceOf[msg.sender] -= amount;
        balanceOf[to] += amount;
        
        emit Transfer(msg.sender, to, amount);
        return true;
    }
    
    /**
     * @dev Transfer tokens from one address to another
     * @param from The address to transfer from
     * @param to The address to transfer to
     * @param amount The amount to be transferred
     * @return success True if the transfer was successful
     */
    function transferFrom(address from, address to, uint256 amount) external whenNotPaused validAddress(to) returns (bool) {
        require(balanceOf[from] >= amount, "USDT: insufficient balance");
        require(allowance[from][msg.sender] >= amount, "USDT: insufficient allowance");
        
        balanceOf[from] -= amount;
        balanceOf[to] += amount;
        allowance[from][msg.sender] -= amount;
        
        emit Transfer(from, to, amount);
        return true;
    }
    
    /**
     * @dev Approve the passed address to spend the specified amount of tokens
     * @param spender The address which will spend the funds
     * @param amount The amount of tokens to be spent
     * @return success True if the approval was successful
     */
    function approve(address spender, uint256 amount) external whenNotPaused validAddress(spender) returns (bool) {
        allowance[msg.sender][spender] = amount;
        emit Approval(msg.sender, spender, amount);
        return true;
    }
    
    /**
     * @dev Increase the amount of tokens that an owner allowed to a spender
     * @param spender The address which will spend the funds
     * @param addedValue The amount of tokens to increase the allowance by
     * @return success True if the operation was successful
     */
    function increaseAllowance(address spender, uint256 addedValue) external whenNotPaused validAddress(spender) returns (bool) {
        allowance[msg.sender][spender] += addedValue;
        emit Approval(msg.sender, spender, allowance[msg.sender][spender]);
        return true;
    }
    
    /**
     * @dev Decrease the amount of tokens that an owner allowed to a spender
     * @param spender The address which will spend the funds
     * @param subtractedValue The amount of tokens to decrease the allowance by
     * @return success True if the operation was successful
     */
    function decreaseAllowance(address spender, uint256 subtractedValue) external whenNotPaused validAddress(spender) returns (bool) {
        require(allowance[msg.sender][spender] >= subtractedValue, "USDT: decreased allowance below zero");
        allowance[msg.sender][spender] -= subtractedValue;
        emit Approval(msg.sender, spender, allowance[msg.sender][spender]);
        return true;
    }
    
    /**
     * @dev Mint new tokens to a specified address
     * @param to The address to mint tokens to
     * @param amount The amount of tokens to mint
     */
    function mint(address to, uint256 amount) external onlyOwner validAddress(to) {
        totalSupply += amount;
        balanceOf[to] += amount;
        emit Mint(to, amount);
        emit Transfer(address(0), to, amount);
    }
    
    /**
     * @dev Burn tokens from a specified address
     * @param from The address to burn tokens from
     * @param amount The amount of tokens to burn
     */
    function burn(address from, uint256 amount) external onlyOwner validAddress(from) {
        require(balanceOf[from] >= amount, "USDT: insufficient balance to burn");
        totalSupply -= amount;
        balanceOf[from] -= amount;
        emit Burn(from, amount);
        emit Transfer(from, address(0), amount);
    }
    
    /**
     * @dev Pause token transfers
     */
    function pause() external onlyOwner {
        require(!paused, "USDT: token is already paused");
        paused = true;
        emit Paused(msg.sender);
    }
    
    /**
     * @dev Unpause token transfers
     */
    function unpause() external onlyOwner {
        require(paused, "USDT: token is not paused");
        paused = false;
        emit Unpaused(msg.sender);
    }
    
    /**
     * @dev Transfer ownership of the contract
     * @param newOwner The address of the new owner
     */
    function transferOwnership(address newOwner) external onlyOwner validAddress(newOwner) {
        address oldOwner = owner;
        owner = newOwner;
        emit OwnershipTransferred(oldOwner, newOwner);
    }
    
    /**
     * @dev Renounce ownership of the contract
     */
    function renounceOwnership() external onlyOwner {
        address oldOwner = owner;
        owner = address(0);
        emit OwnershipTransferred(oldOwner, address(0));
    }
    
    /**
     * @dev Get the current owner of the contract
     * @return The address of the current owner
     */
    function getOwner() external view returns (address) {
        return owner;
    }
    
    /**
     * @dev Check if the contract is paused
     * @return True if the contract is paused
     */
    function isPaused() external view returns (bool) {
        return paused;
    }
    
    /**
     * @dev Emergency function to recover accidentally sent tokens
     * @param token The token contract address
     * @param amount The amount of tokens to recover
     */
    function recoverToken(address token, uint256 amount) external onlyOwner {
        require(token != address(this), "USDT: cannot recover USDT tokens");
        IERC20(token).transfer(owner, amount);
    }
    
    /**
     * @dev Emergency function to recover accidentally sent ETH
     */
    function recoverETH() external onlyOwner {
        payable(owner).transfer(address(this).balance);
    }
}

/**
 * @title IERC20
 * @dev Interface for ERC20 token standard
 */
interface IERC20 {
    function transfer(address to, uint256 amount) external returns (bool);
    function transferFrom(address from, address to, uint256 amount) external returns (bool);
    function balanceOf(address account) external view returns (uint256);
}
