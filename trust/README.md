# ChainOfTrust

> Building trust on the blockchain - A decentralized reputation system on Stacks

ChainOfTrust is an on-chain reputation platform that enables users to build verifiable, immutable reputation scores through peer reviews. All reviews are permanently stored on the Bitcoin blockchain via Stacks, creating a trustworthy and transparent reputation system.

##  Features

- **Immutable Reviews**: All reviews are permanently stored on-chain and cannot be deleted or modified
- **Multi-Category Reviews**: Rate users across different categories (Service, Trade, Collaboration, General)
- **Anti-Spam Protection**: Users can only review another user once per category
- **Transparent Scoring**: Reputation scores are calculated on-chain and verifiable by anyone
- **Bitcoin Security**: Leverages Bitcoin's security through Stacks blockchain
- **No Self-Reviews**: Built-in prevention of users reviewing themselves

##  How It Works

### Review System
Users can submit reviews for other users with:
- **Rating**: 1-5 stars
- **Category**: Service, Trade, Collaboration, or General
- **Comment**: Up to 500 characters of feedback
- **Timestamp**: Automatically recorded block height

### Reputation Scoring
Each user's reputation is calculated based on:
- **Average Rating**: Mean of all ratings received (0-500, representing 0.00-5.00 stars)
- **Reputation Score**: 0-1000 score combining rating quality and quantity
- **Category Breakdown**: Number of reviews in each category

##  Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Basic understanding of Clarity smart contracts
- Stacks wallet for testing

### Installation

1. Clone the repository:
```bash
git clone https://github.com/mandystella/ChainOfTrust.git
cd chain-of-trust
```

2. Initialize Clarinet (if not already done):
```bash
clarinet integrate
```

3. Check the contract:
```bash
clarinet check
```

4. Run tests:
```bash
clarinet test
```

##  Usage

### Submit a Review
```clarity
(contract-call? .chain-of-trust submit-review 
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM  ;; reviewee address
    u5                                          ;; rating (1-5)
    u1                                          ;; category (1=Service, 2=Trade, 3=Collaboration, 4=General)
    u"Great experience! Highly recommend."      ;; comment
)
```

### Get User Reputation
```clarity
;; Get detailed reputation data
(contract-call? .chain-of-trust get-user-reputation 
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
)

;; Get average rating (returns rating * 100, e.g., 450 = 4.50 stars)
(contract-call? .chain-of-trust get-average-rating 
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
)

;; Get reputation score (0-1000)
(contract-call? .chain-of-trust get-reputation-score 
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
)
```

### Check Review History
```clarity
;; Get a specific review by ID
(contract-call? .chain-of-trust get-review u1)

;; Check if user A has reviewed user B in a category
(contract-call? .chain-of-trust has-reviewed 
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM  ;; reviewer
    'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG  ;; reviewee
    u1                                          ;; category
)
```

##  Smart Contract Structure

### Constants
- **Review Categories**: Service (1), Trade (2), Collaboration (3), General (4)
- **Rating Range**: 1-5 stars
- **Error Codes**: Unauthorized, Invalid Rating, Self Review, Already Reviewed, etc.

### Data Maps
- `reviews`: Stores individual review details
- `user-review-tracker`: Prevents duplicate reviews per category
- `user-reputation`: Aggregated reputation data for each user

### Key Functions

#### Public Functions
- `submit-review`: Submit a new review for another user
  
#### Read-Only Functions
- `get-review`: Retrieve a specific review by ID
- `get-user-reputation`: Get aggregated reputation data
- `get-average-rating`: Calculate user's average rating
- `get-reputation-score`: Calculate overall reputation score
- `has-reviewed`: Check if a review exists
- `get-total-reviews`: Get total number of reviews in the system

##  Use Cases

1. **Freelance Marketplaces**: Rate service providers and clients
2. **P2P Trading**: Build trust in decentralized marketplaces
3. **DAO Collaboration**: Track contributor reliability
4. **Community Management**: Identify trusted community members
5. **Professional Networking**: Build verifiable professional reputation

##  Security Features

- **Anti-Spam**: One review per user per category
- **No Self-Reviews**: Users cannot review themselves
- **Immutable Records**: Reviews cannot be deleted or modified
- **Input Validation**: Rating and category validation on-chain
- **Rate Limiting**: Enforced through one-review-per-category rule

##  Future Enhancements

- [ ] Review disputes and mediation system
- [ ] Reputation NFT badges for milestones
- [ ] Time-weighted reputation (recent reviews count more)
- [ ] Category-specific reputation scores
- [ ] Review endorsements (helpful/not helpful votes)
- [ ] Integration with other Stacks dApps
- [ ] Web interface for easy interaction
- [ ] Reputation-based access control for other contracts