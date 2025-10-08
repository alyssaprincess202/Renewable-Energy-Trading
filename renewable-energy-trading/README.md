# Renewable Energy Trading - P2P Marketplace

A decentralized peer-to-peer marketplace smart contract for trading renewable energy (solar and wind) on the Stacks blockchain.

## Overview

This smart contract enables individuals and organizations with renewable energy generation capacity to sell their excess energy directly to buyers without intermediaries. It creates a transparent, efficient marketplace for solar and wind energy trading using blockchain technology.

## Features

- **Energy Credit System** - Track renewable energy production in kWh
- **P2P Marketplace** - Direct trading between energy producers and consumers
- **Multiple Energy Types** - Support for solar and wind energy
- **Transparent Pricing** - Sellers set their own price per kWh
- **Automated Settlement** - Instant STX payment and energy credit transfer
- **Immutable Records** - All transactions recorded on blockchain

## How It Works

### For Energy Producers (Sellers)

1. **Add Energy Credits** - Record your generated renewable energy
2. **Create Listing** - List energy for sale with your desired price
3. **Receive Payment** - Get paid in STX when buyers purchase your energy

### For Energy Consumers (Buyers)

1. **Browse Listings** - View available energy listings on the marketplace
2. **Purchase Energy** - Buy energy credits by paying with STX
3. **Use Credits** - Energy credits added to your balance for use

## Contract Functions

### Public Functions

#### `add-energy`
```clarity
(add-energy (amount uint) (energy-type (string-ascii 10)))
```
Adds renewable energy credits to your balance.

**Parameters:**
- `amount` - Energy amount in kWh (must be > 0)
- `energy-type` - Type of energy ("solar" or "wind")

**Returns:** Amount added

**Example:**
```clarity
(contract-call? .renewable-energy add-energy u100 "solar")
```

#### `create-listing`
```clarity
(create-listing (energy-kwh uint) (price-per-kwh uint) (energy-type (string-ascii 10)))
```
Creates a marketplace listing to sell energy.

**Parameters:**
- `energy-kwh` - Amount of energy to sell (must be ≤ your balance)
- `price-per-kwh` - Price in micro-STX per kWh
- `energy-type` - Type of energy being sold

**Returns:** Listing ID

**Example:**
```clarity
(contract-call? .renewable-energy create-listing u50 u1000 "solar")
;; Lists 50 kWh of solar energy at 1000 micro-STX per kWh
```

#### `buy-energy`
```clarity
(buy-energy (listing-id uint))
```
Purchases energy from an active listing.

**Parameters:**
- `listing-id` - ID of the listing to purchase

**Returns:** Total payment amount

**Example:**
```clarity
(contract-call? .renewable-energy buy-energy u1)
```

### Read-Only Functions

#### `get-balance`
```clarity
(get-balance (user principal))
```
Returns the energy credit balance for a user.

**Example:**
```clarity
(contract-call? .renewable-energy get-balance tx-sender)
```

#### `get-listing`
```clarity
(get-listing (id uint))
```
Retrieves details of a marketplace listing.

**Returns:**
- `seller` - Principal of the seller
- `energy-kwh` - Amount of energy
- `price-per-kwh` - Price per kWh
- `energy-type` - Type of energy
- `is-active` - Whether listing is still available

**Example:**
```clarity
(contract-call? .renewable-energy get-listing u1)
```

## Usage Example

### Complete Trading Flow

