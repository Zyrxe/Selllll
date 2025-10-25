const { ethers, upgrades } = require("hardhat");

async function main() {
  console.log("Starting BWKToken upgrade to V2...");
  
  const BWK_TOKEN_PROXY_ADDRESS = process.env.BWK_TOKEN_ADDRESS || "";
  
  if (!BWK_TOKEN_PROXY_ADDRESS) {
    throw new Error("Please set BWK_TOKEN_ADDRESS environment variable");
  }
  
  const [deployer] = await ethers.getSigners();
  console.log("Upgrading with account:", deployer.address);
  
  console.log("\nUpgrading BWKToken to BWKTokenV2...");
  const BWKTokenV2 = await ethers.getContractFactory("BWKTokenV2");
  
  const upgraded = await upgrades.upgradeProxy(BWK_TOKEN_PROXY_ADDRESS, BWKTokenV2);
  await upgraded.waitForDeployment();
  
  console.log("BWKToken upgraded successfully!");
  console.log("Proxy address (unchanged):", await upgraded.getAddress());
  
  const version = await upgraded.getVersion();
  console.log("New version:", version);
  
  console.log("\n===========================================");
  console.log("Upgrade Complete!");
  console.log("===========================================");
  console.log("New features available:");
  console.log("- emergencyRecoverTokens()");
  console.log("- toggleFeature()");
  console.log("- updateRewardDistributorV2()");
  console.log("===========================================");
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });
