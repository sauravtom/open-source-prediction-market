# Complete Next.js dApp Frontend for Aptos Prediction Market

## Step 1: Create the Next.js Project

```bash
npx create-next-app@latest aptos-prediction-market-frontend --typescript --tailwind --app --no-src-dir --import-alias "@/*"
cd aptos-prediction-market-frontend
```

## Step 2: Install Dependencies

```bash
npm install @privy-io/react-auth @privy-io/aptos aptos @aptos-labs/ts-sdk
npm install -D @types/node
```

## Step 3: Project Structure

```
aptos-prediction-market-frontend/
├── app/
│   ├── layout.tsx
│   ├── page.tsx
│   ├── market/
│   │   └── [id]/
│   │       └── page.tsx
│   └── providers.tsx
├── components/
│   └── Header.tsx
├── lib/
│   └── aptos.ts
├── globals.css
├── tailwind.config.ts
├── tsconfig.json
├── package.json
└── README.md
```

## Configuration Files

### `package.json` dependencies

Add these to your existing package.json:

```json
{
  "dependencies": {
    "@privy-io/react-auth": "^1.x.x",
    "@privy-io/aptos": "^1.x.x",
    "aptos": "^1.x.x",
    "@aptos-labs/ts-sdk": "^0.x.x",
    "react": "^18",
    "react-dom": "^18",
    "next": "^14"
  },
  "devDependencies": {
    "@types/node": "^20",
    "typescript": "^5",
    "tailwindcss": "^3",
    "autoprefixer": "^10",
    "postcss": "^8"
  }
}
```

### `tailwind.config.ts`

```typescript
import type { Config } from 'tailwindcss'

const config: Config = {
  content: [
    './pages/**/*.{js,ts,jsx,tsx,mdx}',
    './components/**/*.{js,ts,jsx,tsx,mdx}',
    './app/**/*.{js,ts,jsx,tsx,mdx}',
  ],
  theme: {
    extend: {
      colors: {
        background: "var(--background)",
        foreground: "var(--foreground)",
      },
    },
  },
  plugins: [],
}
export default config
```

### `globals.css`

```css
@tailwind base;
@tailwind components;
@tailwind utilities;

:root {
  --background: #ffffff;
  --foreground: #171717;
}

@media (prefers-color-scheme: dark) {
  :root {
    --background: #0a0a0a;
    --foreground: #ededed;
  }
}

body {
  color: var(--foreground);
  background: var(--background);
  font-family: Arial, Helvetica, sans-serif;
}
```

## Code Files

### `app/layout.tsx`

```typescript
import type { Metadata } from 'next'
import { Inter } from 'next/font/google'
import './globals.css'
import { PrivyProvider } from '@privy-io/react-auth'
import Providers from './providers'

const inter = Inter({ subsets: ['latin'] })

export const metadata: Metadata = {
  title: 'Aptos Prediction Market',
  description: 'Decentralized prediction market on Aptos',
}

export default function RootLayout({
  children,
}: {
  children: React.ReactNode
}) {
  return (
    <html lang="en">
      <body className={inter.className}>
        <PrivyProvider
          appId="YOUR_PRIVY_APP_ID" // ⚠️ REPLACE WITH YOUR PRIVY APP ID
          config={{
            loginMethods: ['wallet', 'sms', 'email', 'google'],
            appearance: {
              theme: 'light',
              accentColor: '#676FFF',
            },
            embeddedWallets: {
              createOnLogin: 'users-without-wallets',
            },
          }}
        >
          <Providers>
            {children}
          </Providers>
        </PrivyProvider>
      </body>
    </html>
  )
}
```

### `app/providers.tsx`

```typescript
'use client'

import { PrivyProvider as ClientPrivyProvider } from '@privy-io/react-auth'
import { useState } from 'react'

export default function Providers({ children }: { children: React.ReactNode }) {
  return <>{children}</>
}
```

### `components/Header.tsx`

