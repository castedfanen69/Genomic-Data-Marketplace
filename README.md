# 🧬 Genome - Genomic Data Marketplace

> **Secure platform for individuals to monetize their genomic data while maintaining privacy and control**

## 🎯 Overview

Genome is a decentralized marketplace built on Stacks that enables individuals to securely sell access to their genomic data for research purposes. The smart contract ensures data owners maintain full control over their genetic information while enabling researchers to access valuable datasets for scientific advancement.

## ✨ Features

- 👤 **User Registration**: Secure user profiles with reputation tracking
- 📊 **Data Listing**: List genomic data with custom pricing and categories  
- 💰 **Secure Purchases**: Time-based access with automatic revenue sharing
- 🔐 **Permission Control**: Grant/revoke direct access permissions
- 📈 **Analytics**: Track earnings, access counts, and marketplace statistics
- 💸 **Fee Management**: Configurable marketplace fees with owner controls

## 🚀 Quick Start

### Prerequisites
- [Clarinet](https://docs.hiro.so/stacks/clarinet) installed
- STX tokens for transactions

### Installation

```bash
git clone <repository-url>
cd Genomic-Data-Marketplace
clarinet check
```

## 📖 Usage Guide

### 1. Register as a User 👋
```clarity
(contract-call? .Genome register-user)
```

### 2. List Your Genomic Data 📋
```clarity
(contract-call? .Genome list-genomic-data 
    "Whole Genome Sequencing" 
    "Complete genomic data from 30x coverage sequencing"
    "abc123def456..." 
    u1000000 
    "WGS")
```

### 3. Purchase Data Access 🛒
```clarity
(contract-call? .Genome purchase-data-access 
    u1 
    u144 
    "Cancer research study on genetic markers")
```

### 4. Grant Direct Permissions 🔑
```clarity
(contract-call? .Genome grant-direct-permission 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

## 📚 Core Functions

### Public Functions

| Function | Description | Parameters |
|----------|-------------|------------|
| `register-user` | Register as marketplace user | None |
| `list-genomic-data` | List data for sale | title, description, hash, price, category |
| `purchase-data-access` | Buy time-limited access | data-id, duration, research-purpose |
| `grant-direct-permission` | Allow specific user access | accessor-principal |
| `revoke-direct-permission` | Remove user access | accessor-principal |
| `deactivate-data-listing` | Temporarily hide listing | data-id |
| `reactivate-data-listing` | Restore hidden listing | data-id |
| `update-data-price` | Change listing price | data-id, new-price |
| `extend-access` | Extend purchased access | access-id, additional-blocks |

### Read-Only Functions

| Function | Description | Returns |
|----------|-------------|---------|
| `get-user-info` | User profile data | Registration info, earnings, reputation |
| `get-data-info` | Genomic data details | Title, price, owner, activity status |
| `get-access-info` | Purchase details | Buyer, expiry, research purpose |
| `has-valid-access` | Check access rights | Boolean access status |
| `get-contract-stats` | Marketplace metrics | Total listings, users, fees |
| `calculate-total-cost` | Pricing breakdown | Total cost, fees, owner payment |
| `is-data-owner` | Ownership verification | Boolean ownership status |
| `get-contract-balance` | Platform STX balance | Contract balance in microSTX |
| `is-user-registered` | Registration status | Boolean registration status |
| `get-access-expiry` | Access expiration time | Block height when access expires |

## 💡 Key Concepts

### 🔒 Access Control
- **Owner Access**: Data owners have permanent access to their own data
- **Direct Permissions**: Owners can grant specific users permanent access
- **Purchased Access**: Time-limited access through marketplace purchases
- **Expiry System**: Automatic access revocation after specified duration

### 💰 Economics
- **Marketplace Fee**: Configurable percentage (max 20%) taken from each sale
- **Revenue Sharing**: Automatic distribution between owner and platform
- **Reputation System**: Users build reputation through successful transactions
- **Flexible Pricing**: Owners set their own data prices

### 📊 Data Management
- **Categories**: Organize data by type (WGS, Exome, SNP arrays, etc.)
- **Hashing**: Secure data integrity verification
- **Metadata**: Rich descriptions and research context
- **Activity Control**: Enable/disable listings as needed

## 🛡️ Security Features

- ✅ Owner-only controls for sensitive operations
- ✅ Self-purchase prevention
- ✅ Automatic fee calculation and distribution  
- ✅ Time-based access expiration
- ✅ Input validation and error handling
- ✅ Permission verification before data access

## 🧪 Testing

Run the test suite:
```bash
npm install
npm test
```

Check contract syntax:
```bash
clarinet check
```

## 📊 Contract Statistics

The contract tracks comprehensive marketplace metrics:
- Total data listings and purchases
- User registrations and earnings
- Platform fees and balances
- Current block height for time-based features

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Add tests for new functionality
4. Ensure `clarinet check` passes
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License.

---

**Built with ❤️ for advancing genomic research while respecting individual privacy rights**
