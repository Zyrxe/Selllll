// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import "@openzeppelin/contracts-upgradeable/access/AccessControlUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/utils/ReentrancyGuardUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";
import "./interfaces/IRewardDistributor.sol";

interface IBWKToken {
    function transfer(address to, uint256 amount) external returns (bool);
    function balanceOf(address account) external view returns (uint256);
}

contract RewardDistributor is 
    Initializable, 
    AccessControlUpgradeable, 
    ReentrancyGuardUpgradeable,
    UUPSUpgradeable,
    IRewardDistributor 
{
    bytes32 public constant GOVERNANCE_ROLE = keccak256("GOVERNANCE_ROLE");
    bytes32 public constant DISTRIBUTOR_ROLE = keccak256("DISTRIBUTOR_ROLE");
    
    address public bwkToken;
    uint256 public cumulativeRewards;
    
    mapping(address => uint256) public pendingRewards;
    mapping(address => uint256) public claimedRewards;
    
    event RewardAdded(uint256 amount, uint256 timestamp);
    event RewardsDistributed(address[] recipients, uint256 totalAmount);
    event RewardClaimed(address indexed recipient, uint256 amount);
    
    function initialize(address _bwkToken) public initializer {
        __AccessControl_init();
        __ReentrancyGuard_init();
        __UUPSUpgradeable_init();
        
        require(_bwkToken != address(0), "RewardDistributor: zero token address");
        bwkToken = _bwkToken;
        
        _grantRole(DEFAULT_ADMIN_ROLE, msg.sender);
        _grantRole(GOVERNANCE_ROLE, msg.sender);
        _grantRole(DISTRIBUTOR_ROLE, _bwkToken);
    }
    
    function addReward(uint256 amount) external override onlyRole(DISTRIBUTOR_ROLE) {
        require(amount > 0, "RewardDistributor: zero amount");
        cumulativeRewards += amount;
        emit RewardAdded(amount, block.timestamp);
    }
    
    function distributeRewards(address[] calldata recipients) external override onlyRole(GOVERNANCE_ROLE) nonReentrant {
        require(recipients.length > 0, "RewardDistributor: empty recipients");
        
        uint256 balance = IBWKToken(bwkToken).balanceOf(address(this));
        require(balance > 0, "RewardDistributor: insufficient balance");
        
        uint256 rewardPerRecipient = balance / recipients.length;
        require(rewardPerRecipient > 0, "RewardDistributor: reward too small");
        
        for (uint256 i = 0; i < recipients.length; i++) {
            address recipient = recipients[i];
            if (recipient != address(0)) {
                pendingRewards[recipient] += rewardPerRecipient;
            }
        }
        
        emit RewardsDistributed(recipients, balance);
    }
    
    function claimReward() external nonReentrant {
        uint256 pending = pendingRewards[msg.sender];
        require(pending > 0, "RewardDistributor: no pending rewards");
        
        pendingRewards[msg.sender] = 0;
        claimedRewards[msg.sender] += pending;
        
        require(IBWKToken(bwkToken).transfer(msg.sender, pending), "RewardDistributor: transfer failed");
        emit RewardClaimed(msg.sender, pending);
    }
    
    function getPendingRewards(address account) external view override returns (uint256) {
        return pendingRewards[account];
    }
    
    function getCumulativeRewards() external view override returns (uint256) {
        return cumulativeRewards;
    }
    
    function _authorizeUpgrade(address newImplementation) internal override onlyRole(GOVERNANCE_ROLE) {}
}
