# Biawak (BWK) Token - Tokenomics

## Overview
Biawak (BWK) is a fully upgradeable ERC20 token built on the UUPS (Universal Upgradeable Proxy Standard) pattern, featuring an automated tax system, governance mechanisms, and anti-bot protection.

## Token Details
- **Name**: Biawak
- **Symbol**: BWK
- **Decimals**: 18
- **Total Supply**: 1,000,000,000,000 BWK (1 Trillion)
- **Blockchain**: Ethereum (and EVM-compatible chains)
- **Standard**: ERC20 with ERC20Votes extension

## Tax System (5% Total)
Every transaction (excluding whitelisted addresses) is subject to a 5% tax automatically distributed as follows:

### Tax Breakdown
- **2% Burn** (200 basis points): Tokens are sent to the burn address (0xdead), permanently reducing circulating supply
- **2% Rewards** (200 basis points): Tokens are sent to the RewardDistributor contract for distribution to holders
- **1% Treasury** (100 basis points): Tokens are sent to the Treasury contract for ecosystem development

### Tax Configuration
- Tax rates are configurable by governance
- Maximum total tax is capped at 10% for safety
- Certain addresses can be excluded from fees (contracts, liquidity pools, etc.)

## Initial Distribution

The 1 trillion BWK tokens are distributed as follows at deployment:

| Allocation | Percentage | Amount (BWK) | Purpose |
|------------|-----------|--------------|---------|
| **Team** | 15% | 150,000,000,000 | Core team allocation with vesting |
| **Staking** | 30% | 300,000,000,000 | Staking rewards pool |
| **Treasury** | 10% | 100,000,000,000 | Ecosystem development fund |
| **Liquidity** | 1% | 10,000,000,000 | Initial DEX liquidity |
| **Marketing** | 10% | 100,000,000,000 | Marketing and partnerships |
| **Airdrop** | 10% | 100,000,000,000 | Community airdrops and incentives |
| **DevFund** | 10% | 100,000,000,000 | Development fund with vesting |
| **Burn** | 5% | 50,000,000,000 | Initial burn (sent to 0xdead) |
| **Reserve** | 9% | 90,000,000,000 | Strategic reserve |
| **TOTAL** | 100% | 1,000,000,000,000 | |

## Allocation Details

### Team Allocation (15%)
- Subject to linear vesting via TokenVesting contract
- Recommended cliff: 6-12 months
- Vesting duration: 24-48 months
- Ensures long-term team commitment

### Staking Pool (30%)
- Largest allocation for long-term holder rewards
- Distributed over time through staking mechanisms
- Incentivizes holding and network participation

### Treasury (10%)
- Controlled by governance via timelock
- Used for:
  - Marketing campaigns
  - Staking pool funding
  - Token buybacks
  - Strategic partnerships
  - Ecosystem development

### Liquidity (1%)
- Initial DEX liquidity provision
- Managed by LiquidityManager contract
- Additional liquidity can be added through governance

### Marketing (10%)
- Promotional activities
- Partnership development
- Community growth initiatives
- Managed by Treasury with TREASURY_ROLE

### Airdrop (10%)
- Community rewards
- Early adopter incentives
- Partnership distributions
- Growth campaigns

### DevFund (10%)
- Subject to linear vesting via TokenVesting contract
- Continuous development funding
- Infrastructure improvements
- Security audits

### Initial Burn (5%)
- Immediate supply reduction
- Creates deflationary pressure
- Tokens permanently removed from circulation

### Reserve (9%)
- Strategic reserve for unforeseen needs
- Emergency funding
- Opportunity captures
- Controlled by governance

## Deflationary Mechanism

BWK implements multiple deflationary features:

1. **Transaction Burns**: 2% of every transaction is automatically burned
2. **Initial Burn**: 5% of total supply burned at launch
3. **Optional Buyback Burns**: Treasury can execute token buybacks and burn
4. **Permanent Reduction**: All burned tokens are sent to 0xdead (irretrievable)

### Burn Impact
With 2% burn on every transaction, the circulating supply will continuously decrease, creating scarcity and potential value appreciation over time.

## Governance Model

### Voting Power
- Based on token holdings (ERC20Votes)
- Snapshot-based voting to prevent manipulation
- Delegatable voting power

### Governance Parameters
- **Voting Delay**: 1 day (blocks proposal manipulation)
- **Voting Period**: 7 days (sufficient time for participation)
- **Quorum**: 4% of total supply
- **Timelock**: 2 days minimum delay for execution

### Governance Controls
All critical functions require GOVERNANCE_ROLE:
- Upgrading contracts
- Changing tax rates
- Managing treasury funds
- Anti-bot configuration
- Emergency actions

## Anti-Bot Protection

### Features
- **Cooldown Period**: 5 seconds between transactions per address
- **Launch Mode**: First 5 minutes restricted to whitelisted addresses
- **Blacklist**: Block malicious actors
- **Whitelist**: Exempt trusted addresses (DEX, staking, etc.)

### Security Benefits
- Prevents sandwich attacks
- Blocks sniping bots
- Protects early investors
- Maintains fair distribution

## Reward Distribution

### Mechanism
- 2% of every transaction goes to RewardDistributor
- Rewards accumulate over time
- Can be distributed to eligible holders
- Claimable by beneficiaries

### Distribution Strategy
- Governance decides distribution frequency
- Can target specific holder groups
- Incentivizes long-term holding
- Proportional to holdings or other criteria

## Upgradeability

### UUPS Pattern
- Proxy-based upgrades
- Minimal gas overhead
- Preserves token address
- Maintains holder balances

### Upgrade Process
1. Propose upgrade via governance
2. Community voting (7 days)
3. Timelock delay (2 days)
4. Execute upgrade
5. New features activated

### Security
- Only GOVERNANCE_ROLE can authorize upgrades
- Timelock prevents rushed changes
- Community has time to review
- Emergency pause available

## Security Features

### Multi-Layer Protection
- **AccessControl**: Role-based permissions
- **Pausable**: Emergency stop mechanism
- **ReentrancyGuard**: Prevents reentrancy attacks
- **SafeERC20**: Safe token operations
- **Timelock**: Delayed governance execution

### Roles
- **DEFAULT_ADMIN_ROLE**: Super admin
- **GOVERNANCE_ROLE**: Governance operations
- **PAUSER_ROLE**: Emergency pause
- **TREASURY_ROLE**: Treasury operations
- **DISTRIBUTOR_ROLE**: Reward distribution

## Long-Term Vision

BWK is designed for sustainable growth through:
- Continuous deflation via burns
- Holder rewards via 2% distribution
- Community governance
- Transparent treasury management
- Regular upgrades and improvements
- Strong anti-manipulation measures

The tokenomics balance short-term incentives with long-term value creation, ensuring the project's sustainability and community alignment.