```typescript
'use client'

import { usePrivy, useWallets } from '@privy-io/react-auth'
import { useAptos } from '@privy-io/react-auth/aptos'
import { useState } from 'react'

export default function Header() {
  const { ready, authenticated, login, logout } = usePrivy()
  const { wallets } = useWallets()
  const [shortAddress, setShortAddress] = useState('')

  const aptosWallet = wallets.find((w) => w.walletClientType === 'privy')
  const address = aptosWallet?.address

  // Format address on mount
  useState(() => {
    if (address) {
      const addr = address?.toString() || ''
      setShortAddress(`${addr.slice(0, 6)}...${addr.slice(-4)}`)
    }
  })

  const MODULE_ADDRESS = '0xf533d14547c4c9d613cc456b87a847bfd914e666b83f1b3bb6d0baca94c30505' // ⚠️ Your deployed contract address

  return (
    <header className="bg-white shadow-sm border-b">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4">
        <div className="flex justify-between items-center">
          <div className="flex items-center">
            <h1 className="text-2xl font-bold text-gray-900">
              Aptos Prediction Market
            </h1>
          </div>
          <div className="flex items-center space-x-4">
            {ready && (
              <>
                {authenticated && address ? (
                  <div className="flex items-center space-x-3">
                    <div className="px-3 py-1.5 bg-gray-100 rounded-md">
                      <span className="text-sm font-mono text-gray-700">
                        {shortAddress || 'Loading...'}
                      </span>
                    </div>
                    <button
                      onClick={logout}
                      className="px-4 py-2 bg-red-600 text-white rounded-md hover:bg-red-700 transition-colors"
                    >
                      Disconnect
                    </button>
                  </div>
                ) : (
                  <button
                    onClick={login}
                    className="px-4 py-2 bg-blue-600 text-white rounded-md hover:bg-blue-700 transition-colors"
                  >
                    Connect Wallet
                  </button>
                )}
              </>
            )}
          </div>
        </div>
      </div>
    </header>
  )
}
```

### `lib/aptos.ts`

```typescript
import { Aptos, AptosConfig, Network } from '@aptos-labs/ts-sdk'

// Configure Aptos client
const config = new AptosConfig({ network: Network.DEVNET })
export const aptos = new Aptos(config)

// ⚠️ REPLACE WITH YOUR DEPLOYED CONTRACT ADDRESS
export const MODULE_ADDRESS = '0xf533d14547c4c9d613cc456b87a847bfd914e666b83f1b3bb6d0baca94c30505'

export interface Market {
  market_id: number
  question: string
  end_time: number
  outcome: number
  option_a: string
  option_b: string
  total_option_a_shares: number
  total_option_b_shares: number
  resolved: boolean
}

export interface UserShares {
  option_a_shares: number
  option_b_shares: number
}

// Get market count
export async function getMarketCount(): Promise<number> {
  const resourceAddress = MODULE_ADDRESS
  try {
    const resource = await aptos.view<[], [number]>({
      function: `${MODULE_ADDRESS}::simple_prediction_market::get_market_count`,
      typeArguments: [],
      functionArguments: [resourceAddress],
    })
    return resource[0]
  } catch (error) {
    console.error('Error fetching market count:', error)
    return 0
  }
}

// Get market info
export async function getMarketInfo(marketId: number): Promise<Market | null> {
  try {
    const result = await aptos.view<[number], [string, string, number, number, number, number, boolean]>({
      function: `${MODULE_ADDRESS}::simple_prediction_market::get_market_info`,
      typeArguments: [],
      functionArguments: [MODULE_ADDRESS, marketId],
    })

    // The result is a tuple, we need to extract it properly
    // Adjust based on the actual return type
    return null // Placeholder
  } catch (error) {
    console.error('Error fetching market info:', error)
    return null
  }
}

// Get user shares
export async function getUserShares(
  marketId: number,
  userAddress: string
): Promise<UserShares | null> {
  try {
    const result = await aptos.view<[string, number, string], [string, string]>({
      function: `${MODULE_ADDRESS}::simple_prediction_market::get_shares_balance`,
      typeArguments: [],
      functionArguments: [MODULE_ADDRESS, marketId, userAddress],
    })
    
    return {
      option_a_shares: parseInt(result[0]),
      option_b_shares: parseInt(result[1]),
    }
  } catch (error) {
    console.error('Error fetching user shares:', error)
    return null
  }
}
```

