# ShieldCover

A decentralized peer-to-peer insurance protocol that eliminates traditional insurance intermediaries through blockchain-based risk pooling, community governance, and automated claims processing.

## Overview

ShieldCover revolutionizes insurance by creating transparent, community-driven coverage where policy holders collectively pool risks and democratically decide on claims. Using smart contracts, the platform provides fair, automated, and trustless insurance services across multiple coverage types.

## Key Features

- **Peer-to-Peer Insurance**: Direct risk sharing between community members
- **Multi-Coverage Support**: Health, Property, Travel, and Cyber insurance
- **Dynamic Risk Pricing**: Premiums adjust based on individual and community risk
- **Democratic Claims Processing**: Community votes on claim validity
- **Automated Payouts**: Approved claims processed instantly via smart contract
- **Transparent Operations**: All policies, claims, and votes are publicly auditable
- **Adaptive Risk Assessment**: Continuous risk scoring based on claim history

## Coverage Types

### 🏥 Health Insurance (Type 1)
- Medical expenses and healthcare coverage
- Emergency treatment protection
- Prescription and therapy costs

### 🏠 Property Insurance (Type 2)  
- Home and vehicle protection
- Asset damage coverage
- Theft and vandalism protection

### ✈️ Travel Insurance (Type 3)
- Trip cancellation coverage
- Lost luggage protection
- Medical emergencies abroad

### 🔐 Cyber Insurance (Type 4)
- Digital asset theft protection
- Identity theft coverage
- Cybersecurity incident response

## How It Works

### 1. Create Policy
```clarity
;; Create 1-year health insurance policy for 100 STX coverage
(create-policy u1 u100000000 u52560) ;; health, 100 STX, 1 year
```

### 2. Premium Calculation
- **Base Rate**: 1% of coverage amount annually
- **Risk Multiplier**: Adjusted by coverage pool performance
- **Personal Risk Score**: Individual claim history factor
- **Minimum Premium**: 0.1 STX floor

### 3. File Claims
```clarity
;; Submit medical claim with evidence
(file-claim u1 u5000000 "Medical Emergency" 0xabcd1234...)
```

### 4. Community Voting
```clarity
;; Vote to approve or reject claim
(vote-on-claim u1 true) ;; Approve claim
```

### 5. Claim Processing
```clarity
;; Process approved claim (anyone can trigger)
(process-claim u1)
```

## Core Functions

### Policy Management
- `create-policy(coverage-type, coverage-amount, duration-blocks)` - Purchase insurance coverage
- `calculate-premium(coverage-amount, coverage-type, holder)` - Preview premium cost
- `is-policy-valid(policy-id)` - Check policy active status
- `get-policy-info(policy-id)` - View policy details

### Claims System
- `file-claim(policy-id, claim-amount, claim-type, evidence-hash)` - Submit insurance claim
- `vote-on-claim(claim-id, approve)` - Vote on claim validity
- `process-claim(claim-id)` - Execute approved claim payout
- `get-claim-info(claim-id)` - View claim details and voting status

### Analytics & Risk
- `get-pool-info(coverage-type)` - View pool statistics and balance
- `get-risk-assessment(holder, coverage-type)` - Check individual risk profile

## Economic Model

### Premium Pool System
- **Pooled Premiums**: All payments collected into coverage-specific pools
- **Risk Sharing**: Claims paid from collective pool funds
- **Dynamic Pricing**: Premiums adjust based on pool performance and individual risk

### Risk Assessment
- **Initial Score**: New users start with baseline 100 risk score
- **Claim Impact**: Approved claims increase individual risk score by 10 points
- **Premium Adjustment**: Higher risk scores result in higher premiums
- **Community Balance**: Frequent claimers pay more, subsidizing low-risk members

### Voting & Governance
- **Democratic Process**: All active policy holders can vote on claims
- **Minimum Threshold**: 3+ votes required for claim approval
- **Majority Rules**: Claims approved when votes-for > votes-against
- **Time Limits**: 10-day voting period for all claims

## Security Features

### Claim Protection
- **Evidence Requirements**: All claims must include cryptographic evidence hash
- **Ownership Verification**: Only policy holders can file claims on their policies
- **Amount Limits**: Claims cannot exceed policy coverage amount
- **Time Validation**: Claims only valid during policy active period

### Vote Integrity
- **One Vote Per User**: Each address can vote once per claim
- **Time-Limited Voting**: Voting closes after deadline
- **Transparent Process**: All votes are publicly recorded and auditable

### Financial Security
- **Pool Solvency**: Claims only processed if sufficient pool funds available
- **Coverage Ratios**: Maximum 10x coverage-to-premium ratio enforced
- **Minimum Thresholds**: Prevents spam with minimum premium requirements

## Use Cases

### Individual Coverage
- **Freelancers**: Protect against income loss and cyber attacks
- **Digital Nomads**: Comprehensive travel and health coverage while abroad
- **Crypto Holders**: Insurance for digital asset theft and exchange failures
- **Small Business Owners**: Affordable property and liability coverage

### Community Insurance
- **DAO Protection**: Governance and treasury insurance for DAOs  
- **Developer Coverage**: Smart contract exploit and bug bounty insurance
- **Creator Economy**: Content creator income and IP protection
- **Gaming Guilds**: Virtual asset and account protection for gamers

### Specialized Markets
- **DeFi Users**: Protocol failure and impermanent loss coverage
- **NFT Collectors**: Digital art theft and marketplace fraud protection
- **Staking Validators**: Slashing and downtime penalty coverage
- **Cross-Chain Users**: Bridge failure and wrapped token depeg protection

## Getting Started

### 1. Assess Your Risk
Determine coverage type and amount needed based on your risk exposure.

### 2. Calculate Premium
```clarity
(calculate-premium u50000000 u2 'SP1234...) ;; 50 STX property coverage
```

### 3. Purchase Policy
Pay premium and receive policy ID for future reference.

### 4. Participate in Governance
Vote on community claims to help maintain pool integrity.

### 5. File Claims When Needed
Submit claims with evidence during covered incidents.

## Risk Considerations

### For Policy Holders
- **Premium Loss Risk**: Premiums are not refundable if no claims filed
- **Coverage Limits**: Claims cannot exceed policy coverage amounts  
- **Community Dependency**: Claim approval depends on community vote
- **Risk Score Impact**: Filing claims increases future premium costs

### For the Ecosystem
- **Pool Depletion**: High claim frequency could exhaust pool funds
- **Voting Participation**: Low voter turnout could stall claim processing
- **Risk Assessment Accuracy**: Pricing depends on effective risk evaluation
- **Regulatory Compliance**: Local insurance regulations may apply

## Technical Specifications

- **Maximum Coverage Ratio**: 10x premium (prevents over-leveraging)
- **Minimum Premium**: 0.1 STX (prevents spam policies)
- **Voting Period**: 10 days (1440 blocks)
- **Minimum Votes**: 3 votes required for claim approval
- **Policy Duration**: Minimum 1 day, maximum unlimited

## Governance Participation

### Voting Rights
- **Active Policy Holders**: Must have valid, unexpired policy
- **Equal Voting Power**: One vote per address regardless of premium paid
- **Informed Decisions**: Access to claim evidence and details

### Community Responsibilities
- **Fair Evaluation**: Vote based on evidence and merit
- **Timely Participation**: Vote within the 10-day window
- **Ecosystem Health**: Consider long-term pool sustainability

**Perfect for**: Communities seeking decentralized insurance alternatives, individuals wanting transparent coverage without traditional insurers, DAOs protecting treasuries and operations, and anyone who values democratic, blockchain-based risk management.