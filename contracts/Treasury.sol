// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import "@openzeppelin/contracts-upgradeable/access/AccessControlUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/utils/ReentrancyGuardUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

contract Treasury is 
    Initializable, 
    AccessControlUpgradeable, 
    ReentrancyGuardUpgradeable,
    UUPSUpgradeable 
{
    using SafeERC20 for IERC20;
    
    bytes32 public constant GOVERNANCE_ROLE = keccak256("GOVERNANCE_ROLE");
    bytes32 public constant TREASURY_ROLE = keccak256("TREASURY_ROLE");
    
    address public bwkToken;
    
    event FundsReleased(address indexed to, uint256 amount, string purpose);
    event MarketingSpend(address indexed recipient, uint256 amount);
    event StakingFunded(address indexed stakingContract, uint256 amount);
    event BuybackExecuted(uint256 amount);
    
    function initialize(address _bwkToken) public initializer {
        __AccessControl_init();
        __ReentrancyGuard_init();
        __UUPSUpgradeable_init();
        
        require(_bwkToken != address(0), "Treasury: zero token address");
        bwkToken = _bwkToken;
        
        _grantRole(DEFAULT_ADMIN_ROLE, msg.sender);
        _grantRole(GOVERNANCE_ROLE, msg.sender);
        _grantRole(TREASURY_ROLE, msg.sender);
    }
    
    function spendForMarketing(address recipient, uint256 amount) external onlyRole(TREASURY_ROLE) nonReentrant {
        require(recipient != address(0), "Treasury: zero recipient");
        require(amount > 0, "Treasury: zero amount");
        
        IERC20(bwkToken).safeTransfer(recipient, amount);
        emit MarketingSpend(recipient, amount);
    }
    
    function fundStaking(address stakingContract, uint256 amount) external onlyRole(GOVERNANCE_ROLE) nonReentrant {
        require(stakingContract != address(0), "Treasury: zero staking address");
        require(amount > 0, "Treasury: zero amount");
        
        IERC20(bwkToken).safeTransfer(stakingContract, amount);
        emit StakingFunded(stakingContract, amount);
    }
    
    function buybackTokens(uint256 amount) external onlyRole(GOVERNANCE_ROLE) nonReentrant {
        require(amount > 0, "Treasury: zero amount");
        
        IERC20(bwkToken).safeTransfer(address(0xdead), amount);
        emit BuybackExecuted(amount);
    }
    
    function releaseFunds(address to, uint256 amount, string calldata purpose) external onlyRole(GOVERNANCE_ROLE) nonReentrant {
        require(to != address(0), "Treasury: zero recipient");
        require(amount > 0, "Treasury: zero amount");
        
        IERC20(bwkToken).safeTransfer(to, amount);
        emit FundsReleased(to, amount, purpose);
    }
    
    function getBalance() external view returns (uint256) {
        return IERC20(bwkToken).balanceOf(address(this));
    }
    
    function _authorizeUpgrade(address newImplementation) internal override onlyRole(GOVERNANCE_ROLE) {}
}
