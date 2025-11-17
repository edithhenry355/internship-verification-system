
A decentralized blockchain solution for managing and verifying internship completion records and performance evaluations on the Stacks blockchain using Clarity smart contracts.

## Overview

This system provides a trustless, transparent platform where companies can register internship programs, record intern participation, track performance metrics, and issue verifiable completion certificates. All records are immutably stored on-chain, ensuring authenticity and preventing credential fraud.

## Key Features

### Organization Management
- Companies register as verified organizations with on-chain profiles
- Organization administrators can manage multiple internship programs
- Status tracking for active and inactive organizations

### Internship Program Registration
- Create detailed program specifications with duration, requirements, and compensation
- Set capacity limits and enrollment periods
- Define evaluation criteria and skill requirements
- Track program status and participant counts

### Intern Enrollment & Tracking
- Interns apply to programs with their profile information
- Organizations approve or reject applications
- Real-time tracking of active internships
- Automatic status updates based on duration

### Performance Evaluation System
- Multi-dimensional rating system (technical skills, communication, teamwork, initiative)
- Organizations submit detailed performance reviews
- Calculate weighted performance scores
- Store evaluation comments and feedback on-chain

### Completion Verification
- Automated certificate issuance upon successful completion
- Verification includes completion date, duration, and performance metrics
- Query interface for employers to verify credentials
- Tamper-proof certificate records

### Dispute Resolution
- Interns can raise disputes against evaluations or certificates
- Resolution process with timestamp tracking
- Maintains dispute history for transparency

## Smart Contract Architecture

The system consists of a single comprehensive contract (`internship-verifier.clar`) that manages:

- Organization registry and validation
- Program creation and management
- Application and enrollment workflow
- Performance tracking and evaluation
- Certificate generation and verification
- Dispute handling

## Data Structures

### Organizations
Stores company profiles with verification status, administrator details, and active program tracking.

### Internship Programs
Contains program specifications including title, description, duration, compensation, required skills, and capacity limits.

### Enrollments
Tracks individual internship participations with status, timestamps, and performance data.

### Certificates
Immutable completion records with performance scores and verification metadata.

### Disputes
Records of contested evaluations with resolution tracking.

## Use Cases

1. **For Organizations**: Streamline internship management, maintain verifiable records, build reputation through transparent evaluations
2. **For Interns**: Earn blockchain-verified credentials, build immutable professional history, ensure fair evaluation process
3. **For Employers**: Quickly verify candidate internship claims, access authentic performance data, make informed hiring decisions

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Contract Size**: 200+ lines
- **Data Storage**: On-chain maps and variables
- **Access Control**: Role-based permissions (organization admin, contract owner)

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Basic understanding of Clarity and Stacks blockchain

### Installation

```bash
# Clone or navigate to project
# Internship Verification System

A blockchain-based platform that allows companies to record, verify, and manage authentic internship experience records on the Stacks blockchain. This system provides transparent, tamper-proof credentials that candidates can share with potential employers.

## Overview

This smart contract establishes a decentralized registry where organizations can issue verifiable internship completion records. Each record contains detailed information about the internship experience, including duration, role, performance metrics, and skill assessments. The system ensures data integrity while giving candidates portable, blockchain-verified work experience credentials.

## Core Features

### Company Registration
- Organizations register with verified wallet addresses
- Company profiles include name, industry, and verification status
- Only registered companies can issue internship records

### Internship Record Creation
- Companies create detailed internship completion records
- Records include start/end dates, position title, department
- Performance ratings and skill assessments stored on-chain
- Each record receives a unique identifier for easy verification

### Verification & Queries
- Anyone can verify the authenticity of an internship record
- Candidates can retrieve all their verified experiences
- Companies can view records they've issued
- Public verification prevents credential fraud

### Record Management
- Companies can update record details if needed
- Records can be marked as disputed or revoked
- Immutable audit trail maintains transparency
- Access controls prevent unauthorized modifications

## Technical Architecture

### Data Structures

**Company Profile**
- Principal address (unique identifier)
- Company name and industry sector
- Registration timestamp
- Verification status flag

**Internship Record**
- Unique record ID
- Intern principal address
- Company principal address
- Position title and department
- Start and end dates (block heights)
- Duration in weeks
- Performance rating (1-10 scale)
- Skills acquired (encoded list)
- Additional metadata
- Issue timestamp

### Security Model

- Role-based access control for record operations
- Companies can only modify their own records
- Interns cannot alter their own records
- Public read access for verification purposes
- Protection against duplicate registrations

## Usage Guide

### For Companies

1. Register your organization on the platform
2. Submit internship records upon program completion
3. Include comprehensive details about the experience
4. Records become permanently verifiable on-chain

### For Candidates

1. Receive notification when a record is created
2. Access your complete internship history
3. Share record IDs with prospective employers
4. Employers can instantly verify authenticity

### For Verifiers

1. Request record details using the unique ID
2. Confirm the issuing company's identity
3. Review all recorded details and dates
4. Trust the immutable blockchain record

## Smart Contract Functions

### Registration Functions
- `register-company`: Register as a verified organization
- `get-company-info`: Retrieve company profile data

### Record Management Functions
- `create-internship-record`: Issue a new internship record
- `update-record-details`: Modify existing record information
- `mark-record-disputed`: Flag a record as contested

### Query Functions
- `get-internship-record`: Retrieve specific record details
- `get-intern-record-count`: Count records for an intern
- `get-company-record-count`: Count records issued by company
- `verify-record-authenticity`: Confirm record validity

## Benefits

**For Companies**
- Streamlined reference verification process
- Reduced administrative overhead
- Enhanced employer brand through transparency
- Permanent record of talent development

**For Candidates**
- Portable, verifiable work experience
- Protection against credential fraud
- Permanent career history record
- Easy sharing with potential employers

**For Hiring Organizations**
- Instant verification of candidate claims
- Detailed performance and skills data
- Reduced background check costs
- Higher confidence in hiring decisions

## Development Setup

```bash
# Check contract syntax
clarinet check

# Run test suite
clarinet test

# Deploy to local devnet
clarinet integrate
```

## Future Enhancements

- Multi-signature approval for high-value records
- NFT certificates for completed internships
- Integration with professional networks
- Skill taxonomy standardization
- Performance benchmarking across industries
- Anonymous statistical aggregation for research

## License

This project is provided as-is for educational and commercial use.

# Install dependencies
npm install

# Check contract syntax
clarinet check

# Run tests
npm test
```

## Usage Examples

### Register an Organization
Organizations must first register to create internship programs.

### Create Internship Program
Define program details, duration, and requirements.

### Intern Application
Interns apply with their information and qualifications.

### Performance Evaluation
Organizations submit ratings and feedback during or after the internship.

### Issue Certificate
Upon successful completion, organizations issue verifiable certificates.

### Verify Credentials
Anyone can query and verify internship completion and performance.

## Security Considerations

- Only registered organizations can create programs and issue certificates
- Interns cannot modify their own performance records
- All state transitions are validated and atomic
- Certificate data is immutable once issued
- Dispute mechanism provides accountability

## Future Enhancements

- Integration with professional networks
- Multi-signature approvals for certificates
- Skill-based matching algorithms
- Reputation scoring for organizations
- NFT-based certificate visualization

## License

MIT License - feel free to use and modify for your needs.

## Contributing

Contributions are welcome. Please ensure all contracts pass `clarinet check` before submitting.

## Contact

For questions or support, please open an issue in the repository.
