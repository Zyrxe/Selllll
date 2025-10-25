// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

interface ILiquidityManager {
    function addLiquidity(uint256 tokenAmount, uint256 ethAmount) external payable;
    function removeLiquidity(uint256 liquidity) external;
    function getLiquidityBalance() external view returns (uint256);
}
