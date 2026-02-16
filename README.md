# MoodTech

A blockchain-based derivatives trading platform for affective computing and emotional AI technology sector metrics.

## Overview

MoodTech is a smart contract platform built on the Stacks blockchain that enables trading of derivatives based on emotional AI technology metrics, sentiment analysis, and affective computing performance indicators. The platform allows users to create, trade, and settle derivative contracts tied to sentiment scores and emotional data from AI systems.

## Features

- **AI Asset Registration**: Register emotional AI technology assets with sentiment tracking
- **Sentiment Data Recording**: Track emotional metrics and sentiment scores over time
- **Derivatives Trading**: Create and trade call, put, future, and swap derivatives
- **Position Management**: Open long or short positions in derivative contracts
- **Asset Staking**: Stake tokens in AI technology assets
- **Automated Settlement**: Settle derivative contracts at expiry based on final sentiment scores
- **Platform Balances**: Integrated deposit and withdrawal system for platform tokens
- **Fee Management**: Configurable platform fees with basis point precision

## Technical Specifications

### Blockchain Platform
- **Network**: Stacks Blockchain
- **Language**: Clarity (version 3)
- **Epoch**: Latest

### Contract Details
- **Contract Name**: MoodTech
- **Version**: 1.0.0
- **Platform Fee**: 2.5% (250 basis points, configurable)

### Data Structures

#### Emotional AI Assets
- Asset ID (unique identifier)
- Name (up to 50 characters)
- Technology type (sentiment-analysis, emotion-detection, affective-computing)
- Creator principal
- Base sentiment score (0-100 scale)
- Total data points recorded
- Active status
- Creation block height

#### Sentiment Data Points
- Sentiment score (0-100 scale)
- Emotion vector (JSON-like string format)
- Confidence level (0-100)
- Data provider principal
- Timestamp

#### Derivative Contracts
- Asset ID reference
- Derivative type (call, put, future, swap)
- Strike sentiment score
- Premium amount
- Expiry block height
- Creator principal
- Settlement status
- Final settlement score

#### User Positions
- Quantity held
- Entry price
- Position type (long/short)
- Lock period until expiry

## Installation

### Prerequisites

1. **Clarinet CLI**: Install the Clarinet development tool
```bash
curl -L https://github.com/hirosystems/clarinet/releases/download/v1.7.0/clarinet-linux-x64.tar.gz | tar xz
```

2. **Stacks Wallet**: Set up a Stacks wallet for deployment and testing

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd MoodTech
```

2. Navigate to the contract directory:
```bash
cd MoodTech_contract
```

3. Check the contract:
```bash
clarinet check
```

4. Run tests:
```bash
clarinet test
```

## Usage Examples

### 1. Register an Emotional AI Asset

```clarity
(contract-call? .MoodTech register-ai-asset
    "EmotionDetector-v1"
    "emotion-detection"
    u75)
```

This registers a new AI asset with an initial sentiment score of 75.

### 2. Record Sentiment Data

```clarity
(contract-call? .MoodTech record-sentiment-data
    u1
    u82
    "{joy: 0.45, sad: 0.12, neutral: 0.43}"
    u95)
```

Records a sentiment data point for asset #1 with a score of 82 and 95% confidence.

### 3. Create a Derivative Contract

```clarity
(contract-call? .MoodTech create-derivative
    u1
    "call"
    u80
    u100
    u1000)
```

Creates a call option on asset #1 with strike sentiment of 80, premium of 100, expiring at block 1000.

### 4. Deposit Platform Tokens

```clarity
(contract-call? .MoodTech deposit u10000)
```

Deposits 10,000 platform tokens to your balance.

### 5. Open a Position

```clarity
(contract-call? .MoodTech open-position
    u1
    u10
    true)
```

Opens a long position with 10 units in derivative #1.

### 6. Settle a Derivative

```clarity
(contract-call? .MoodTech settle-derivative
    u1
    u85)
```

Settles derivative #1 with a final sentiment score of 85.

### 7. Stake in an Asset

```clarity
(contract-call? .MoodTech stake-in-asset
    u1
    u5000)
