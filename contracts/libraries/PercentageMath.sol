// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

library PercentageMath {
    uint256 constant BP_DENOMINATOR = 10000;

    function percentOf(uint256 amount, uint256 basisPoints) internal pure returns (uint256) {
        if (amount == 0 || basisPoints == 0) {
            return 0;
        }
        return (amount * basisPoints) / BP_DENOMINATOR;
    }

    function addPercent(uint256 amount, uint256 basisPoints) internal pure returns (uint256) {
        return amount + percentOf(amount, basisPoints);
    }

    function subPercent(uint256 amount, uint256 basisPoints) internal pure returns (uint256) {
        return amount - percentOf(amount, basisPoints);
    }
}