### `app/page.tsx` (Home Page)

```typescript
'use client'

import { useState, useEffect } from 'react'
import { useRouter } from 'next/navigation'
import { useWallets } from '@privy-io/react-auth'
import Header from '@/components/Header'

export default function Home() {
  const router = useRouter()
  const { wallets } = useWallets()
  const [marketCount, setMarketCount] = useState(0)
  const [isOwner, setIsOwner] = useState(false)
  const [loading, setLoading] = useState(true)

  const aptosWallet = wallets.find((w) => w.walletClientType === 'privy')
  const address = aptosWallet?.address
  const OWNER_ADDRESS = '0xf533d14547c4c9d613cc456b87a847bfd914e666b83f1b3bb6d0baca94c30505'

  useEffect(() => {
    if (address) {
      setIsOwner(address.toString().toLowerCase() === OWNER_ADDRESS.toLowerCase())
    }
  }, [address])

  return (
    <div className="min-h-screen bg-gray-50">
      <Header />
      <main className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
        <div className="flex justify-between items-center mb-8">
          <h2 className="text-3xl font-bold text-gray-900">Active Markets</h2>
          {isOwner && (
            <button
              onClick={() => router.push('/create')}
              className="px-6 py-3 bg-green-600 text-white rounded-lg hover:bg-green-700 transition-colors font-medium"
            >
              + Create Market
            </button>
          )}
        </div>

        <div className="grid gap-6">
          {/* Market list will go here */}
          <div className="bg-white rounded-lg shadow p-6">
            <p className="text-gray-600">
              Markets will be displayed here. Click "Create Market" to get started.
            </p>
          </div>
        </div>
      </main>
    </div>
  )
}
```

### `app/market/[id]/page.tsx`

