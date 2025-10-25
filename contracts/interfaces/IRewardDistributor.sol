// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

interface IRewardDistributor {
    function addReward(uint256 amount) external;
    function distributeRewards(address[] calldata recipients) external;
    function getPendingRewards(address account) external view returns (uint256);
    function getCumulativeRewards() external view returns (uint256);
}
