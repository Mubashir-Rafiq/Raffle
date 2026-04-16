// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {
    VRFConsumerBaseV2Plus
} from "lib/chainlink-brownie-contracts/contracts/src/v0.8/vrf/dev/VRFConsumerBaseV2Plus.sol";

import {
    VRFV2PlusClient
} from "lib/chainlink-brownie-contracts/contracts/src/v0.8/vrf/dev/libraries/VRFV2PlusClient.sol";

import {
    AutomationCompatibleInterface
} from "lib/chainlink-brownie-contracts/contracts/src/v0.8/automation/interfaces/AutomationCompatibleInterface.sol";

import {console2} from "forge-std/console2.sol";

/**
 *@title Raffle Smart Contract
 *@author Mubashir Rafiq
 *@notice This is a simple lottery type smart contract
 */

contract Raffle is VRFConsumerBaseV2Plus, AutomationCompatibleInterface {
    // Errors
    error Raffle__NotEnoughFees();
    error Raffle__NotCompleteDuration();
    error Raffle__transferFailed();
    error Raffle__CalculatingWinner();
    error Raffle__ConditionsNotMet(
        uint256 balance,
        uint256 hasParticipants,
        uint256 raffleState
    );

    // Type Declarations
    enum RaffleState {
        OPEN,
        CALCULATING
    }

    // State Variables
    uint256 private immutable I_ENTRY_FEES;
    uint256 private immutable I_DURATION_OF_RAFFLE;
    bytes32 private immutable I_KEY_HASH;
    uint256 private immutable I_SUB_ID;
    bytes32 private immutable I_EXTRA_ARGS;
    uint32 private immutable I_CALLBACK_GAS_LIMIT;

    uint16 private constant REQUEST_CONFIRMATIONS = 3;
    uint32 private constant NUM_WORDS = 1;

    address payable[] private sParticipants;
    uint256 private sStartTime;
    address payable private sRecentWinner;

    RaffleState private raffleState = RaffleState.OPEN;

    // Events
    event participantEntered(address indexed sender);
    event WinnerPicked(address indexed winner);
    event RequestedWinnerInfo(uint256 indexed requestedWinner);

    constructor(
        uint256 entryFees,
        uint256 durationOfRaffle,
        address vrfCoordinator,
        bytes32 keyHash,
        uint256 subId,
        // bytes32 extraArgs,
        uint32 callbackGasLimit
    ) VRFConsumerBaseV2Plus(vrfCoordinator) {
        I_ENTRY_FEES = entryFees;
        I_DURATION_OF_RAFFLE = durationOfRaffle;
        I_KEY_HASH = keyHash;
        I_SUB_ID = subId;
        //I_EXTRA_ARGS = extraArgs;
        I_CALLBACK_GAS_LIMIT = callbackGasLimit;

        sStartTime = block.timestamp;
    }

    /**
     * @dev this function wil be called by chainlink nodes to check if it's time to pick a winner
     * Following should be true for UpkeepNeeded to be true:
     * 1) Duration of raffle has completed.
     * 2) Balance of the contract (Lottery) is not zero
     * 3) There is atleast one participant
     * @param -ignored
     * @return upkeepNeeded : will be true if other conditions are true
     *         -ignored
     */
    function checkUpkeep(
        bytes memory /* checkData */
    )
        public
        view
        override
        returns (bool upkeepNeeded, bytes memory /* performData */)
    {
        bool timeElapsed = (block.timestamp - sStartTime) >=
            I_DURATION_OF_RAFFLE;
        bool isBalanceNotZero = address(this).balance > 0;
        bool anyParticipants = sParticipants.length > 0;
        upkeepNeeded = timeElapsed && isBalanceNotZero && anyParticipants;
        return (upkeepNeeded, "");
        // We don't use the checkData in this example. The checkData is defined when the Upkeep was registered.
    }

    // Public Functions
    function enterRaffle() public payable {
        if (raffleState != RaffleState.OPEN) revert Raffle__CalculatingWinner();
        if (msg.value < I_ENTRY_FEES) revert Raffle__NotEnoughFees();

        sParticipants.push(payable(msg.sender));
        emit participantEntered(msg.sender);
    }

    function performUpkeep(bytes calldata /* performData */) external override {
        (bool upkeepNeeded, ) = checkUpkeep("");
        if (!upkeepNeeded) {
            revert Raffle__ConditionsNotMet(
                address(this).balance,
                sParticipants.length,
                uint256(raffleState)
            );
        }

        raffleState = RaffleState.CALCULATING;

        ///@dev request is a struct of type RandomWordsRequest (VRFV2PlusClient)
        VRFV2PlusClient.RandomWordsRequest memory request = VRFV2PlusClient
            .RandomWordsRequest({
                keyHash: I_KEY_HASH,
                subId: I_SUB_ID,
                requestConfirmations: REQUEST_CONFIRMATIONS,
                callbackGasLimit: I_CALLBACK_GAS_LIMIT,
                numWords: NUM_WORDS,
                extraArgs: VRFV2PlusClient._argsToBytes(
                    VRFV2PlusClient.ExtraArgsV1({
                        nativePayment: false // True or False
                    })
                )
            });

        uint256 requestId = s_vrfCoordinator.requestRandomWords(request);
        emit RequestedWinnerInfo(requestId);
    }

    function fulfillRandomWords(
        uint256 /* requestId */,
        uint256[] calldata randomWords
    ) internal override {
        uint256 winnerIndex = randomWords[0] % sParticipants.length;
        sRecentWinner = sParticipants[winnerIndex];

        sParticipants = new address payable[](0);
        raffleState = RaffleState.OPEN;
        sStartTime = block.timestamp;
        emit WinnerPicked(sRecentWinner);
        console2.log("Winner Index", winnerIndex);

        (bool success, ) = sRecentWinner.call{value: address(this).balance}("");
        if (!success) revert Raffle__transferFailed();
    }

    // Getter Functions
    function getParticipant(uint256 index) external view returns (address) {
        return sParticipants[index];
    }

    function getEntryFee() external view returns (uint256) {
        return I_ENTRY_FEES;
    }

    function getRaffleState() external view returns (RaffleState) {
        return raffleState;
    }

    function getStartTime() external view returns (uint256) {
        return sStartTime;
    }

    function getRecentWinner() external view returns (address) {
        return sRecentWinner;
    }
}
