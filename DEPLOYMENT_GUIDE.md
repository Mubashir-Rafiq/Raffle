# Deployment Guide

## Prerequisites

### Setup Environment Variables

Edit `.env` and add your Sepolia private key:

```env
SEPOLIA_RPC_URL=https://eth-sepolia.g.alchemy.com/v2/7RXojfsIRRU2fjQHBfH15
PRIVATE_KEY=your_sepolia_private_key_here
```

⚠️ **NEVER commit `.env` to version control** - it's already in `.gitignore`

---

## Local Deployment (Anvil)

Deploy to local Anvil with automatic subscription creation and funding:

```bash
# Start Anvil in a separate terminal
anvil

# In another terminal
make deploy
```

**What happens automatically:**

- ✅ Creates VRF subscription
- ✅ Funds subscription with 100 LINK (mock)
- ✅ Deploys Raffle contract
- ✅ Adds Raffle as consumer to subscription

---

## Sepolia Testnet Deployment

**Two-step process:**

### Step 1: Create Subscription and Deploy

```bash
make deploy-sepolia
```

This will:

- ✅ Creates VRF subscription on Sepolia
- ✅ Deploys Raffle contract
- ✅ **Saves** subscription ID to console output

**Important:** Copy the subscription ID from the logs (look for "Subscription ID:" in output)

### Step 2: Fund Your Subscription

Go to https://vrf.chain.link/sepolia and:

1. Select your subscription
2. Click "Add funds"
3. Add at least **5 LINK tokens** (or manually via your account's LINK balance)

### Step 3: Add Raffle as Consumer (1 click on VRF dashboard)

On the same subscription page:

1. Click "Add Consumer"
2. Paste your Raffle contract address (from Step 1 output)
3. Confirm

**After these steps:**

- ✅ Raffle can now request random numbers from Chainlink VRF
- ✅ All setup is complete!

---

## Deployment Commands

| Command                                  | Target           | Behavior                                                |
| ---------------------------------------- | ---------------- | ------------------------------------------------------- |
| `make deploy`                            | Local Anvil      | Fully automated (1 command)                             |
| `make deploy-sepolia`                    | Sepolia          | Creates contract + subscription (manual funding needed) |
| `make test`                              | Local            | Run unit tests                                          |
| `forge test --fork-url $SEPOLIA_RPC_URL` | Fork simulations | Test on Sepolia state                                   |

---

## Troubleshooting

### ❌ "ERC20: transfer amount exceeds balance"

- **Cause:** Insufficient LINK tokens on Sepolia
- **Fix:**
  1. Get LINK tokens from https://faucets.chain.link/sepolia
  2. Ensure your account has LINK balance
  3. Retry `make deploy-sepolia`

### ❌ "No deployment artifacts found"

- **Cause:** Default account lacks permissions or funds
- **Fix:** Ensure your private key's account has:
  - Sufficient ETH (for gas fees)
  - LINK tokens (for VRF funding)

### ❌ "Invalid RPC URL"

- **Cause:** SEPOLIA_RPC_URL not set or invalid
- **Fix:** Check `.env` has correct Alchemy URL and API key

---

## Notes

- **Local (Anvil):** Fully automated in a single command with mock contracts
- **Sepolia:** Automatic contract+subscription creation, then manual funding + consumer addition via VRF dashboard
- Sepolia VRF funding must be done via the official dashboard to ensure proper authentication
- All deployments create broadcast artifacts in `broadcast/` directory for replay capability
