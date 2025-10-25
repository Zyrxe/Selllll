# Biawak (BWK) Token - Solidity Project

## Project Overview
Complete UUPS upgradeable ERC20 token system for Biawak (BWK) token with automated taxation, governance, anti-bot protection, and comprehensive supporting contracts.

## Recent Changes
- **2025-01-24**: Initial project setup with complete contract suite
  - Created BWKToken.sol with 5% automated tax system (2% burn, 2% reward, 1% treasury)
  - Implemented UUPS proxy pattern for all contracts with OpenZeppelin v5.x
  - Added governance system with Voting and 2-day Timelock
  - Created AntiBot protection with cooldown and launch mode
  - Built supporting ecosystem (RewardDistributor, Treasury, LiquidityManager, TokenVesting, Security)
  - Fixed deployment script to properly initialize contracts in correct order
  - Configured Hardhat with Cancun EVM and IR compiler for stack depth issues

## Project Architecture

### Core Contracts
- **BWKToken.sol**: Main ERC20 token with voting, taxes, and anti-bot integration (1T supply)
- **BWKTokenV2.sol**: Upgrade example with emergency recovery and feature toggles
- **AntiBot.sol**: Bot protection (5s cooldown, 5min launch mode, blacklist/whitelist)
- **Security.sol**: Emergency pause and token recovery functions

### Ecosystem Contracts
- **RewardDistributor.sol**: Manages 2% reward distribution to holders
- **Treasury.sol**: Holds 1% treasury tax for marketing, staking, buybacks
- **LiquidityManager.sol**: Handles DEX liquidity operations
- **TokenVesting.sol**: Linear vesting for team (15%) and dev fund (10%) allocations

### Governance
- **Voting.sol**: ERC20Votes-based governance (4% quorum, 7-day voting, 1-day delay)
- **BWKTimelock.sol**: 2-day timelock for secure execution

### Libraries & Interfaces
- **PercentageMath.sol**: Basis point calculations
- **SafeMath.sol**: Safe arithmetic operations
- **TokenUtils.sol**: Common token utility functions
- **IRewardDistributor.sol**: Reward distributor interface
- **ILiquidityManager.sol**: Liquidity manager interface

## Token Distribution
| Allocation | % | Amount (BWK) |
|------------|---|--------------|
| Team | 15% | 150B |
| Staking | 30% | 300B |
| Treasury | 10% | 100B |
| Liquidity | 1% | 10B |
| Marketing | 10% | 100B |
| Airdrop | 10% | 100B |
| DevFund | 10% | 100B |
| Initial Burn | 5% | 50B |
| Reserve | 9% | 90B |

## Tax System
Every transaction (excluding whitelisted addresses):
- **2% Burn** → address(0xdead) for deflation
- **2% Rewards** → RewardDistributor for holder rewards
- **1% Treasury** → Treasury for ecosystem development
- **Total**: 5% per transaction (configurable via governance, max 10%)

## Technology Stack
- **Solidity**: ^0.8.26
- **OpenZeppelin Upgradeable**: v5.x
- **Hardhat**: Deployment and testing framework
- **UUPS Proxy**: Gas-efficient upgradeable pattern
- **EVM Target**: Cancun (with IR compiler)

## Deployment

### Prerequisites
```bash
npm install
```

### Compile Contracts
```bash
npm run compile
```

### Deploy to Network
```bash
# Deploy main contracts
npm run deploy:mainnet

# Set up governance
npm run setup:governance

# Upgrade to V2 (optional)
export BWK_TOKEN_ADDRESS=0x...
npm run deploy:upgrade
```

## Security Features
- Role-based access control (GOVERNANCE_ROLE, PAUSER_ROLE, TREASURY_ROLE, etc.)
- ReentrancyGuard on critical functions
- Pausable for emergencies
- 2-day timelock for governance changes
- Anti-bot protection with configurable parameters
- Safe math and token operations

## User Preferences
- **Coding Style**: Professional, clean, production-ready Solidity
- **Architecture**: Modular design with clear separation of concerns
- **Security**: Multiple layers of protection with role-based access
- **Documentation**: Comprehensive inline comments and external docs

## Development Notes

### Compilation Requirements
- Must use Cancun EVM version for OpenZeppelin v5 compatibility
- IR compiler (`viaIR: true`) required to avoid stack-too-deep errors in BWKToken
- Optimizer set to 200 runs for balanced gas efficiency

### Key Implementation Details
1. SafeERC20 imported from standard package (not upgradeable) in v5
2. TIMELOCK_ADMIN_ROLE replaced with DEFAULT_ADMIN_ROLE in v5
3. Initialize functions can only be called once (use `initializer: false` for delayed init)
4. Tax calculations use basis points (100 BP = 1%) for precision

### Known Issues
- None currently - all contracts compile successfully
- Deployment script properly handles initialization order

## Next Steps
1. Deploy to testnet (Sepolia) for testing
2. Conduct security audit
3. Perform integration testing of all features
4. Deploy to mainnet after thorough validation
5. Set up community governance and renounce admin roles

## Resources
- [OpenZeppelin Contracts](https://docs.openzeppelin.com/contracts/5.x/)
- [Hardhat Documentation](https://hardhat.org/docs)
- [Tokenomics](docs/tokenomics.md)
- [Deployment Guide](docs/deployment_guide.md)
