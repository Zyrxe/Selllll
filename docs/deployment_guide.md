# Biawak (BWK) Token - Deployment Guide

This guide provides step-by-step instructions for deploying the Biawak token system using both Remix IDE and Hardhat.

## Prerequisites

### Required Knowledge
- Basic understanding of Ethereum and smart contracts
- Familiarity with Solidity
- Understanding of proxy patterns (UUPS)
- Knowledge of governance systems

### Required Tools
- Node.js v18+ and npm
- Hardhat (for Hardhat deployment)
- MetaMask or similar Web3 wallet
- Sufficient ETH for gas fees

### Dependencies
- Solidity ^0.8.26
- OpenZeppelin Contracts Upgradeable v5.x
- Hardhat and plugins

## Option 1: Deployment with Hardhat (Recommended)

### Step 1: Install Dependencies

```bash
npm install
```

This will install:
- Hardhat
- OpenZeppelin Contracts (Upgradeable)
- Hardhat Upgrades Plugin
- Other required dependencies

### Step 2: Configure Network

Edit `hardhat.config.js` to add your network configuration:

```javascript
module.exports = {
  networks: {
    mainnet: {
      url: process.env.MAINNET_RPC_URL,
      accounts: [process.env.PRIVATE_KEY]
    },
    sepolia: {
      url: process.env.SEPOLIA_RPC_URL,
      accounts: [process.env.PRIVATE_KEY]
    }
  }
};
```

Create a `.env` file:
```
PRIVATE_KEY=your_private_key_here
MAINNET_RPC_URL=https://eth-mainnet.alchemyapi.io/v2/your-api-key
SEPOLIA_RPC_URL=https://eth-sepolia.alchemyapi.io/v2/your-api-key
```

**⚠️ IMPORTANT**: Never commit `.env` to version control!

### Step 3: Compile Contracts

```bash
npx hardhat compile
```

This compiles all contracts and creates artifacts in the `artifacts/` directory.

### Step 4: Deploy to Testnet

First, deploy to a testnet (e.g., Sepolia) for testing:

```bash
npx hardhat run scripts/deploy_mainnet.js --network sepolia
```

The script will:
1. Deploy AntiBot contract
2. Deploy RewardDistributor
3. Deploy Treasury
4. Deploy LiquidityManager
5. Deploy TokenVesting
6. Deploy BWKToken with all parameters
7. Initialize all contracts
8. Activate launch mode
9. Configure whitelists

**Save all deployed contract addresses!**

### Step 5: Verify Deployment

Check that:
- All contracts deployed successfully
- Token has correct name and symbol
- Total supply is 1 trillion BWK
- Tax rates are configured (2% burn, 2% reward, 1% treasury)
- All allocations distributed correctly
- Launch mode is active

### Step 6: Set Up Governance

```bash
npx hardhat run scripts/setup_governance.js --network sepolia
```

This deploys:
- BWKTimelock (2-day delay)
- Voting contract
- Configures governance roles

### Step 7: Test on Testnet

Perform thorough testing:
- Transfer tokens between addresses
- Verify tax collection (5% total)
- Test anti-bot protection
- Test governance proposals
- Verify upgrade mechanism

### Step 8: Deploy to Mainnet

Once testing is complete:

```bash
npx hardhat run scripts/deploy_mainnet.js --network mainnet
```

**⚠️ CRITICAL**: Double-check all addresses and parameters before mainnet deployment!

### Step 9: Transfer Governance

After deployment, transfer GOVERNANCE_ROLE to the Timelock contract and renounce deployer admin rights for full decentralization.

## Option 2: Deployment with Remix IDE

### Step 1: Prepare Remix

1. Open https://remix.ethereum.org
2. Create a new workspace
3. Upload all contract files maintaining directory structure:
   - contracts/
   - contracts/libraries/
   - contracts/interfaces/
   - contracts/governance/

### Step 2: Configure Compiler

1. Go to Solidity Compiler tab
2. Select compiler version: `0.8.26`
3. Enable optimization (200 runs)
4. Compile all contracts starting from libraries

### Step 3: Deploy Contracts Manually

Deploy in this specific order:

#### 3.1 Deploy AntiBot
- Contract: `AntiBot`
- Use "Deploy with Proxy" option (UUPS)
- Initialize with `__AntiBot_init()`

#### 3.2 Deploy Support Contracts
Deploy these with temporary token address (0x0000...0001), will update later:

- **RewardDistributor**: Pass temporary address
- **Treasury**: Pass temporary address
- **LiquidityManager**: Pass temporary address
- **TokenVesting**: Pass temporary address

#### 3.3 Deploy BWKToken
- Contract: `BWKToken`
- Use "Deploy with Proxy" option (UUPS)
- Initialize with parameters:
  - `_treasuryAddress`: Treasury proxy address
  - `_rewardDistributor`: RewardDistributor proxy address
  - `_antiBotAddress`: AntiBot proxy address
  - Wallet addresses for distribution (can use same address for testing)

