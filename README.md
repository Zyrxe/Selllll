# Biawak (BWK) Token - UUPS Upgradeable ERC20

A professional, secure, and fully-featured ERC20 token built with Solidity ^0.8.26 and OpenZeppelin Upgradeable v5.x contracts. Features automated taxation, governance, anti-bot protection, and upgradeable architecture.

## Features

### Core Token Features
- **ERC20 Standard**: Full ERC20 compliance with voting extension (ERC20Votes)
- **Total Supply**: 1,000,000,000,000 BWK (1 Trillion tokens)
- **Upgradeable**: UUPS proxy pattern for seamless upgrades
- **Pausable**: Emergency pause mechanism for security

### Automated Tax System (5% Total)
- **2% Burn**: Automatic deflationary mechanism
- **2% Rewards**: Distributed to token holders
- **1% Treasury**: Ecosystem development fund
- **Configurable**: Governance can adjust rates (max 10%)
- **Excludable**: Whitelist addresses from fees

### Initial Distribution
| Allocation | Percentage | Amount |
|------------|-----------|---------|
| Team | 15% | 150B BWK |
| Staking | 30% | 300B BWK |
| Treasury | 10% | 100B BWK |
| Liquidity | 1% | 10B BWK |
| Marketing | 10% | 100B BWK |
| Airdrop | 10% | 100B BWK |
| DevFund | 10% | 100B BWK |
| Initial Burn | 5% | 50B BWK |
| Reserve | 9% | 90B BWK |

### Anti-Bot Protection
- **Cooldown Period**: 5 seconds between transactions
- **Launch Mode**: 5-minute whitelist-only trading window
- **Blacklist/Whitelist**: Dynamic address management
- **Bot Detection**: Automatic validation on transfers

### Governance System
- **Decentralized Voting**: ERC20Votes-based governance
- **Timelock Control**: 2-day delay for security
- **Quorum Requirement**: 4% of total supply
- **Voting Period**: 7 days
- **Proposal System**: Create, vote, queue, and execute

### Supporting Contracts
- **RewardDistributor**: Manages reward distribution to holders
- **Treasury**: Secure fund management with role-based access
- **LiquidityManager**: DEX liquidity operations
- **TokenVesting**: Linear vesting for team and dev allocations
- **Security**: Emergency recovery and pause functions

## Project Structure

```
biawak-bwk-token/
├── contracts/
│   ├── BWKToken.sol              # Main token contract
│   ├── BWKTokenV2.sol            # Upgrade example
│   ├── AntiBot.sol               # Anti-bot protection
│   ├── Security.sol              # Emergency functions
│   ├── RewardDistributor.sol     # Reward management
│   ├── Treasury.sol              # Treasury management
│   ├── LiquidityManager.sol      # Liquidity operations
│   ├── TokenVesting.sol          # Vesting schedules
│   ├── governance/
│   │   ├── Voting.sol            # Governance voting
│   │   └── BWKTimelock.sol       # Timelock controller
│   ├── interfaces/
│   │   ├── IRewardDistributor.sol
│   │   └── ILiquidityManager.sol
│   └── libraries/
│       ├── SafeMath.sol          # Safe math operations
│       ├── PercentageMath.sol    # Basis point calculations
│       └── TokenUtils.sol        # Token utilities
├── scripts/
│   ├── deploy_mainnet.js         # Main deployment script
│   ├── deploy_upgrade.js         # Upgrade to V2
│   └── setup_governance.js       # Governance setup
├── config/
│   └── taxRates.json             # Tax configuration
├── docs/
│   ├── tokenomics.md             # Tokenomics details
│   └── deployment_guide.md       # Deployment instructions
├── hardhat.config.js
├── package.json
└── README.md
```

## Installation

### Prerequisites
- Node.js v18 or higher
- npm or yarn

### Install Dependencies
```bash
npm install
```

This installs:
- Hardhat
- OpenZeppelin Contracts Upgradeable v5.x
- Hardhat Upgrades Plugin
- Testing utilities

## Compilation

Compile all contracts:
```bash
npm run compile
```

## Deployment

### 1. Deploy Main Contracts
```bash
npm run deploy:mainnet
```

This will deploy:
- AntiBot contract
- RewardDistributor
- Treasury
- LiquidityManager
- TokenVesting
- BWKToken (main token)

All contracts are immediately active with:
- Tax system enabled (2% + 2% + 1%)
- Initial distribution completed
- Launch mode activated
- Whitelists configured

