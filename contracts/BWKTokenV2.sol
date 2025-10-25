// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import "./BWKToken.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

contract BWKTokenV2 is BWKToken {
    using SafeERC20 for IERC20;
    
    mapping(bytes32 => bool) public features;
    
    event FeatureToggled(bytes32 indexed featureName, bool status);
    event EmergencyTokensRecovered(address indexed token, address indexed to, uint256 amount);
    event RewardDistributorUpdatedV2(address indexed newDistributor);
    
    function emergencyRecoverTokens(address token, address to, uint256 amount) external onlyGovernance {
        require(token != address(0), "BWKTokenV2: zero token address");
        require(to != address(0), "BWKTokenV2: zero recipient address");
        require(token != address(this), "BWKTokenV2: cannot recover BWK tokens");
        require(amount > 0, "BWKTokenV2: zero amount");
        
        IERC20(token).safeTransfer(to, amount);
        emit EmergencyTokensRecovered(token, to, amount);
    }
    
    function toggleFeature(bytes32 featureName, bool status) external onlyGovernance {
        require(featureName != bytes32(0), "BWKTokenV2: zero feature name");
        features[featureName] = status;
        emit FeatureToggled(featureName, status);
    }
    
    function updateRewardDistributorV2(address newDistributor) external onlyGovernance {
        require(newDistributor != address(0), "BWKTokenV2: zero address");
        rewardDistributor = newDistributor;
        excludedFromFee[newDistributor] = true;
        emit RewardDistributorUpdatedV2(newDistributor);
    }
    
    function isFeatureEnabled(bytes32 featureName) external view returns (bool) {
        return features[featureName];
    }
    
    function getVersion() external pure returns (string memory) {
        return "2.0.0";
    }
}
