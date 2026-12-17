# terraform-aviatrix-aws-controlplane

### Description
This module deploys the Aviatrix control plane, or individual parts thereof.

### Quick Start with CloudShell
For users who want to deploy quickly without managing Terraform state or complex configurations, we provide a simplified CloudShell deployment script that wraps this module. This option is perfect for getting started quickly or for one-time deployments.

👉 **[CloudShell Deployment Guide](./cloudshell/README.md)**

### Common issues
If you run into any issues, please check the [Common Issues Page](./docs/COMMON-ISSUES.md), to help you with troubleshooting.

### Customer managed KMS keys
To encrypt the control plane volumes, or the gateway volumes, with your own KMS keys, see the [Customer Managed Keys guide](./docs/CUSTOMER-MANAGED-KEYS.md). It covers which keys go where, and the permissions the controller needs for gateways.

### Compatibility
Module version | Terraform version
:--- | :---
v1.2.0 | >= 1.3.0