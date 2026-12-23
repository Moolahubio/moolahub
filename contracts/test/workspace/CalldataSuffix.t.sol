// SPDX-License-Identifier: UNLICENSED
pragma solidity 0.8.39;

import {Test} from "forge-std/Test.sol";
import {Clones} from "@openzeppelin/contracts/proxy/Clones.sol";

/// @dev Stand-in target for the checks below. It is not product code and is never deployed.
contract CalldataProbe {
    uint256 public amount;
    address public account;
    bytes public payload;

    function setFixed(uint256 newAmount, address newAccount) external {
        amount = newAmount;
        account = newAccount;
    }

    function setDynamic(bytes calldata newPayload, uint256 newAmount) external {
        payload = newPayload;
        amount = newAmount;
    }
}

/// @notice Workspace checks for two rules the design depends on, run against the pinned compiler
/// and the pinned OpenZeppelin release:
///
///  1. Rule 11: contracts tolerate trailing calldata. Every transaction we originate ends with an
///     ERC-8021 Builder Code suffix, so a call must behave the same with and without it, both when
///     made directly and when made through an EIP-1167 clone (the per-circle instance pattern).
///  2. Rule 4: a circle's address is recomputed on the device. That needs the CREATE2 address
///     predicted from (implementation, salt, deployer) to equal the address actually deployed.
///
/// These prove the toolchain behaves as the design assumes. They say nothing about the circle
/// contracts, which do not exist yet.
contract CalldataSuffixTest is Test {
    /// @dev The example suffix from Base's Builder Codes documentation, for the example code
    /// "bc_b7k3p9da": code bytes, code length (0x0b), schema id (0x00), then the 16-byte ERC-8021
    /// marker. It is not Moolahub's code, which is not registered yet.
    bytes internal constant EXAMPLE_SUFFIX = hex"62635f62376b33703964610b0080218021802180218021802180218021";

    bytes16 internal constant ERC8021_MARKER = 0x80218021802180218021802180218021;

    CalldataProbe internal implementation;

    function setUp() public {
        implementation = new CalldataProbe();
    }

    function test_ExampleSuffixEndsWithMarker() public pure {
        bytes memory suffix = EXAMPLE_SUFFIX;
        assertEq(suffix.length, 29);
        bytes16 tail;
        assembly ("memory-safe") {
            // Last 16 bytes of the suffix.
            tail := mload(add(add(suffix, 0x20), sub(mload(suffix), 16)))
        }
        assertEq(tail, ERC8021_MARKER);
    }

    function test_FixedArgs_DirectCall_IgnoresSuffix() public {
        address who = makeAddr("who");
        bytes memory data = bytes.concat(abi.encodeCall(CalldataProbe.setFixed, (1_234_567, who)), EXAMPLE_SUFFIX);

        (bool ok,) = address(implementation).call(data);

        assertTrue(ok);
        assertEq(implementation.amount(), 1_234_567);
        assertEq(implementation.account(), who);
    }

    function test_DynamicArgs_DirectCall_IgnoresSuffix() public {
        bytes memory inner = hex"deadbeef00112233";
        bytes memory data = bytes.concat(abi.encodeCall(CalldataProbe.setDynamic, (inner, 42)), EXAMPLE_SUFFIX);

        (bool ok,) = address(implementation).call(data);

        assertTrue(ok);
        // The suffix must not leak into the decoded bytes argument.
        assertEq(implementation.payload(), inner);
        assertEq(implementation.amount(), 42);
    }

    function testFuzz_AnySuffix_DirectCall_SameResult(uint256 newAmount, address newAccount, bytes calldata suffix)
        public
    {
        bytes memory data = bytes.concat(abi.encodeCall(CalldataProbe.setFixed, (newAmount, newAccount)), suffix);

        (bool ok,) = address(implementation).call(data);

        assertTrue(ok);
        assertEq(implementation.amount(), newAmount);
        assertEq(implementation.account(), newAccount);
    }

    function testFuzz_AnySuffix_DynamicArgs_SameResult(bytes calldata inner, uint256 newAmount, bytes calldata suffix)
        public
    {
        bytes memory data = bytes.concat(abi.encodeCall(CalldataProbe.setDynamic, (inner, newAmount)), suffix);

        (bool ok,) = address(implementation).call(data);

        assertTrue(ok);
        assertEq(implementation.payload(), inner);
        assertEq(implementation.amount(), newAmount);
    }

    function test_Clone_ForwardsCallWithSuffix() public {
        CalldataProbe clone = CalldataProbe(Clones.clone(address(implementation)));
        address who = makeAddr("who");
        bytes memory data = bytes.concat(abi.encodeCall(CalldataProbe.setFixed, (99, who)), EXAMPLE_SUFFIX);

        (bool ok,) = address(clone).call(data);

        assertTrue(ok);
        assertEq(clone.amount(), 99);
        assertEq(clone.account(), who);
        // State lives in the clone, not in the implementation it delegates to.
        assertEq(implementation.amount(), 0);
        assertEq(implementation.account(), address(0));
    }

    function testFuzz_DeterministicClone_AddressMatchesPrediction(bytes32 salt) public {
        address predicted = Clones.predictDeterministicAddress(address(implementation), salt, address(this));

        address deployed = Clones.cloneDeterministic(address(implementation), salt);

        assertEq(deployed, predicted);
        assertGt(deployed.code.length, 0);
    }

    function test_DeterministicClone_AddressDependsOnEveryInput() public {
        CalldataProbe other = new CalldataProbe();
        bytes32 salt = keccak256("circle-1");

        address base = Clones.predictDeterministicAddress(address(implementation), salt, address(this));

        assertNotEq(base, Clones.predictDeterministicAddress(address(other), salt, address(this)));
        assertNotEq(
            base, Clones.predictDeterministicAddress(address(implementation), keccak256("circle-2"), address(this))
        );
        assertNotEq(base, Clones.predictDeterministicAddress(address(implementation), salt, makeAddr("other deployer")));
    }

    function test_DeterministicClone_SameSaltTwice_Reverts() public {
        bytes32 salt = keccak256("circle-1");
        Clones.cloneDeterministic(address(implementation), salt);

        vm.expectRevert();
        // A failed CREATE2 burns the gas it was given, so give it a bounded amount.
        this.cloneAgain{gas: 500_000}(salt);
    }

    /// @dev External so the revert happens one call deeper than the expectation.
    function cloneAgain(bytes32 salt) external returns (address) {
        return Clones.cloneDeterministic(address(implementation), salt);
    }
}