#### 3.4 Update Support Contracts
Call `initialize()` on each support contract with the actual BWKToken address:
- RewardDistributor.initialize(bwkTokenAddress)
- Treasury.initialize(bwkTokenAddress)
- LiquidityManager.initialize(bwkTokenAddress)
- TokenVesting.initialize(bwkTokenAddress)

#### 3.5 Activate Launch Mode
Call `activateLaunchMode()` on AntiBot contract

#### 3.6 Configure Whitelists
Add whitelisted addresses:
- Deployer address
- BWKToken address
- Treasury address
- RewardDistributor address

### Step 4: Deploy Governance (Optional)

#### 4.1 Deploy BWKTimelock
- Initialize with 2-day delay (172800 seconds)
- Set proposers and executors

#### 4.2 Deploy Voting
- Pass BWKToken address and Timelock address
- Initialize voting parameters

#### 4.3 Grant Roles
Grant GOVERNANCE_ROLE on BWKToken to:
- Timelock address
- Voting contract address

## Post-Deployment Checklist

### Immediate Actions
- [ ] Verify all contract addresses
- [ ] Check token total supply (1T BWK)
- [ ] Verify distribution allocations
- [ ] Confirm tax rates (2% + 2% + 1%)
- [ ] Test token transfers
- [ ] Verify anti-bot protection
- [ ] Check launch mode status

### Security Actions
- [ ] Renounce unnecessary admin roles
- [ ] Transfer GOVERNANCE_ROLE to Timelock
- [ ] Set up multi-sig for critical operations
- [ ] Enable contract verification on Etherscan
- [ ] Document all contract addresses
- [ ] Backup deployment data

### Governance Setup
- [ ] Deploy Timelock and Voting contracts
- [ ] Configure governance roles
- [ ] Set voting parameters
- [ ] Test proposal creation
- [ ] Test voting mechanism
- [ ] Test timelock execution

### Marketing & Community
- [ ] Announce contract addresses
- [ ] Provide Etherscan links
- [ ] Create token info page
- [ ] Set up community channels
- [ ] Prepare documentation
- [ ] Configure DEX listings

## Upgrading to V2

When ready to upgrade:

### Step 1: Set Environment Variable
```bash
export BWK_TOKEN_ADDRESS=0x_your_proxy_address_here
```

### Step 2: Run Upgrade Script
```bash
npx hardhat run scripts/deploy_upgrade.js --network mainnet
```

### Step 3: Verify Upgrade
- Check new version: `getVersion()` should return "2.0.0"
- Test new functions:
  - `emergencyRecoverTokens()`
  - `toggleFeature()`
  - `updateRewardDistributorV2()`

## Troubleshooting

### Common Issues

**Issue**: "Insufficient funds for gas"
- **Solution**: Ensure deployer wallet has enough ETH

**Issue**: "Contract size exceeds limit"
- **Solution**: Enable optimizer with more runs (already configured)

**Issue**: "Initialization failed"
- **Solution**: Check all addresses are valid and non-zero

**Issue**: "AntiBot validation failed"
- **Solution**: Ensure addresses are whitelisted or launch mode is deactivated

**Issue**: "Governance operation denied"
- **Solution**: Check that GOVERNANCE_ROLE is properly granted

### Gas Optimization

Deployment costs can be significant. Consider:
- Deploy on L2 solutions (Polygon, Arbitrum, Optimism)
- Use gas estimation tools
- Deploy during low-traffic periods
- Batch operations where possible

## Security Best Practices

### Before Mainnet Deployment
1. **Audit all contracts** - Consider professional security audit
2. **Test extensively** - Deploy on testnet and run all scenarios
3. **Review all addresses** - Triple-check wallet addresses for distribution
4. **Check tax calculations** - Verify percentages are correct
5. **Test upgrade mechanism** - Ensure upgrades work on testnet

### After Deployment
1. **Monitor transactions** - Watch for unusual activity
2. **Community transparency** - Share contract addresses openly
3. **Gradual feature rollout** - Enable features incrementally
4. **Emergency preparedness** - Have pause mechanism ready
5. **Regular audits** - Schedule periodic security reviews

## Support and Resources

### Documentation
- OpenZeppelin Docs: https://docs.openzeppelin.com/
- Hardhat Docs: https://hardhat.org/docs
- Solidity Docs: https://docs.soliditylang.org/

### Community
- Create official channels (Discord, Telegram)
- Maintain documentation website
- Provide developer support
- Regular community updates

## Conclusion

The Biawak (BWK) token system is production-ready upon deployment. All features - tax system, anti-bot protection, governance, and upgradeability - are active immediately. No additional deployment steps are required for the token to function.

The modular architecture allows for:
- Safe upgrades via UUPS
- Democratic governance via voting
- Secure operations via timelock
- Transparent treasury management
- Fair launch via anti-bot protection

Follow this guide carefully, test thoroughly, and ensure all security measures are in place before mainnet deployment.
