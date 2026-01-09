## Overview

EduNFT is a blockchain-based education platform that uses Non-Fungible Tokens (NFTs) to manage access to online courses. Each course access is represented as a unique NFT, providing verifiable ownership and transferability of educational content access rights.

## Features

### Core Functionality
- **NFT-Based Course Access**: Each course enrollment is minted as a unique NFT
- **Course Management**: Instructors can create and manage courses with metadata
- **Access Control**: Only NFT holders can access specific course content
- **Transferable Access**: NFTs can be transferred between users
- **Instructor Verification**: Only verified instructors can create courses
- **Course Pricing**: Flexible pricing model for different courses
- **Enrollment Tracking**: Track total enrollments and active students
- **Course Completion**: Mark courses as completed and issue completion certificates

### Smart Contract Features
- Mint course access NFTs
- Transfer NFTs between users
- Burn NFTs (revoke access)
- Create new courses with metadata
- Update course information
- Set course pricing
- Track course statistics
- Verify instructor status
- Check course access permissions

## Technical Architecture

### Data Structures
- **Courses**: Store course metadata (title, instructor, price, capacity)
- **Course Access**: Map NFT ownership to course access
- **Instructor Registry**: Track verified instructors
- **Enrollment Statistics**: Track course metrics

### Security Features
- Owner-only administrative functions
- Instructor verification system
- Access control validation
- Safe transfer mechanisms
- Error handling for all operations

## Usage

### For Platform Administrators
1. Deploy the contract
2. Add verified instructors
3. Monitor platform activity

### For Instructors
1. Get verified by platform admin
2. Create courses with metadata and pricing
3. Manage course capacity and updates

### For Students
1. Purchase course access NFT
2. Access enrolled courses
3. Transfer access to others (if permitted)
4. Complete courses and receive certificates

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks wallet for testing

### Installation
```bash
cd edu-nft
clarinet check
clarinet test
```

### Testing
Run the test suite to verify contract functionality:
```bash
clarinet test
```

## Contract Functions

### Public Functions
- `mint-course-access`: Purchase access to a course
- `transfer-access`: Transfer NFT to another user
- `burn-access`: Revoke course access
- `create-course`: Create a new course (instructors only)
- `update-course-info`: Update course metadata
- `complete-course`: Mark course as completed

### Read-Only Functions
- `get-course-info`: Retrieve course details
- `get-course-access`: Check NFT ownership
- `is-instructor`: Verify instructor status
- `get-total-enrollments`: Get course enrollment count
- `has-access`: Check if user has course access

### Admin Functions
- `add-instructor`: Add verified instructor
- `remove-instructor`: Remove instructor status
- `set-platform-fee`: Update platform fees

## License

MIT License

## Contributing

Contributions are welcome! Please submit pull requests with clear descriptions.

## Support

For issues or questions, please open an issue on the project repository.