```

Stakes 5,000 tokens in AI asset #1.

## Contract Functions Documentation

### Public Functions

#### Asset Management

**register-ai-asset**
```clarity
(register-ai-asset (name (string-ascii 50)) (tech-type (string-ascii 30)) (initial-sentiment uint))
```
Registers a new emotional AI technology asset. Returns the new asset ID.
- `name`: Asset name (max 50 characters)
- `tech-type`: Technology category
- `initial-sentiment`: Initial score (1-100)

**record-sentiment-data**
```clarity
(record-sentiment-data (asset-id uint) (sentiment-score uint) (emotion-vector (string-ascii 100)) (confidence uint))
```
Records a sentiment data point for an existing asset.
- `asset-id`: Target asset identifier
- `sentiment-score`: Current sentiment (1-100)
- `emotion-vector`: Emotion breakdown string
- `confidence`: Confidence level (0-100)

#### Derivatives Trading

**create-derivative**
```clarity
(create-derivative (asset-id uint) (deriv-type (string-ascii 20)) (strike-sentiment uint) (premium uint) (expiry uint))
```
Creates a new derivative contract. Returns the derivative ID.
- `asset-id`: Underlying asset
- `deriv-type`: "call", "put", "future", or "swap"
- `strike-sentiment`: Target sentiment score (1-100)
- `premium`: Cost per unit
- `expiry`: Expiration block height

**open-position**
```clarity
(open-position (derivative-id uint) (quantity uint) (is-long bool))
```
Opens a position in an existing derivative.
- `derivative-id`: Target derivative
- `quantity`: Number of units
- `is-long`: true for long, false for short

**settle-derivative**
```clarity
(settle-derivative (derivative-id uint) (final-sentiment uint))
```
Settles a derivative at or after expiry. Only creator or contract owner can settle.
- `derivative-id`: Derivative to settle
- `final-sentiment`: Final sentiment score (1-100)

#### Balance Management

**deposit**
```clarity
(deposit (amount uint))
```
Deposits platform tokens to user balance.

**withdraw**
```clarity
(withdraw (amount uint))
```
Withdraws platform tokens from user balance.

**stake-in-asset**
```clarity
(stake-in-asset (asset-id uint) (amount uint))
```
Stakes tokens in an AI asset.

#### Administrative Functions

**set-platform-fee**
```clarity
(set-platform-fee (new-fee uint))
```
Updates platform fee percentage. Owner only. Fee in basis points (250 = 2.5%).

**deactivate-asset**
```clarity
(deactivate-asset (asset-id uint))
```
Deactivates an AI asset. Owner only.

### Read-Only Functions

**get-asset**
```clarity
(get-asset (asset-id uint))
```
Returns asset details.

**get-sentiment-data**
```clarity
(get-sentiment-data (asset-id uint) (timestamp uint))
```
Returns sentiment data for specific asset and timestamp.

**get-derivative**
```clarity
(get-derivative (derivative-id uint))
```
Returns derivative contract details.

**get-position**
```clarity
(get-position (user principal) (derivative-id uint))
```
Returns user's position in a derivative.

**get-balance**
```clarity
(get-balance (user principal))
```
Returns user's platform token balance.

**get-stake**
```clarity
(get-stake (user principal) (asset-id uint))
```
Returns user's stake in an asset.

**get-platform-fee**
```clarity
(get-platform-fee)
```
Returns current platform fee percentage.

**get-total-volume**
```clarity
(get-total-volume)
```
Returns total platform trading volume.

**calculate-payout**
```clarity
(calculate-payout (derivative-id uint) (final-sentiment uint))
```
Calculates potential payout for a derivative at a given sentiment score.

## Deployment Guide

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deploy --testnet
```

3. Verify deployment:
```bash
clarinet console --testnet
```

### Mainnet Deployment

1. Review and update `settings/Mainnet.toml`

2. Ensure contract is audited and tested

3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

4. Verify contract on Stacks Explorer

### Deployment Checklist

- [ ] Complete comprehensive testing on devnet
- [ ] Audit smart contract code
- [ ] Configure platform fee appropriately
- [ ] Test all public functions on testnet
- [ ] Verify error handling
- [ ] Document all admin keys and procedures
- [ ] Set up monitoring and alerts
- [ ] Prepare incident response plan

## Security Notes

### Access Control

- Contract owner has exclusive rights to:
  - Set platform fees
  - Deactivate assets
- Derivative creators and contract owner can settle derivatives
- All users can register assets, record data, and trade derivatives

### Validation Checks

- Sentiment scores must be between 1-100
- Confidence levels must be between 0-100
- Derivative expiry must be in the future
- Positions cannot be opened on settled or expired derivatives
- Sufficient balance required for all transactions
- Double-settlement prevention on derivatives

### Best Practices

1. **Test Thoroughly**: Use devnet and testnet extensively before mainnet deployment
2. **Monitor Activity**: Track asset registrations and derivative settlements
3. **Validate Inputs**: All sentiment scores are validated on-chain
4. **Secure Keys**: Protect contract owner private keys with hardware wallets
5. **Audit Regularly**: Periodic security audits recommended
6. **Rate Limiting**: Consider implementing rate limits for data recording
7. **Emergency Procedures**: Maintain documented procedures for handling issues

### Known Limitations

- Sentiment data uses block height as timestamp (not precise wall-clock time)
- Emotion vectors stored as strings (not parsed on-chain)
- No automatic liquidation mechanism
- Settlement requires manual trigger by creator or owner
- Platform tokens are internal accounting (not SIP-010 tokens)

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Action restricted to contract owner |
| u101 | err-not-found | Asset or derivative not found |
| u102 | err-unauthorized | Caller not authorized for this action |
| u103 | err-invalid-amount | Invalid amount specified |
| u104 | err-insufficient-balance | Insufficient balance for operation |
| u105 | err-already-exists | Resource already exists or settled |
| u106 | err-invalid-score | Score outside valid range |
| u107 | err-position-locked | Position locked or derivative expired |

## Contributing

Contributions are welcome. Please:

1. Fork the repository
2. Create a feature branch
3. Add tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## License

This project is provided as-is for educational and commercial use. Review local regulations regarding derivatives trading before deployment.

## Support

For issues, questions, or contributions, please open an issue in the repository.

## Acknowledgments

Built with Clarinet and deployed on the Stacks blockchain.
