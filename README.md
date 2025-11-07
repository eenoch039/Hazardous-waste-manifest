# Hazardous Waste Manifest Tracking System

A blockchain-based environmental compliance platform built on the Stacks blockchain using Clarity smart contracts. This system tracks hazardous waste from generation through transportation to final disposal, maintaining complete manifest documentation for regulatory compliance.

## Overview

The Hazardous Waste Manifest System provides cradle-to-grave tracking of hazardous materials, ensuring environmental protection and regulatory compliance through immutable blockchain records. The system creates a permanent audit trail of all waste handling activities.

## Features

### Waste Generator Management
- Register waste generators with EPA ID numbers
- Track facility information and authorization status
- Monitor waste generation activities
- Maintain generator compliance records

### Manifest Generation
- Create electronic waste manifests
- Document waste types and quantities
- Record hazardous material classifications
- Track manifest lifecycle status

### Transportation Tracking
- Register authorized waste transporters
- Record pickup and delivery timestamps
- Track GPS coordinates and routes
- Monitor chain of custody

### Disposal Verification
- Register treatment/disposal facilities
- Verify waste receipt and processing
- Document disposal methods
- Confirm regulatory compliance

### Regulatory Compliance
- Complete documentation trail
- EPA manifest requirements
- State and federal compliance
- Automated reporting capabilities

## Getting Started

```bash
git clone https://github.com/eenoch039/Hazardous-waste-manifest.git
cd Hazardous-waste-manifest
npm install
clarinet check
```

## Usage Examples

### Register Waste Generator
```clarity
(contract-call? .waste-manifest-tracker register-generator
    "EPA123456789"
    "Facility Name")
```

### Create Manifest
```clarity
(contract-call? .waste-manifest-tracker create-manifest
    "D001"          ;; waste-code
    u500           ;; quantity
    "Hazardous waste description")
```

### Record Transportation
```clarity
(contract-call? .waste-manifest-tracker record-transport
    u1             ;; manifest-id
    'transporter-principal)
```

### Verify Disposal
```clarity
(contract-call? .waste-manifest-tracker verify-disposal
    u1             ;; manifest-id
    "Incineration")
```

## Security Features

- EPA ID validation
- Authorization checks for all parties
- Immutable manifest records
- Chain of custody verification
- Regulatory compliance enforcement

## Compliance

- EPA RCRA regulations
- State hazardous waste rules
- Manifest documentation requirements
- Reporting obligations
- Environmental protection standards

## Support

For technical support:
- Email: compliance@wastetracker.gov
- Documentation: https://docs.wastetracker.gov

## License

Government Use - Environmental Protection

## Acknowledgments

Built with Clarity on Stacks blockchain for environmental compliance and public safety.
