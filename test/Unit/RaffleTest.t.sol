// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {DeployRaffle} from "script/DeployRaffle.s.sol";
import {HelperConfig} from "script/HelperConfig.s.sol";
import {Raffle} from "src/Raffle.sol";
import {Test} from "lib/forge-std/src/Test.sol";
import {console} from "forge-std/console.sol";

contract RaffleTest is Test {
    Raffle public raffle;
    HelperConfig public helperConfig;

    address public PLAYER = makeAddr("PLAYER");
    uint256 public constant PLAYER_STARTING_BALANCE = 10 ether;

    function setUp() external {
        DeployRaffle deployer = new DeployRaffle();
        (raffle, helperConfig) = deployer.run();
        vm.deal(PLAYER, PLAYER_STARTING_BALANCE);
    }

    function testRaffleStartsWithOpenState() external {
        assert(raffle.getRaffleState() == Raffle.RaffleState.OPEN);
    }

    function testRaffleRevertsWithNotEnoughFees() external {
        //Arrange
        vm.prank(PLAYER);
        vm.expectRevert(Raffle.Raffle__NotEnoughFees.selector);
        //Act /Assert
        raffle.enterRaffle();
    }
    function testIfPlayerAdded() external {
        //Arrange
        vm.startPrank(PLAYER);
        //Act
        raffle.enterRaffle{value: raffle.getEntryFee()}();
        vm.stopPrank();
        //console.log(raffle.getEntryFee());
        //console.log(Raffle.i_entryFees);
        //Assert
        assert(raffle.getParticipant(0) == PLAYER);
    }
}