```clarity
;; Step 1: Producer adds 200 kWh of solar energy
(contract-call? .renewable-energy add-energy u200 "solar")

;; Step 2: Producer creates listing for 150 kWh at 1500 micro-STX/kWh
(contract-call? .renewable-energy create-listing u150 u1500 "solar")
;; Returns: (ok u1) - Listing ID is 1

;; Step 3: Check listing details
(contract-call? .renewable-energy get-listing u1)

;; Step 4: Buyer purchases the energy
(contract-call? .renewable-energy buy-energy u1)
;; Payment: 150 kWh * 1500 = 225,000 micro-STX transferred to seller

;; Step 5: Verify buyer received energy credits
(contract-call? .renewable-energy get-balance 'ST1BUYER...)
;; Returns: u150
```

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | `err-unauthorized` | Unauthorized access or listing not active |
| u101 | `err-insufficient-energy` | Not enough energy balance to create listing |
| u102 | `err-invalid-amount` | Invalid amount (zero or negative) |

## Technical Details

### Data Structures

**Energy Listings Map**
```clarity
{ listing-id: uint } -> {
  seller: principal,
  energy-kwh: uint,
  price-per-kwh: uint,
  energy-type: (string-ascii 10),
  is-active: bool
}
```

**User Balances Map**
```clarity
{ user: principal } -> { energy-kwh: uint }
```

### Pricing

Prices are denominated in **micro-STX** (1 STX = 1,000,000 micro-STX).

Example pricing:
- 1000 micro-STX/kWh = 0.001 STX per kWh
- 1500 micro-STX/kWh = 0.0015 STX per kWh

## Benefits

### For Producers
- **Monetize Excess Energy** - Earn income from surplus generation
- **Set Your Price** - Control pricing for your energy
- **Direct Sales** - No middleman fees
- **Instant Payment** - Receive STX immediately upon sale

### For Consumers
- **Competitive Pricing** - Choose from multiple sellers
- **Renewable Energy** - Support clean energy adoption
- **Transparency** - Verify energy source and pricing
- **Flexibility** - Buy energy as needed

### For the Environment
- **Incentivizes Renewables** - Economic rewards for clean energy
- **Distributed Generation** - Encourages local energy production
- **Efficient Utilization** - Reduces energy waste

## Security Features

1. **Balance Validation** - Cannot list more energy than owned
2. **Double-Spend Prevention** - Listings deduct from seller balance
3. **Payment Verification** - STX transfer required before credit transfer
4. **Atomic Transactions** - Payment and energy transfer happen together
5. **Listing Deactivation** - Prevents double-purchasing same listing

## Use Cases

- **Residential Solar** - Homeowners selling excess rooftop solar
- **Community Wind** - Local wind farms trading with neighbors
- **Business Energy** - Companies monetizing renewable installations
- **Microgrids** - Peer-to-peer energy within local networks
- **Energy Cooperatives** - Shared renewable energy systems

## Deployment

Deploy using Clarinet:

```bash
clarinet contract publish renewable-energy
```

## Testing

Run the comprehensive test suite:

```bash
npm test
```

The test suite includes 16 test cases covering:
- Energy balance management
- Listing creation and validation
- Purchase transactions
- Error handling
- Multi-user scenarios

## Future Enhancements

- **Time-based Pricing** - Peak/off-peak rate adjustments
- **Bulk Discounts** - Volume-based pricing tiers
- **Energy Storage** - Integration with battery systems
- **Carbon Credits** - Track environmental impact
- **Smart Matching** - Automatic buyer-seller pairing
- **Subscription Model** - Recurring energy purchases
- **Regional Markets** - Location-based trading zones
- **Rating System** - Seller reliability scores

## Requirements

- Stacks blockchain wallet
- STX for purchasing energy
- Clarinet for development and testing

## Contributing

Contributions welcome! Please ensure all tests pass before submitting pull requests.

## License

MIT License - Open source for renewable energy advancement

## Support

For questions or issues:
- Review the [Stacks Documentation](https://docs.stacks.co)
- Check existing issues on GitHub
- Join the Stacks community forum

## Disclaimer

This smart contract is provided as-is for educational and development purposes. Users should conduct their own security audits before deploying to production. Energy credits are virtual tokens and do not represent physical energy delivery or regulatory compliance with utility laws.

---

**Built on Stacks | Powered by Bitcoin | Securing a Renewable Future**