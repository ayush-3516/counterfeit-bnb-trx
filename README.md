# USDT BEP-20 Token - Complete Replica

A complete replica of USDT (Tether USD) token implemented as a BEP-20 token on Binance Smart Chain using Foundry.

## Features

- **Complete ERC-20/BEP-20 Compliance**: All standard token functions
- **Mint/Burn Functionality**: Owner can mint and burn tokens
- **Pause/Unpause**: Emergency pause functionality
- **Ownership Management**: Transfer and renounce ownership
- **Comprehensive Testing**: Full test suite with edge cases
- **Deployment Scripts**: Ready-to-use deployment and verification scripts
- **BSC Integration**: Optimized for Binance Smart Chain

## Contract Functions

### Standard ERC-20/BEP-20 Functions
- `transfer(address to, uint256 amount)` - Transfer tokens
- `transferFrom(address from, address to, uint256 amount)` - Transfer tokens on behalf
- `approve(address spender, uint256 amount)` - Approve spending
- `allowance(address owner, address spender)` - Check allowance
- `balanceOf(address account)` - Check balance
- `totalSupply()` - Get total supply

### Additional Functions
- `mint(address to, uint256 amount)` - Mint new tokens (owner only)
- `burn(address from, uint256 amount)` - Burn tokens (owner only)
- `pause()` - Pause all transfers (owner only)
- `unpause()` - Unpause transfers (owner only)
- `transferOwnership(address newOwner)` - Transfer ownership
- `renounceOwnership()` - Renounce ownership
- `getOwner()` - Get current owner
- `isPaused()` - Check if paused

## Project Structure

```
├── src/
│   └── USDT.sol                 # Main USDT contract
├── script/
│   ├── DeployUSDT.s.sol        # Deployment script
│   └── VerifyUSDT.s.sol       # Verification script
├── test/
│   └── USDT.t.sol             # Comprehensive test suite
├── foundry.toml               # Foundry configuration
├── env.example               # Environment variables template
└── README.md                 # This file
```

## Setup

1. **Install Foundry** (if not already installed):
   ```bash
   curl -L https://foundry.paradigm.xyz | bash
   source ~/.bashrc
   foundryup
   ```

2. **Clone and setup the project**:
   ```bash
   git clone <repository-url>
   cd counterfeit-bnb-trx
   ```

3. **Install dependencies**:
   ```bash
   forge install
   ```

4. **Copy environment file**:
   ```bash
   cp env.example .env
   ```

5. **Configure environment variables** in `.env`:
   - `PRIVATE_KEY`: Your private key for deployment
   - `BSC_RPC_URL`: BSC mainnet RPC URL
   - `BSCSCAN_API_KEY`: BSCScan API key for verification

## Testing

Run the comprehensive test suite:

```bash
# Run all tests
forge test

# Run tests with verbosity
forge test -vvv

# Run specific test
forge test --match-test testTransfer

# Run fuzz tests
forge test --match-test testFuzz
```

## Deployment

### Deploy to BSC Testnet

```bash
# Deploy to BSC testnet
forge script script/DeployUSDT.s.sol --rpc-url $BSC_TESTNET_RPC_URL --broadcast --verify
```

### Deploy to BSC Mainnet

```bash
# Deploy to BSC mainnet
forge script script/DeployUSDT.s.sol --rpc-url $BSC_RPC_URL --broadcast --verify
```

## Verification

After deployment, verify the contract:

```bash
# Run verification script
forge script script/VerifyUSDT.s.sol --rpc-url $BSC_RPC_URL
```

## Contract Details

- **Name**: Tether USD
- **Symbol**: USDT
- **Decimals**: 6 (same as real USDT)
- **Initial Supply**: 1,000,000 USDT (minted to deployer)
- **Standard**: BEP-20 (compatible with ERC-20)

## Security Features

- **Access Control**: Only owner can mint, burn, pause/unpause
- **Pause Mechanism**: Emergency stop for all transfers
- **Ownership Transfer**: Secure ownership management
- **Input Validation**: All inputs are validated
- **Zero Address Protection**: Prevents transfers to zero address

## Gas Optimization

- Optimized for BSC gas costs
- Efficient storage layout
- Minimal external calls
- Batch operations where possible

## Testing Coverage

- ✅ Basic ERC-20 functionality
- ✅ Mint/Burn operations
- ✅ Pause/Unpause functionality
- ✅ Ownership management
- ✅ Edge cases and error conditions
- ✅ Fuzz testing
- ✅ Integration tests
- ✅ Event emission testing

## Usage Examples

### Basic Transfer
```solidity
// Transfer 100 USDT to user
usdt.transfer(user, 100 * 10**6);
```

### Approve and TransferFrom
```solidity
// Approve spender
usdt.approve(spender, 1000 * 10**6);

// Spender transfers on behalf
usdt.transferFrom(owner, recipient, 500 * 10**6);
```

### Owner Functions
```solidity
// Mint new tokens
usdt.mint(recipient, 10000 * 10**6);

// Burn tokens
usdt.burn(holder, 5000 * 10**6);

// Pause transfers
usdt.pause();

// Unpause transfers
usdt.unpause();
```

## License

MIT License - See LICENSE file for details.

## Disclaimer

This is a replica for educational purposes. Use responsibly and in accordance with local laws and regulations.