```typescript
'use client'

import { useState, useEffect } from 'react'
import { useParams } from 'next/navigation'
import { useWallets } from '@privy-io/react-auth'
import { Aptos } from '@aptos-labs/ts-sdk'
import Header from '@/components/Header'

export default function MarketPage() {
  const params = useParams()
  const marketId = params?.id as string
  const { wallets } = useWallets()
  const [market, setMarket] = useState<any>(null)
  const [loading, setLoading] = useState(true)
  const [amount, setAmount] = useState('')
  const [actionLoading, setActionLoading] = useState(false)

  const aptosWallet = wallets.find((w) => w.walletClientType === 'privy')
  const address = aptosWallet?.address

  const MODULE_ADDRESS = '0xf533d14547c4c9d613cc456b87a847bfd914e666b83f1b3bb6d0baca94c30505'

  const handleBuyShares = async (isOptionA: boolean) => {
    if (!address || !amount) return
    
    setActionLoading(true)
    try {
      const aptos = new Aptos({ network: 'devnet' })
      const transaction = await aptos.transaction.build.simple({
        sender: address.toString(),
        data: {
          function: `${MODULE_ADDRESS}::simple_prediction_market::buy_shares`,
          functionArguments: [
            MODULE_ADDRESS,
            parseInt(marketId),
            isOptionA,
            parseInt(amount) * 100_000_000, // Convert to octas
          ],
        },
      })
      
      const pendingTxn = await aptos.signAndSubmitTransaction({
        signer: aptosWallet,
        transaction,
      })
      
      await aptos.waitForTransaction({ transactionHash: pendingTxn.hash })
      alert('Shares purchased successfully!')
      setAmount('')
    } catch (error) {
      console.error('Error buying shares:', error)
      alert('Failed to buy shares')
    } finally {
      setActionLoading(false)
    }
  }

  return (
    <div className="min-h-screen bg-gray-50">
      <Header />
      <main className="max-w-4xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
        {loading ? (
          <div className="text-center py-12">
            <p className="text-gray-600">Loading market...</p>
          </div>
        ) : (
          <div className="bg-white rounded-lg shadow-lg p-8">
            <h1 className="text-3xl font-bold text-gray-900 mb-6">
              {market?.question || 'Market'}
            </h1>

            {/* Market Status */}
            <div className="mb-6">
              <span className={`px-3 py-1 rounded-full text-sm font-medium ${
                market?.resolved ? 'bg-green-100 text-green-800' : 'bg-blue-100 text-blue-800'
              }`}>
                {market?.resolved ? 'Resolved' : 'Active'}
              </span>
            </div>

            {/* Options */}
            <div className="grid md:grid-cols-2 gap-6 mb-8">
              <div className="border-2 border-gray-200 rounded-lg p-6">
                <h3 className="text-xl font-semibold mb-2">Option A</h3>
                <p className="text-gray-700 mb-4">{market?.option_a}</p>
                <p className="text-sm text-gray-500">
                  Total shares: {market?.total_option_a_shares?.toString() || '0'}
                </p>
              </div>

              <div className="border-2 border-gray-200 rounded-lg p-6">
                <h3 className="text-xl font-semibold mb-2">Option B</h3>
                <p className="text-gray-700 mb-4">{market?.option_b}</p>
                <p className="text-sm text-gray-500">
                  Total shares: {market?.total_option_b_shares?.toString() || '0'}
                </p>
              </div>
            </div>

            {/* Buy Shares Form */}
            {!market?.resolved && (
              <div className="border-t pt-6">
                <h3 className="text-lg font-semibold mb-4">Buy Shares</h3>
                <div className="flex gap-4 mb-4">
                  <input
                    type="number"
                    placeholder="Amount (APT)"
                    value={amount}
                    onChange={(e) => setAmount(e.target.value)}
                    className="flex-1 px-4 py-2 border border-gray-300 rounded-md"
                  />
                </div>
                <div className="flex gap-4">
                  <button
                    onClick={() => handleBuyShares(true)}
                    disabled={actionLoading}
                    className="flex-1 px-6 py-3 bg-blue-600 text-white rounded-lg hover:bg-blue-700 disabled:opacity-50"
                  >
                    Buy Option A
                  </button>
                  <button
                    onClick={() => handleBuyShares(false)}
                    disabled={actionLoading}
                    className="flex-1 px-6 py-3 bg-purple-600 text-white rounded-lg hover:bg-purple-700 disabled:opacity-50"
                  >
                    Buy Option B
                  </button>
                </div>
              </div>
            )}
          </div>
        )}
      </main>
    </div>
  )
}
```

## Important Setup Steps

### 1. Get Your Privy App ID

1. Go to https://privy.io and sign up/login
2. Create a new application
3. Copy your App ID
4. Replace `YOUR_PRIVY_APP_ID` in `app/layout.tsx`

### 2. Contract Address Configuration

The contract has been deployed to:
```
0xf533d14547c4c9d613cc456b87a847bfd914e666b83f1b3bb6d0baca94c30505
```

This address is already configured in:
- `components/Header.tsx`
- `lib/aptos.ts`
- `app/page.tsx`
- `app/market/[id]/page.tsx`

### 3. Run the Development Server

```bash
npm run dev
```

Visit http://localhost:3000

## Next Steps

1. The frontend is configured with TypeScript and Tailwind
2. Privy is set up for authentication
3. You need to add:
   - Market list fetching logic
   - Market detail fetching
   - Create market functionality
   - Resolve market functionality
   - Claim winnings functionality

## Notes

- The contract uses `owner` account to hold funds
- The `claim_winnings` function requires both user and owner signatures
- The contract address `0xf533...` is the account that published the module
- Make sure to handle all edge cases in the UI