### 2. Set Up Governance
```bash
npm run setup:governance
```

Deploys and configures:
- BWKTimelock (2-day delay)
- Voting contract
- Governance roles

### 3. Upgrade to V2 (Optional)
```bash
export BWK_TOKEN_ADDRESS=0x_your_proxy_address
npm run deploy:upgrade
```

## Testing

Run the test suite:
```bash
npm test
```

## Configuration

### Tax Rates
Edit `config/taxRates.json`:
```json
{
  "burnBP": 200,
  "rewardBP": 200,
  "treasuryBP": 100
}
```

Basis points: 100 BP = 1%

### Network Configuration
Edit `hardhat.config.js` to add your network:
```javascript
networks: {
  mainnet: {
    url: process.env.MAINNET_RPC_URL,
    accounts: [process.env.PRIVATE_KEY]
  }
}
```

## Usage Examples

### Exclude Address from Fees
```solidity
// Only GOVERNANCE_ROLE
bwkToken.excludeFromFee(address, true);
```

### Update Tax Rates
```solidity
// Only GOVERNANCE_ROLE, max 10% total
bwkToken.setFeeRates(200, 200, 100); // 2%, 2%, 1%
```

### Activate Launch Mode
```solidity
antiBot.activateLaunchMode(); // 5-minute protection
```

### Create Vesting Schedule
```solidity
tokenVesting.createVesting(
  beneficiary,
  startTime,
  cliffDuration,
  vestingDuration,
  totalAmount
);
```

### Distribute Rewards
```solidity
rewardDistributor.distributeRewards(recipientAddresses);
```

## Security Features

### Access Control
- **DEFAULT_ADMIN_ROLE**: System administration
- **GOVERNANCE_ROLE**: Governance operations
- **PAUSER_ROLE**: Emergency pause
- **TREASURY_ROLE**: Treasury operations
- **DISTRIBUTOR_ROLE**: Reward distribution

### Safety Mechanisms
- ReentrancyGuard on critical functions
- SafeERC20 for token operations
- Pausable for emergencies
- Timelock for governance actions
- Multi-signature recommended for admin roles

### Audit Recommendations
Before mainnet deployment:
1. Professional security audit
2. Extensive testnet testing
3. Community code review
4. Gas optimization analysis
5. Upgrade path testing

## Architecture

### UUPS Proxy Pattern
```
User → Proxy (BWKToken) → Implementation (BWKToken Logic)
         ↓
    Storage (Proxy)
```

Benefits:
- Gas-efficient upgrades
- Preserved token address
- Minimal overhead
- Storage safety

### Governance Flow
```
Proposal → Voting (7 days) → Timelock (2 days) → Execution
```

## Documentation

- **[Tokenomics](docs/tokenomics.md)**: Complete tokenomics breakdown
- **[Deployment Guide](docs/deployment_guide.md)**: Step-by-step deployment
- **[OpenZeppelin Docs](https://docs.openzeppelin.com/)**: Contract references

## Contract Addresses

After deployment, update this section with your contract addresses:

```
Network: [Mainnet/Testnet]
BWKToken Proxy: 0x...
AntiBot: 0x...
RewardDistributor: 0x...
Treasury: 0x...
LiquidityManager: 0x...
TokenVesting: 0x...
Voting: 0x...
Timelock: 0x...
```

## Upgrading Contracts

All contracts use UUPS upgradeable pattern:

1. Deploy new implementation
2. Create governance proposal
3. Community voting (7 days)
4. Timelock delay (2 days)
5. Execute upgrade

Only GOVERNANCE_ROLE can authorize upgrades.

## Contributing

This is a production token project. For modifications:
1. Fork the repository
2. Create feature branch
3. Test thoroughly
4. Submit pull request
5. Security review required

## License

MIT License - See LICENSE file for details

## Disclaimer

This smart contract code is provided as-is. Users should:
- Conduct thorough security audits
- Test extensively on testnets
- Understand all risks involved
- Seek professional advice
- Never invest more than you can afford to lose

## Support

- Documentation: See `/docs` folder
- Issues: GitHub Issues
- Community: [Your Discord/Telegram]
- Email: [Your Email]

## Acknowledgments

Built with:
- [OpenZeppelin Contracts](https://openzeppelin.com/contracts/)
- [Hardhat](https://hardhat.org/)
- [Solidity](https://soliditylang.org/)

---

**Biawak (BWK) Token** - Secure, Upgradeable, Community-Governed
