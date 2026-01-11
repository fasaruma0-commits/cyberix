## Overview

Cyberix is a blockchain-based system for managing and verifying cybersecurity training credits and audit certifications. The platform enables organizations and individuals to earn, verify, and transfer tokenized cybersecurity credentials on the Stacks blockchain.

## Features

### Core Functionality
- **Training Credit Management**: Issue and track cybersecurity training credits
- **Audit Verification**: Verify and certify security audit completions
- **Credit Transfer**: Transfer credits between users
- **Certification Tracking**: Maintain immutable records of certifications
- **Expiration Management**: Handle time-based credit expiration
- **Authority Management**: Control who can issue credits and audits

### Key Components
- **Training Credits**: Tokenized representation of completed cybersecurity training
- **Audit Certifications**: Verified completion of security audits
- **User Profiles**: Track individual cybersecurity credentials
- **Authority System**: Manage trusted issuers and verifiers
- **Expiration System**: Time-based validity for certifications

## Smart Contract Architecture

The system consists of a single main contract (`cyberix.clar`) that handles:

1. **Credit Issuance**: Authorized entities can issue training credits
2. **Audit Certification**: Verify and record security audit completions
3. **Credit Verification**: Check validity and authenticity of credits
4. **Transfer Management**: Enable secure transfer of credits
5. **Authority Management**: Maintain list of trusted issuers

## Data Structures

### Training Credit
- Credit ID (unique identifier)
- Owner (principal)
- Training Type (string)
- Issue Date (uint)
- Expiration Date (uint)
- Issuer (principal)
- Credits Earned (uint)

### Audit Certification
- Audit ID (unique identifier)
- Auditor (principal)
- Target System (string)
- Completion Date (uint)
- Certification Level (string)
- Issuing Authority (principal)

## Usage Examples

### Issue Training Credits
```clarity
(contract-call? .cyberix issue-training-credit u123 "Network Security Fundamentals" u30 u100)
```

### Verify Audit Completion
```clarity
(contract-call? .cyberix complete-audit u456 "Web Application Security" "Advanced")
```

### Transfer Credits
```clarity
(contract-call? .cyberix transfer-credits u123 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Basic understanding of Clarity smart contracts

### Installation
1. Clone the repository
2. Navigate to project directory: `cd cyberix`
3. Install dependencies: `npm install`
4. Check contracts: `clarinet check`
5. Run tests: `clarinet test`

### Development
- Contracts are located in `/contracts`
- Tests are in `/tests`
- Configuration in `Clarinet.toml`

## Testing

The project includes comprehensive tests for:
- Credit issuance and verification
- Audit certification processes
- Transfer mechanisms
- Authority management
- Edge cases and error handling

Run tests with:
```bash
clarinet test
```

## Security Considerations

- Only authorized principals can issue credits and certifications
- All transactions are recorded immutably on the blockchain
- Credit expiration is enforced automatically
- Transfer validation prevents unauthorized movements
- Authority management requires multi-sig for changes

## Contributing

1. Fork the repository
2. Create feature branch
3. Make changes and add tests
4. Ensure all tests pass
5. Submit pull request

## License

This project is licensed under the MIT License.

## Support

For questions and support, please open an issue in the repository.