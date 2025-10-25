// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

library TokenUtils {
    using SafeERC20 for IERC20;

    uint256 constant BP_DENOMINATOR = 10000;

    function calcFee(uint256 amount, uint256 basisPoints) internal pure returns (uint256) {
        if (amount == 0 || basisPoints == 0) {
            return 0;
        }
        return (amount * basisPoints) / BP_DENOMINATOR;
    }

    function safeTransfer(address token, address to, uint256 amount) internal {
        require(token != address(0), "TokenUtils: zero token address");
        require(to != address(0), "TokenUtils: zero recipient address");
        if (amount > 0) {
            IERC20(token).safeTransfer(to, amount);
        }
    }

    function safeBurn(address token, uint256 amount) internal {
        require(token != address(0), "TokenUtils: zero token address");
        if (amount > 0) {
            IERC20(token).safeTransfer(address(0xdead), amount);
        }
    }
}
