const { ethers, upgrades } = require("hardhat");

async function main() {
  console.log("Setting up Governance system...");
  
  const BWK_TOKEN_ADDRESS = process.env.BWK_TOKEN_ADDRESS || "";
  
  if (!BWK_TOKEN_ADDRESS) {
    throw new Error("Please set BWK_TOKEN_ADDRESS environment variable");
  }
  
  const [deployer] = await ethers.getSigners();
  console.log("Setting up governance with account:", deployer.address);
  
  console.log("\n1. Deploying BWKTimelock...");
  const minDelay = 2 * 24 * 60 * 60;
  const proposers = [deployer.address];
  const executors = [deployer.address];
  
  const BWKTimelock = await ethers.getContractFactory("BWKTimelock");
  const timelock = await upgrades.deployProxy(
    BWKTimelock,
    [minDelay, proposers, executors, deployer.address],
    { kind: "uups" }
  );
  await timelock.waitForDeployment();
  const timelockAddress = await timelock.getAddress();
  console.log("BWKTimelock deployed to:", timelockAddress);
  
  console.log("\n2. Deploying Voting contract...");
  const Voting = await ethers.getContractFactory("Voting");
  const voting = await upgrades.deployProxy(
    Voting,
    [BWK_TOKEN_ADDRESS, timelockAddress],
    { kind: "uups" }
  );
  await voting.waitForDeployment();
  const votingAddress = await voting.getAddress();
  console.log("Voting deployed to:", votingAddress);
  
  console.log("\n3. Granting roles...");
  const bwkToken = await ethers.getContractAt("BWKToken", BWK_TOKEN_ADDRESS);
  const GOVERNANCE_ROLE = ethers.keccak256(ethers.toUtf8Bytes("GOVERNANCE_ROLE"));
  
  await bwkToken.grantRole(GOVERNANCE_ROLE, timelockAddress);
  console.log("GOVERNANCE_ROLE granted to Timelock");
  
  await bwkToken.grantRole(GOVERNANCE_ROLE, votingAddress);
  console.log("GOVERNANCE_ROLE granted to Voting contract");
  
  console.log("\n===========================================");
  console.log("Governance Setup Complete!");
  console.log("===========================================");
  console.log("Voting Contract:", votingAddress);
  console.log("Timelock:", timelockAddress);
  console.log("Timelock Delay:", minDelay / 86400, "days");
  console.log("Voting Delay: 1 day");
  console.log("Voting Period: 7 days");
  console.log("Quorum: 4%");
  console.log("===========================================");
  
  return {
    voting: votingAddress,
    timelock: timelockAddress
  };
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });
