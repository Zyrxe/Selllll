// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import "@openzeppelin/contracts-upgradeable/access/AccessControlUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";

contract AntiBot is Initializable, AccessControlUpgradeable {
    bytes32 public constant GOVERNANCE_ROLE = keccak256("GOVERNANCE_ROLE");
    
    uint256 public constant COOLDOWN_PERIOD = 5 seconds;
    uint256 public constant LAUNCH_MODE_DURATION = 5 minutes;
    
    uint256 public launchTime;
    bool public launchModeActive;
    
    mapping(address => uint256) public lastTransactionTime;
    mapping(address => bool) public blacklisted;
    mapping(address => bool) public whitelisted;
    
    event AntiBotTriggered(address indexed account, string reason);
    event BlacklistUpdated(address indexed account, bool status);
    event WhitelistUpdated(address indexed account, bool status);
    event LaunchModeActivated(uint256 timestamp);
    event LaunchModeDeactivated(uint256 timestamp);
    
    function __AntiBot_init() internal onlyInitializing {
        __AccessControl_init();
        _grantRole(DEFAULT_ADMIN_ROLE, msg.sender);
        _grantRole(GOVERNANCE_ROLE, msg.sender);
    }
    
    function activateLaunchMode() external onlyRole(GOVERNANCE_ROLE) {
        require(!launchModeActive, "AntiBot: launch mode already active");
        launchTime = block.timestamp;
        launchModeActive = true;
        emit LaunchModeActivated(block.timestamp);
    }
    
    function deactivateLaunchMode() external onlyRole(GOVERNANCE_ROLE) {
        require(launchModeActive, "AntiBot: launch mode not active");
        launchModeActive = false;
        emit LaunchModeDeactivated(block.timestamp);
    }
    
    function checkLaunchMode() public {
        if (launchModeActive && block.timestamp >= launchTime + LAUNCH_MODE_DURATION) {
            launchModeActive = false;
            emit LaunchModeDeactivated(block.timestamp);
        }
    }
    
    function setBlacklist(address account, bool status) external onlyRole(GOVERNANCE_ROLE) {
        require(account != address(0), "AntiBot: zero address");
        blacklisted[account] = status;
        emit BlacklistUpdated(account, status);
    }
    
    function setWhitelist(address account, bool status) external onlyRole(GOVERNANCE_ROLE) {
        require(account != address(0), "AntiBot: zero address");
        whitelisted[account] = status;
        emit WhitelistUpdated(account, status);
    }
    
    function validateTransfer(address from, address to) external returns (bool) {
        checkLaunchMode();
        
        if (whitelisted[from] || whitelisted[to]) {
            return true;
        }
        
        if (blacklisted[from] || blacklisted[to]) {
            emit AntiBotTriggered(blacklisted[from] ? from : to, "Blacklisted address");
            return false;
        }
        
        if (launchModeActive && !whitelisted[from] && !whitelisted[to]) {
            emit AntiBotTriggered(from, "Launch mode active - only whitelisted can trade");
            return false;
        }
        
        if (!whitelisted[from] && lastTransactionTime[from] + COOLDOWN_PERIOD > block.timestamp) {
            emit AntiBotTriggered(from, "Cooldown period not elapsed");
            return false;
        }
        
        lastTransactionTime[from] = block.timestamp;
        return true;
    }
    
    function isBlacklisted(address account) external view returns (bool) {
        return blacklisted[account];
    }
    
    function isWhitelisted(address account) external view returns (bool) {
        return whitelisted[account];
    }
}
