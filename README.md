# 🎰 Foundry Raffle

A decentralized lottery smart contract using Chainlink VRF v2.5 for provably fair randomness. Built with Foundry for blazing-fast development and testing.

## 📋 Features

- **VRF-Powered Randomness**: Chainlink Verifiable Random Function ensures fair winner selection
- **Automated Upkeep**: Chainlink Automation triggers lottery draws automatically
- **Multi-Chain**: Deploy on local Anvil or Sepolia testnet
- **Comprehensive Tests**: Full test suite with 7 passing unit tests

## 🚀 Quick Start

### Prerequisites

- [Foundry](https://book.getfoundry.sh/getting-started/installation)
- [Make](https://www.gnu.org/software/make/)
- Private key + ETH (for Sepolia deployment)

### Installation

```bash
git clone <repo>
cd foundry-raffle
forge install
```

### Testing

```bash
forge test
```

### Deployment

**Local (Anvil):**

```bash
make deploy
```

**Sepolia Testnet:**

```bash
make deploy-sepolia
```

See [DEPLOYMENT_GUIDE.md](./DEPLOYMENT_GUIDE.md) for detailed setup instructions.

## 📁 Project Structure

- `src/Raffle.sol` - Main lottery contract
- `script/` - Deployment and interaction scripts
- `test/Unit/` - Comprehensive unit tests

## 🔗 Built With

- Solidity ^0.8.19
- Foundry (Forge)
- Chainlink VRF v2.5
- Chainlink Automation

## ⚖️ License

MIT
