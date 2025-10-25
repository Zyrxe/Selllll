// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import "@openzeppelin/contracts-upgradeable/access/AccessControlUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/utils/PausableUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

contract Security is Initializable, AccessControlUpgradeable, PausableUpgradeable {
    using SafeERC20 for IERC20;
    
    bytes32 public constant GOVERNANCE_ROLE = keccak256("GOVERNANCE_ROLE");
    
    event SecurityTriggered(string action, address indexed executor);
    event TokensRecovered(address indexed token, address indexed to, uint256 amount);
    
    function __Security_init() internal onlyInitializing {
        __AccessControl_init();
        __Pausable_init();
        _grantRole(DEFAULT_ADMIN_ROLE, msg.sender);
        _grantRole(GOVERNANCE_ROLE, msg.sender);
    }
    
    function emergencyPause() external onlyRole(GOVERNANCE_ROLE) {
        _pause();
        emit SecurityTriggered("Emergency Pause", msg.sender);
    }
    
    function emergencyUnpause() external onlyRole(GOVERNANCE_ROLE) {
        _unpause();
        emit SecurityTriggered("Emergency Unpause", msg.sender);
    }
    
    function recoverERC20(address token, address to, uint256 amount) external onlyRole(GOVERNANCE_ROLE) {
        require(token != address(0), "Security: zero token address");
        require(to != address(0), "Security: zero recipient address");
        require(amount > 0, "Security: zero amount");
        
        IERC20(token).safeTransfer(to, amount);
        emit TokensRecovered(token, to, amount);
        emit SecurityTriggered("Token Recovery", msg.sender);
    }
}
