const { ethers, upgrades } = require("hardhat");

async function main() {
  console.log("Starting Biawak (BWK) Token deployment...");
  
  const [deployer] = await ethers.getSigners();
  console.log("Deploying contracts with account:", deployer.address);
  console.log("Account balance:", ethers.formatEther(await ethers.provider.getBalance(deployer.address)));
  
  console.log("\n1. Deploying AntiBot contract...");
  const AntiBot = await ethers.getContractFactory("AntiBot");
  const antiBot = await upgrades.deployProxy(AntiBot, [], {
    initializer: "__AntiBot_init",
    kind: "uups"
  });
  await antiBot.waitForDeployment();
  const antiBotAddress = await antiBot.getAddress();
  console.log("AntiBot deployed to:", antiBotAddress);
  
  console.log("\n2. Deploying RewardDistributor (uninitialized)...");
  const RewardDistributor = await ethers.getContractFactory("RewardDistributor");
  const rewardDistributorProxy = await upgrades.deployProxy(
    RewardDistributor,
    { kind: "uups", initializer: false }
  );
  await rewardDistributorProxy.waitForDeployment();
  const rewardDistributorAddress = await rewardDistributorProxy.getAddress();
  console.log("RewardDistributor deployed to:", rewardDistributorAddress);
  
  console.log("\n3. Deploying Treasury (uninitialized)...");
  const Treasury = await ethers.getContractFactory("Treasury");
  const treasuryProxy = await upgrades.deployProxy(
    Treasury,
    { kind: "uups", initializer: false }
  );
  await treasuryProxy.waitForDeployment();
  const treasuryAddress = await treasuryProxy.getAddress();
  console.log("Treasury deployed to:", treasuryAddress);
  
  console.log("\n4. Deploying LiquidityManager (uninitialized)...");
  const LiquidityManager = await ethers.getContractFactory("LiquidityManager");
  const liquidityManager = await upgrades.deployProxy(
    LiquidityManager,
    { kind: "uups", initializer: false }
  );
  await liquidityManager.waitForDeployment();
  const liquidityManagerAddress = await liquidityManager.getAddress();
  console.log("LiquidityManager deployed to:", liquidityManagerAddress);
  
  console.log("\n5. Deploying TokenVesting (uninitialized)...");
  const TokenVesting = await ethers.getContractFactory("TokenVesting");
  const tokenVesting = await upgrades.deployProxy(
    TokenVesting,
    { kind: "uups", initializer: false }
  );
  await tokenVesting.waitForDeployment();
  const tokenVestingAddress = await tokenVesting.getAddress();
  console.log("TokenVesting deployed to:", tokenVestingAddress);
  
  console.log("\n6. Defining wallet addresses for token distribution...");
  const teamWallet = deployer.address;
  const stakingWallet = deployer.address;
  const liquidityWallet = deployer.address;
  const marketingWallet = deployer.address;
  const airdropWallet = deployer.address;
  const devFundWallet = deployer.address;
  const reserveWallet = deployer.address;
  
  console.log("\n7. Deploying BWKToken (Main Token Contract)...");
  const BWKToken = await ethers.getContractFactory("BWKToken");
  const bwkToken = await upgrades.deployProxy(
    BWKToken,
    [
      treasuryAddress,
      rewardDistributorAddress,
      antiBotAddress,
      teamWallet,
      stakingWallet,
      liquidityWallet,
      marketingWallet,
      airdropWallet,
      devFundWallet,
      reserveWallet
    ],
    { kind: "uups" }
  );
  await bwkToken.waitForDeployment();
  const bwkTokenAddress = await bwkToken.getAddress();
  console.log("BWKToken deployed to:", bwkTokenAddress);
  
  console.log("\n8. Updating contract addresses with BWKToken address...");
  await rewardDistributorProxy.initialize(bwkTokenAddress);
  await treasuryProxy.initialize(bwkTokenAddress);
  await liquidityManager.initialize(bwkTokenAddress);
  await tokenVesting.initialize(bwkTokenAddress);
  console.log("All contracts updated with BWKToken address");
  
  console.log("\n9. Activating launch mode...");
  await antiBot.activateLaunchMode();
  console.log("Launch mode activated");
  
  console.log("\n10. Setting up whitelists...");
  await antiBot.setWhitelist(deployer.address, true);
  await antiBot.setWhitelist(bwkTokenAddress, true);
  await antiBot.setWhitelist(treasuryAddress, true);
  await antiBot.setWhitelist(rewardDistributorAddress, true);
  console.log("Whitelists configured");
  
  console.log("\n===========================================");
  console.log("Deployment Summary:");
  console.log("===========================================");
  console.log("BWKToken:", bwkTokenAddress);
  console.log("AntiBot:", antiBotAddress);
  console.log("RewardDistributor:", rewardDistributorAddress);
  console.log("Treasury:", treasuryAddress);
  console.log("LiquidityManager:", liquidityManagerAddress);
  console.log("TokenVesting:", tokenVestingAddress);
  console.log("===========================================");
  console.log("\nToken is now ACTIVE and ready for trading!");
  console.log("Total Supply: 1,000,000,000,000 BWK");
  console.log("Tax: 2% burn + 2% reward + 1% treasury = 5% total");
  
  return {
    bwkToken: bwkTokenAddress,
    antiBot: antiBotAddress,
    rewardDistributor: rewardDistributorAddress,
    treasury: treasuryAddress,
    liquidityManager: liquidityManagerAddress,
    tokenVesting: tokenVestingAddress
  };
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });
