// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import "@openzeppelin/contracts-upgradeable/access/AccessControlUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/utils/ReentrancyGuardUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";
import "./interfaces/ILiquidityManager.sol";

contract LiquidityManager is 
    Initializable, 
    AccessControlUpgradeable, 
    ReentrancyGuardUpgradeable,
    UUPSUpgradeable,
    ILiquidityManager 
{
    bytes32 public constant GOVERNANCE_ROLE = keccak256("GOVERNANCE_ROLE");
    
    address public bwkToken;
    uint256 public totalLiquidity;
    
    event LiquidityAdded(uint256 tokenAmount, uint256 ethAmount, uint256 timestamp);
    event LiquidityRemoved(uint256 liquidity, uint256 timestamp);
    
    function initialize(address _bwkToken) public initializer {
        __AccessControl_init();
        __ReentrancyGuard_init();
        __UUPSUpgradeable_init();
        
        require(_bwkToken != address(0), "LiquidityManager: zero token address");
        bwkToken = _bwkToken;
        
        _grantRole(DEFAULT_ADMIN_ROLE, msg.sender);
        _grantRole(GOVERNANCE_ROLE, msg.sender);
    }
    
    function addLiquidity(uint256 tokenAmount, uint256 ethAmount) 
        external 
        payable 
        override 
        onlyRole(GOVERNANCE_ROLE) 
        nonReentrant 
    {
        require(tokenAmount > 0, "LiquidityManager: zero token amount");
        require(ethAmount > 0 && msg.value >= ethAmount, "LiquidityManager: insufficient ETH");
        
        totalLiquidity += tokenAmount;
        emit LiquidityAdded(tokenAmount, ethAmount, block.timestamp);
    }
    
    function removeLiquidity(uint256 liquidity) external override onlyRole(GOVERNANCE_ROLE) nonReentrant {
        require(liquidity > 0 && liquidity <= totalLiquidity, "LiquidityManager: invalid liquidity");
        
        totalLiquidity -= liquidity;
        emit LiquidityRemoved(liquidity, block.timestamp);
    }
    
    function getLiquidityBalance() external view override returns (uint256) {
        return totalLiquidity;
    }
    
    receive() external payable {}
    
    function _authorizeUpgrade(address newImplementation) internal override onlyRole(GOVERNANCE_ROLE) {}
}
