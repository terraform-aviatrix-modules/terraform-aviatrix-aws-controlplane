<!-- BEGIN_TF_DOCS -->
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

### Usage Example
```hcl
module "control_plane" {
  source  = "terraform-aviatrix-modules/aws-controlplane/aviatrix"
  version = "1.1.1"

  controller_name           = "my_controller"
  incoming_ssl_cidrs        = ["1.2.3.4"]
  controller_admin_email    = "admin@domain.com"
  controller_admin_password = "mysecretpassword"
  account_email             = "admin@domain.com"
  access_account_name       = "AWS"
  customer_id               = "xxxxxxx-abu-xxxxxxxxx"
}

output "controlplane_data" {
  value = module.control_plane
}
```
## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_access_account_name"></a> [access\_account\_name](#input\_access\_account\_name) | aviatrix controller access account name | `string` | n/a | yes |
| <a name="input_account_email"></a> [account\_email](#input\_account\_email) | aviatrix controller access account email | `string` | n/a | yes |
| <a name="input_availability_zone"></a> [availability\_zone](#input\_availability\_zone) | The Availability zone in which to deploy the controlplane. | `string` | `""` | no |
| <a name="input_cloud_type"></a> [cloud\_type](#input\_cloud\_type) | Aviatrix cloud type of the access account used for account onboarding and CoPilot security group management (1 = AWS Commercial, 256 = AWS GovCloud, 1024 = AWS China). | `number` | `1` | no |
| <a name="input_controller_admin_email"></a> [controller\_admin\_email](#input\_controller\_admin\_email) | aviatrix controller admin email address | `string` | n/a | yes |
| <a name="input_controller_admin_password"></a> [controller\_admin\_password](#input\_controller\_admin\_password) | aviatrix controller admin password | `string` | n/a | yes |
| <a name="input_controller_app_role_max_session_duration"></a> [controller\_app\_role\_max\_session\_duration](#input\_controller\_app\_role\_max\_session\_duration) | Maximum session duration (in seconds) for the controller APP role | `number` | `3600` | no |
| <a name="input_controller_app_role_name"></a> [controller\_app\_role\_name](#input\_controller\_app\_role\_name) | APP role for controller | `string` | `null` | no |
| <a name="input_controller_ec2_role_name"></a> [controller\_ec2\_role\_name](#input\_controller\_ec2\_role\_name) | EC2 role for controller | `string` | `null` | no |
| <a name="input_controller_eip_id"></a> [controller\_eip\_id](#input\_controller\_eip\_id) | Allocation ID of existing EIP for controller | `string` | `""` | no |
| <a name="input_controller_instance_type"></a> [controller\_instance\_type](#input\_controller\_instance\_type) | The instance type used for deploying the controller. | `string` | `"t3.large"` | no |
| <a name="input_controller_key_pair_name"></a> [controller\_key\_pair\_name](#input\_controller\_key\_pair\_name) | Name of the controller key pair to create, or of the existing key pair when controller\_use\_existing\_keypair is true. If null, the submodule default (aviatrix\_controller\_kp) is used. | `string` | `null` | no |
| <a name="input_controller_name"></a> [controller\_name](#input\_controller\_name) | Customized Name for Aviatrix Controller | `string` | `"Aviatrix-Controller"` | no |
| <a name="input_controller_root_volume_kms_key_id"></a> [controller\_root\_volume\_kms\_key\_id](#input\_controller\_root\_volume\_kms\_key\_id) | KMS key (ID, ARN or alias) used to encrypt the root volume of the controller. When not set, the AWS default EBS key is used. The identity running Terraform needs access to this key. See docs/CUSTOMER-MANAGED-KEYS.md. | `string` | `null` | no |
| <a name="input_controller_root_volume_size"></a> [controller\_root\_volume\_size](#input\_controller\_root\_volume\_size) | Root volume size (GiB) for the controller. Can be increased in place on an existing deployment; EBS volumes cannot be shrunk. | `number` | `null` | no |
| <a name="input_controller_root_volume_type"></a> [controller\_root\_volume\_type](#input\_controller\_root\_volume\_type) | Root volume type for the controller. | `string` | `null` | no |
| <a name="input_controller_termination_protection"></a> [controller\_termination\_protection](#input\_controller\_termination\_protection) | Enable/disable switch for termination protection | `bool` | `null` | no |
| <a name="input_controller_use_existing_eip"></a> [controller\_use\_existing\_eip](#input\_controller\_use\_existing\_eip) | Flag to indicate whether to use an existing EIP for controller | `bool` | `false` | no |
| <a name="input_controller_use_existing_keypair"></a> [controller\_use\_existing\_keypair](#input\_controller\_use\_existing\_keypair) | Use an existing key pair for the controller instead of creating one. If null, the submodule default (false) is used. | `bool` | `null` | no |
| <a name="input_controller_version"></a> [controller\_version](#input\_controller\_version) | Aviatrix Controller version | `string` | `"latest"` | no |
| <a name="input_controlplane_subnet_cidr"></a> [controlplane\_subnet\_cidr](#input\_controlplane\_subnet\_cidr) | CIDR for controlplane subnet. | `string` | `"10.0.0.0/24"` | no |
| <a name="input_controlplane_vpc_cidr"></a> [controlplane\_vpc\_cidr](#input\_controlplane\_vpc\_cidr) | CIDR for controller VPC. | `string` | `"10.0.0.0/24"` | no |
| <a name="input_copilot_default_data_volume_kms_key_id"></a> [copilot\_default\_data\_volume\_kms\_key\_id](#input\_copilot\_default\_data\_volume\_kms\_key\_id) | KMS key (ID, ARN or alias) used to encrypt the default data volume of Copilot. When not set, the AWS default EBS key is used. The identity running Terraform needs access to this key. See docs/CUSTOMER-MANAGED-KEYS.md. | `string` | `null` | no |
| <a name="input_copilot_eip_id"></a> [copilot\_eip\_id](#input\_copilot\_eip\_id) | Allocation ID of existing EIP for copilot | `string` | `""` | no |
| <a name="input_copilot_instance_type"></a> [copilot\_instance\_type](#input\_copilot\_instance\_type) | The instance type used for deploying copilot. | `string` | `null` | no |
| <a name="input_copilot_key_pair_name"></a> [copilot\_key\_pair\_name](#input\_copilot\_key\_pair\_name) | Name of the Copilot key pair to create, or of the existing key pair when copilot\_use\_existing\_keypair is true. If null, the submodule default (aviatrix\_copilot\_kp) is used. | `string` | `null` | no |
| <a name="input_copilot_name"></a> [copilot\_name](#input\_copilot\_name) | Customized Name for Aviatrix Copilot | `string` | `"Aviatrix-Copilot"` | no |
| <a name="input_copilot_root_volume_kms_key_id"></a> [copilot\_root\_volume\_kms\_key\_id](#input\_copilot\_root\_volume\_kms\_key\_id) | KMS key (ID, ARN or alias) used to encrypt the root volume of Copilot. When not set, the AWS default EBS key is used. The identity running Terraform needs access to this key. See docs/CUSTOMER-MANAGED-KEYS.md. | `string` | `null` | no |
| <a name="input_copilot_root_volume_size"></a> [copilot\_root\_volume\_size](#input\_copilot\_root\_volume\_size) | Root volume size (GiB) for copilot. Can be increased in place on an existing deployment; EBS volumes cannot be shrunk. | `number` | `null` | no |
| <a name="input_copilot_root_volume_type"></a> [copilot\_root\_volume\_type](#input\_copilot\_root\_volume\_type) | Root volume type for copilot. | `string` | `null` | no |
| <a name="input_copilot_service_account_password"></a> [copilot\_service\_account\_password](#input\_copilot\_service\_account\_password) | n/a | `string` | `""` | no |
| <a name="input_copilot_use_existing_eip"></a> [copilot\_use\_existing\_eip](#input\_copilot\_use\_existing\_eip) | Flag to indicate whether to use an existing EIP for copilot | `bool` | `false` | no |
| <a name="input_copilot_use_existing_keypair"></a> [copilot\_use\_existing\_keypair](#input\_copilot\_use\_existing\_keypair) | Use an existing key pair for Copilot instead of creating one. If null, the submodule default (false) is used. | `bool` | `null` | no |
| <a name="input_customer_id"></a> [customer\_id](#input\_customer\_id) | aviatrix customer license id | `string` | n/a | yes |
| <a name="input_default_data_volume_size"></a> [default\_data\_volume\_size](#input\_default\_data\_volume\_size) | Size (GiB) of the Copilot data volume. Can be increased in place on an existing deployment; EBS volumes cannot be shrunk. | `number` | `null` | no |
| <a name="input_external_controller_account_id"></a> [external\_controller\_account\_id](#input\_external\_controller\_account\_id) | n/a | `string` | `""` | no |
| <a name="input_gateway_kms_key_arns"></a> [gateway\_kms\_key\_arns](#input\_gateway\_kms\_key\_arns) | ARNs of the KMS keys used to encrypt gateway volumes (customer\_managed\_keys on gateways deployed by this controller). When set, a scoped KMS policy is added to the Aviatrix APP role created by this module. Not applied to a role you bring yourself. See docs/CUSTOMER-MANAGED-KEYS.md. | `list(string)` | `[]` | no |
| <a name="input_incoming_ssl_cidrs"></a> [incoming\_ssl\_cidrs](#input\_incoming\_ssl\_cidrs) | Incoming cidrs for security group used by controller | `list(string)` | n/a | yes |
| <a name="input_module_config"></a> [module\_config](#input\_module\_config) | n/a | `map(bool)` | <pre>{<br/>  "account_onboarding": true,<br/>  "controller_deployment": true,<br/>  "controller_initialization": true,<br/>  "copilot_deployment": true,<br/>  "copilot_initialization": true,<br/>  "iam_roles": true,<br/>  "sg_management": true<br/>}</pre> | no |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | Prefix to apply to all resources | `string` | `""` | no |
| <a name="input_secondary_account_ids"></a> [secondary\_account\_ids](#input\_secondary\_account\_ids) | n/a | `list(string)` | `[]` | no |
| <a name="input_subnet_id"></a> [subnet\_id](#input\_subnet\_id) | Subnet ID, only required when use\_existing\_vpc is true. | `string` | `""` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags to apply to all resources | `map(string)` | `{}` | no |
| <a name="input_use_existing_vpc"></a> [use\_existing\_vpc](#input\_use\_existing\_vpc) | Flag to indicate whether to use an existing VPC | `bool` | `false` | no |
| <a name="input_vpc_id"></a> [vpc\_id](#input\_vpc\_id) | VPC name, only required when use\_existing\_vpc is true | `string` | `""` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_controller_ami_id"></a> [controller\_ami\_id](#output\_controller\_ami\_id) | n/a |
| <a name="output_controller_image_family"></a> [controller\_image\_family](#output\_controller\_image\_family) | n/a |
| <a name="output_controller_instance_id"></a> [controller\_instance\_id](#output\_controller\_instance\_id) | n/a |
| <a name="output_controller_name"></a> [controller\_name](#output\_controller\_name) | n/a |
| <a name="output_controller_private_ip"></a> [controller\_private\_ip](#output\_controller\_private\_ip) | n/a |
| <a name="output_controller_public_ip"></a> [controller\_public\_ip](#output\_controller\_public\_ip) | n/a |
| <a name="output_controller_security_group_id"></a> [controller\_security\_group\_id](#output\_controller\_security\_group\_id) | n/a |
| <a name="output_controller_subnet_id"></a> [controller\_subnet\_id](#output\_controller\_subnet\_id) | n/a |
| <a name="output_controller_vpc_id"></a> [controller\_vpc\_id](#output\_controller\_vpc\_id) | n/a |
| <a name="output_copilot_instance_id"></a> [copilot\_instance\_id](#output\_copilot\_instance\_id) | n/a |
| <a name="output_copilot_private_ip"></a> [copilot\_private\_ip](#output\_copilot\_private\_ip) | n/a |
| <a name="output_copilot_public_ip"></a> [copilot\_public\_ip](#output\_copilot\_public\_ip) | n/a |
| <a name="output_copilot_security_group_id"></a> [copilot\_security\_group\_id](#output\_copilot\_security\_group\_id) | n/a |
| <a name="output_copilot_vpc_id"></a> [copilot\_vpc\_id](#output\_copilot\_vpc\_id) | n/a |

<!-- END_TF_DOCS -->
