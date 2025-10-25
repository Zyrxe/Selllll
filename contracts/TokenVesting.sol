// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import "@openzeppelin/contracts-upgradeable/access/AccessControlUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/utils/ReentrancyGuardUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/token/ERC20/utils/SafeERC20Upgradeable.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract TokenVesting is 
    Initializable, 
    AccessControlUpgradeable, 
    ReentrancyGuardUpgradeable,
    UUPSUpgradeable 
{
    using SafeERC20Upgradeable for IERC20;
    
    bytes32 public constant GOVERNANCE_ROLE = keccak256("GOVERNANCE_ROLE");
    
    struct VestingSchedule {
        address beneficiary;
        uint256 start;
        uint256 cliff;
        uint256 duration;
        uint256 totalAmount;
        uint256 claimed;
    }
    
    address public bwkToken;
    mapping(bytes32 => VestingSchedule) public vestingSchedules;
    mapping(address => bytes32[]) public beneficiarySchedules;
    
    event VestingCreated(bytes32 indexed scheduleId, address indexed beneficiary, uint256 amount);
    event TokensClaimed(bytes32 indexed scheduleId, address indexed beneficiary, uint256 amount);
    
    function initialize(address _bwkToken) public initializer {
        __AccessControl_init();
        __ReentrancyGuard_init();
        __UUPSUpgradeable_init();
        
        require(_bwkToken != address(0), "TokenVesting: zero token address");
        bwkToken = _bwkToken;
        
        _grantRole(DEFAULT_ADMIN_ROLE, msg.sender);
        _grantRole(GOVERNANCE_ROLE, msg.sender);
    }
    
    function createVesting(
        address beneficiary,
        uint256 start,
        uint256 cliff,
        uint256 duration,
        uint256 totalAmount
    ) external onlyRole(GOVERNANCE_ROLE) returns (bytes32) {
        require(beneficiary != address(0), "TokenVesting: zero beneficiary");
        require(duration > 0, "TokenVesting: zero duration");
        require(totalAmount > 0, "TokenVesting: zero amount");
        require(cliff <= duration, "TokenVesting: cliff exceeds duration");
        
        bytes32 scheduleId = keccak256(abi.encodePacked(beneficiary, start, totalAmount, block.timestamp));
        
        vestingSchedules[scheduleId] = VestingSchedule({
            beneficiary: beneficiary,
            start: start,
            cliff: start + cliff,
            duration: duration,
            totalAmount: totalAmount,
            claimed: 0
        });
        
        beneficiarySchedules[beneficiary].push(scheduleId);
        
        emit VestingCreated(scheduleId, beneficiary, totalAmount);
        return scheduleId;
    }
    
    function claim(bytes32 scheduleId) external nonReentrant {
        VestingSchedule storage schedule = vestingSchedules[scheduleId];
        require(schedule.beneficiary == msg.sender, "TokenVesting: not beneficiary");
        require(block.timestamp >= schedule.cliff, "TokenVesting: cliff not reached");
        
        uint256 vested = _vestedAmount(scheduleId);
        uint256 claimable = vested - schedule.claimed;
        require(claimable > 0, "TokenVesting: no tokens to claim");
        
        schedule.claimed += claimable;
        IERC20(bwkToken).safeTransfer(msg.sender, claimable);
        
        emit TokensClaimed(scheduleId, msg.sender, claimable);
    }
    
    function _vestedAmount(bytes32 scheduleId) internal view returns (uint256) {
        VestingSchedule memory schedule = vestingSchedules[scheduleId];
        
        if (block.timestamp < schedule.cliff) {
            return 0;
        }
        
        if (block.timestamp >= schedule.start + schedule.duration) {
            return schedule.totalAmount;
        }
        
        uint256 timeVested = block.timestamp - schedule.start;
        return (schedule.totalAmount * timeVested) / schedule.duration;
    }
    
    function getVestedAmount(bytes32 scheduleId) external view returns (uint256) {
        return _vestedAmount(scheduleId);
    }
    
    function getClaimableAmount(bytes32 scheduleId) external view returns (uint256) {
        VestingSchedule memory schedule = vestingSchedules[scheduleId];
        uint256 vested = _vestedAmount(scheduleId);
        return vested - schedule.claimed;
    }
    
    function _authorizeUpgrade(address newImplementation) internal override onlyRole(GOVERNANCE_ROLE) {}
}
