# Aptos Prediction Market - Complete Full-Stack dApp

A decentralized prediction market built on Aptos blockchain using Move smart contracts and a Next.js frontend.

## 📋 Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Architecture](#architecture)
- [Prerequisites](#prerequisites)
- [Smart Contract Setup](#smart-contract-setup)
- [Frontend Setup](#frontend-setup)
- [Usage](#usage)
- [Contract Details](#contract-details)
- [Deployment](#deployment)
- [Testing](#testing)
- [Troubleshooting](#troubleshooting)
- [Contributing](#contributing)

## 🎯 Overview

This project implements a prediction market where users can:
- Create prediction markets with two options
- Buy shares in either option using APT
- Resolve markets with winning outcomes
- Claim winnings based on proportional share of the winning pool

### Tech Stack

**Smart Contract:**
- **Language:** Move
- **Network:** Aptos Devnet
- **Framework:** Aptos Move SDK

**Frontend:**
- **Framework:** Next.js 14 (App Router)
- **Language:** TypeScript
- **Styling:** Tailwind CSS
- **Wallet:** Aptos Wallet Adapter (@aptos-labs/wallet-adapter-react)
- **Aptos SDK:** @aptos-labs/ts-sdk

## ✨ Features

### Smart Contract Features

1. **Market Creation** - Owner can create new prediction markets
2. **Share Trading** - Users can buy shares in either option
3. **Market Resolution** - Owner can resolve markets after the end time
4. **Winning Claims** - Winners can claim proportional rewards
5. **View Functions** - Query market info and user shares

### Frontend Features

1. **Wallet Connection** - Connect with Petra or other Aptos wallets
2. **Market List** - View all active markets
3. **Market Details** - See market info, options, and user shares
4. **Buy Shares** - Purchase shares in predictions (UI ready)
5. **Owner Controls** - Create and resolve markets (owner only)

## 🏗️ Architecture

```
docibo-aptos/
├── sources/
│   └── prediction_market.move      # Smart contract module
├── Move.toml                       # Move package configuration
├── .aptos/
│   └── config.yaml                 # Aptos CLI configuration
└── [Frontend located separately in ../aptos-prediction-market-frontend]
```

## 📦 Prerequisites

- **Node.js** (v18 or higher)
- **npm** or **yarn**
- **Aptos CLI** - Installation instructions: https://aptos.dev/tools/aptos-cli/
- **Petra Wallet** - Browser extension: https://petra.app/

## 🔨 Smart Contract Setup

### 1. Navigate to Contract Directory

```bash
cd docibo-aptos
```

### 2. Install Aptos CLI (if not installed)

```bash
# macOS
brew install aptos

# Linux/WSL
curl -fsSL "https://aptos.dev/scripts/install-cli.py" | python3

# Or use the installer script
sh -c "$(curl -fsSL https://aptos.dev/scripts/install_cli.sh)"
```

### 3. Compile the Contract

```bash
aptos move compile --dev
```

### 4. Test the Contract (Optional)

```bash
aptos move test --dev
```

### 5. Deploy to Devnet

```bash
aptos move publish --dev
```

**Output:** You'll receive a transaction hash. The module will be published to your account address.

### 6. Verify Deployment

Check your account on Aptos Explorer:
```
https://explorer.aptoslabs.com/account/0x[f533...]
```

## 🚀 Frontend Setup

### 1. Navigate to Frontend

```bash
cd ../aptos-prediction-market-frontend
```

### 2. Install Dependencies

```bash
npm install
```

### 3. Update Contract Address

The contract address is already configured in:
- `app/page.tsx` - `OWNER_ADDRESS`
- `components/Header.tsx` - Module address
- `lib/aptos.ts` - `MODULE_ADDRESS`
- `app/market/[id]/page.tsx` - Transaction calls

**Current address:** `0xf533d14547c4c9d613cc456b87a847bfd914e666b83f1b3bb6d0baca94c30505`

To use your own deployment, replace this address in the files above.

### 4. Start Development Server

```bash
npm run dev
```

### 5. Open in Browser

Visit: http://localhost:3000

## 📖 Usage

### For Users

1. **Connect Wallet**
   - Click "Connect Wallet" button
   - Select Petra wallet
   - Approve connection

2. **View Markets**
   - Browse active markets on the home page
   - Click on any market to see details

3. **Buy Shares** (UI Ready)
   - Navigate to a market detail page
   - Enter amount in APT
   - Click "Buy Option A" or "Buy Option B"
   - Sign the transaction in your wallet

4. **Claim Winnings** (If winner)
   - After market resolution
   - If you won, click "Claim Winnings"
   - Sign the transaction

### For Contract Owner

1. **Initialize Contract**
   ```bash
   aptos move run --function-id '<your-address>::simple_prediction_market::initialize' --dev
   ```

2. **Create a Market**
   ```bash
   aptos move run --function-id '<your-address>::simple_prediction_market::create_market' \
     --args 'string:"Will BTC reach $100k by 2025?"' \
     --args 'string:"Yes"' \
     --args 'string:"No"' \
     --args 'u64:2592000' \
     --dev
   ```

3. **Resolve a Market**
   ```bash
   aptos move run --function-id '<your-address>::simple_prediction_market::resolve_market' \
     --args 'u64:0' \
     --args 'u8:1' \
     --dev
   ```

## 📄 Contract Details

### Module: `simple_prediction_market`

**Address:** `0xf533d14547c4c9d613cc456b87a847bfd914e666b83f1b3bb6d0baca94c30505`

### Functions

#### Entry Functions

1. **`initialize(account: &signer)`**
   - Initializes the contract state
   - Must be called first by the owner
   - Creates the `PredictionMarketState` resource

2. **`create_market(account: &signer, question: String, option_a: String, option_b: String, duration: u64)`**
   - Creates a new prediction market
   - Owner only
   - Duration in seconds

3. **`buy_shares(buyer: &signer, contract_address: address, market_id: u64, is_option_a: bool, amount: u64)`**
   - Buy shares in a prediction
   - Transfers APT to the owner's address
   - Amount in octas (1 APT = 100,000,000 octas)

4. **`resolve_market(account: &signer, market_id: u64, outcome: u8)`**
   - Resolve a market after end time
   - Owner only
   - Outcome: 1 for Option A, 2 for Option B

5. **`claim_winnings(user: &signer, owner: &signer, contract_address: address, market_id: u64)`**
   - Claim proportional rewards
   - Requires both user and owner signatures
   - Can only claim once

#### View Functions

1. **`get_market_count(contract_address: address): u64`**
   - Returns total number of markets

2. **`get_market_info(contract_address: address, market_id: u64): (String, u64, u8, String, String, u64, u64, bool)`**
   - Returns market details

3. **`get_shares_balance(contract_address: address, market_id: u64, user_addr: address): (u64, u64)`**
   - Returns user's shares for both options

### Events

- `MarketCreatedEvent`
- `SharesPurchasedEvent`
- `MarketResolvedEvent`
- `ClaimedEvent`

### Error Codes

```
ENOT_OWNER = 1
EINVALID_DURATION = 2
EEMPTY_OPTIONS = 3
EMARKET_ENDED = 4
EMARKET_RESOLVED = 5
EINVALID_AMOUNT = 6
EMARKET_NOT_ENDED = 7
EINVALID_OUTCOME = 8
EMARKET_NOT_RESOLVED = 9
EALREADY_CLAIMED = 10
EALREADY_INITIALIZED = 11
ENOT_INITIALIZED = 12
```

## 🚢 Deployment

### Smart Contract Deployment

#### To Devnet

```bash
aptos move publish --dev --named-addresses prediction_market=<your-address>
```

#### To Testnet

```bash
aptos move publish --named-addresses prediction_market=<your-address> --network testnet
```

#### To Mainnet

```bash
aptos move publish --named-addresses prediction_market=<your-address> --network mainnet
```

⚠️ **Warning:** Mainnet deployment requires real APT tokens.

### Frontend Deployment

#### Vercel (Recommended)

1. Push to GitHub
2. Import to Vercel
3. Configure environment variables
4. Deploy

#### Other Platforms

```bash
npm run build
npm start
```

## 🧪 Testing

### Test Smart Contract

```bash
# Run all tests
aptos move test --dev

# Run specific test
aptos move test --filter test_create_market --dev
```

### Test Frontend

```bash
# Run development server
npm run dev

# Run build test
npm run build

# Run linting
npm run lint
```

## 🔧 Configuration

### Contract Configuration

**Move.toml:**
```toml
[addresses]
prediction_market = "_"

[dev-addresses]
prediction_market = "0xf533d14547c4c9d613cc456b87a847bfd914e666b83f1b3bb6d0baca94c30505"
```

### Frontend Configuration

**Network:** Currently set to DEVNET
- Change in `lib/aptos.ts`:
  ```typescript
  new AptosConfig({ network: Network.DEVNET })
  // Options: Network.DEVNET, Network.TESTNET, Network.MAINNET
  ```

**Contract Address:** Update in:
- `app/page.tsx`
- `components/Header.tsx`
- `lib/aptos.ts`
- `app/market/[id]/page.tsx`

## 🐛 Troubleshooting

### Smart Contract Issues

**Compilation Error:**
```bash
aptos move clean && aptos move compile --dev
```

**Module Not Found:**
- Check that the module is published to the correct address
- Verify `Move.toml` has correct addresses

### Frontend Issues

**Wallet Connection Failed:**
- Ensure Petra extension is installed
- Check browser console for errors
- Try disconnecting and reconnecting

**Transaction Failed:**
- Check you have enough APT for gas
- Verify you're on the correct network (devnet)
- Check contract address is correct

**Module Not Loading:**
- Clear browser cache
- Restart dev server
- Check network tab for failed requests

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## 📝 License

This project is open source and available under the MIT License.

## 🔗 Useful Links

- **Aptos Documentation:** https://aptos.dev/
- **Move Language:** https://move-language.github.io/move/
- **Petra Wallet:** https://petra.app/
- **Aptos Explorer:** https://explorer.aptoslabs.com/
- **Aptos SDK:** https://aptos.dev/sdks/typescript-sdk/

## 💡 Next Steps

### To Complete Full Functionality

1. **Implement Transaction Signing**
   - Use `@aptos-labs/wallet-adapter-react` hooks
   - Implement `signAndSubmitTransaction` in market page
   - Add proper error handling

2. **Add Market Creation UI**
   - Form for question, options, duration
   - Submit transaction on create
   - Refresh market list

3. **Add Market Resolution UI**
   - Owner-only section
   - Buttons for both outcomes
   - Transaction submission

4. **Error Handling**
   - Transaction status tracking
   - Success/failure notifications
   - Loading states

5. **Testing**
   - Unit tests for view functions
   - Integration tests for entry functions
   - E2E tests for frontend

## 📞 Support

For issues or questions:
- Open an issue on GitHub
- Check existing documentation
- Ask in Aptos Discord

---

**Built with ❤️ on Aptos**




