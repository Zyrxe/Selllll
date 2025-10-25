// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import "@openzeppelin/contracts-upgradeable/token/ERC20/ERC20Upgradeable.sol";
import "@openzeppelin/contracts-upgradeable/token/ERC20/extensions/ERC20PausableUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/token/ERC20/extensions/ERC20VotesUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/access/AccessControlUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";
import "./libraries/PercentageMath.sol";
import "./AntiBot.sol";

contract BWKToken is 
    Initializable,
    ERC20Upgradeable,
    ERC20PausableUpgradeable,
    ERC20VotesUpgradeable,
    AccessControlUpgradeable,
    UUPSUpgradeable
{
    using PercentageMath for uint256;
    
    bytes32 public constant GOVERNANCE_ROLE = keccak256("GOVERNANCE_ROLE");
    bytes32 public constant PAUSER_ROLE = keccak256("PAUSER_ROLE");
    
    uint256 public constant TOTAL_SUPPLY = 1_000_000_000_000 * 10**18;
    uint256 public constant BP_DENOMINATOR = 10000;
    
    uint256 public burnBP;
    uint256 public rewardBP;
    uint256 public treasuryBP;
    
    address public treasuryAddress;
    address public rewardDistributor;
    AntiBot public antiBot;
    
    mapping(address => bool) public excludedFromFee;
    
    event FeeRatesUpdated(uint256 burnBP, uint256 rewardBP, uint256 treasuryBP);
    event TreasuryAddressUpdated(address indexed oldAddress, address indexed newAddress);
    event RewardDistributorUpdated(address indexed oldAddress, address indexed newAddress);
    event ExcludedFromFee(address indexed account, bool status);
    event TaxCollected(address indexed from, uint256 burnAmount, uint256 rewardAmount, uint256 treasuryAmount);
    
    modifier onlyGovernance() {
        require(hasRole(GOVERNANCE_ROLE, msg.sender), "BWKToken: caller is not governance");
        _;
    }
    
    function initialize(
        address _treasuryAddress,
        address _rewardDistributor,
        address _antiBotAddress,
        address _teamWallet,
        address _stakingWallet,
        address _liquidityWallet,
        address _marketingWallet,
        address _airdropWallet,
        address _devFundWallet,
        address _reserveWallet
    ) public initializer {
        __ERC20_init("Biawak", "BWK");
        __ERC20Pausable_init();
        __ERC20Votes_init();
        __AccessControl_init();
        __UUPSUpgradeable_init();
        
        require(_treasuryAddress != address(0), "BWKToken: zero treasury address");
        require(_rewardDistributor != address(0), "BWKToken: zero reward distributor");
        require(_antiBotAddress != address(0), "BWKToken: zero antibot address");
        
        _grantRole(DEFAULT_ADMIN_ROLE, msg.sender);
        _grantRole(GOVERNANCE_ROLE, msg.sender);
        _grantRole(PAUSER_ROLE, msg.sender);
        
        burnBP = 200;
        rewardBP = 200;
        treasuryBP = 100;
        
        treasuryAddress = _treasuryAddress;
        rewardDistributor = _rewardDistributor;
        antiBot = AntiBot(_antiBotAddress);
        
        excludedFromFee[msg.sender] = true;
        excludedFromFee[address(this)] = true;
        excludedFromFee[_treasuryAddress] = true;
        excludedFromFee[_rewardDistributor] = true;
        
        _mint(_teamWallet, (TOTAL_SUPPLY * 15) / 100);
        _mint(_stakingWallet, (TOTAL_SUPPLY * 30) / 100);
        _mint(_treasuryAddress, (TOTAL_SUPPLY * 10) / 100);
        _mint(_liquidityWallet, (TOTAL_SUPPLY * 1) / 100);
        _mint(_marketingWallet, (TOTAL_SUPPLY * 10) / 100);
        _mint(_airdropWallet, (TOTAL_SUPPLY * 10) / 100);
        _mint(_devFundWallet, (TOTAL_SUPPLY * 10) / 100);
        _mint(_reserveWallet, (TOTAL_SUPPLY * 9) / 100);
        _mint(address(0xdead), (TOTAL_SUPPLY * 5) / 100);
    }
    
    function excludeFromFee(address account, bool status) external onlyGovernance {
        require(account != address(0), "BWKToken: zero address");
        excludedFromFee[account] = status;
        emit ExcludedFromFee(account, status);
    }
    
    function setFeeRates(uint256 _burnBP, uint256 _rewardBP, uint256 _treasuryBP) external onlyGovernance {
        require(_burnBP + _rewardBP + _treasuryBP <= 1000, "BWKToken: total fee too high");
        burnBP = _burnBP;
        rewardBP = _rewardBP;
        treasuryBP = _treasuryBP;
        emit FeeRatesUpdated(_burnBP, _rewardBP, _treasuryBP);
    }
    
    function updateTreasuryAddress(address _treasuryAddress) external onlyGovernance {
        require(_treasuryAddress != address(0), "BWKToken: zero address");
        address oldAddress = treasuryAddress;
        treasuryAddress = _treasuryAddress;
        excludedFromFee[_treasuryAddress] = true;
        emit TreasuryAddressUpdated(oldAddress, _treasuryAddress);
    }
    
    function updateRewardDistributor(address _rewardDistributor) external onlyGovernance {
        require(_rewardDistributor != address(0), "BWKToken: zero address");
        address oldAddress = rewardDistributor;
        rewardDistributor = _rewardDistributor;
        excludedFromFee[_rewardDistributor] = true;
        emit RewardDistributorUpdated(oldAddress, _rewardDistributor);
    }
    
    function pause() external onlyRole(PAUSER_ROLE) {
        _pause();
    }
    
    function unpause() external onlyRole(PAUSER_ROLE) {
        _unpause();
    }
    
    function _update(address from, address to, uint256 amount) 
        internal 
        override(ERC20Upgradeable, ERC20PausableUpgradeable, ERC20VotesUpgradeable) 
    {
        if (from != address(0) && to != address(0)) {
            require(antiBot.validateTransfer(from, to), "BWKToken: antibot validation failed");
        }
        
        if (from != address(0) && to != address(0) && !excludedFromFee[from] && !excludedFromFee[to]) {
            uint256 burnAmount = amount.percentOf(burnBP);
            uint256 rewardAmount = amount.percentOf(rewardBP);
            uint256 treasuryAmount = amount.percentOf(treasuryBP);
            uint256 totalFee = burnAmount + rewardAmount + treasuryAmount;
            
            if (totalFee > 0) {
                uint256 transferAmount = amount - totalFee;
                
                if (burnAmount > 0) {
                    super._update(from, address(0xdead), burnAmount);
                }
                if (rewardAmount > 0) {
                    super._update(from, rewardDistributor, rewardAmount);
                }
                if (treasuryAmount > 0) {
                    super._update(from, treasuryAddress, treasuryAmount);
                }
                
                super._update(from, to, transferAmount);
                
                emit TaxCollected(from, burnAmount, rewardAmount, treasuryAmount);
                return;
            }
        }
        
        super._update(from, to, amount);
    }
    
    function clock() public view override returns (uint48) {
        return uint48(block.timestamp);
    }
    
    function CLOCK_MODE() public pure override returns (string memory) {
        return "mode=timestamp";
    }
    
    function nonces(address owner) public view override(ERC20VotesUpgradeable, NoncesUpgradeable) returns (uint256) {
        return super.nonces(owner);
    }
    
    function _authorizeUpgrade(address newImplementation) internal override onlyGovernance {}
}
