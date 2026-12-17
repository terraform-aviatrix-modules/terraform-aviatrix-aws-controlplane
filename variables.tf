variable "access_account_name" {
  type        = string
  description = "aviatrix controller access account name"
}

variable "account_email" {
  type        = string
  description = "aviatrix controller access account email"
}

variable "customer_id" {
  type        = string
  description = "aviatrix customer license id"
}

variable "controller_admin_email" {
  type        = string
  description = "aviatrix controller admin email address"
}

variable "controller_admin_password" {
  type        = string
  description = "aviatrix controller admin password"
}

variable "copilot_service_account_password" {
  type     = string
  default  = ""
  nullable = false
}

variable "controller_name" {
  type        = string
  description = "Customized Name for Aviatrix Controller"
  default     = "Aviatrix-Controller"

  validation {
    condition     = can(regex("^[^\\\\/\"\\[\\]:|<>+=;,?*@&~!#$%^()_{}']*$", var.controller_name))
    error_message = "Input string cannot contain the following special characters: `\\` `/` `\"` `[` `]` `:` `|` `<` `>` `+` `=` `;` `,` `?` `*` `@` `&` `~` `!` `#` `$` `%` `^` `(` `)` `_` `{` `}` `'`"
  }
}

variable "controller_ec2_role_name" {
  type        = string
  description = "EC2 role for controller"
  default     = null
}

variable "controller_app_role_name" {
  type        = string
  description = "APP role for controller"
  default     = null
}

variable "controller_app_role_max_session_duration" {
  type        = number
  description = "Maximum session duration (in seconds) for the controller APP role"
  default     = 3600
  nullable    = false

  validation {
    condition     = var.controller_app_role_max_session_duration >= 3600 && var.controller_app_role_max_session_duration <= 43200
    error_message = "controller_app_role_max_session_duration must be between 3600 and 43200 seconds."
  }
}

# terraform-docs-ignore
variable "controller_ami_id" {
  type        = string
  description = "AMI ID for controller. If unset, use official image."
  default     = ""
  nullable    = false
}

# terraform-docs-ignore
variable "copilot_ami_id" {
  type        = string
  description = "AMI ID for copilot. If unset, use official image."
  default     = ""
  nullable    = false
}

variable "controller_use_existing_keypair" {
  type        = bool
  description = "Use an existing key pair for the controller instead of creating one. If null, the submodule default (false) is used."
  default     = null
}

variable "controller_key_pair_name" {
  type        = string
  description = "Name of the controller key pair to create, or of the existing key pair when controller_use_existing_keypair is true. If null, the submodule default (aviatrix_controller_kp) is used."
  default     = null
}

variable "copilot_name" {
  type        = string
  description = "Customized Name for Aviatrix Copilot"
  default     = "Aviatrix-Copilot"
}

variable "copilot_use_existing_keypair" {
  type        = bool
  description = "Use an existing key pair for Copilot instead of creating one. If null, the submodule default (false) is used."
  default     = null
}

variable "copilot_key_pair_name" {
  type        = string
  description = "Name of the Copilot key pair to create, or of the existing key pair when copilot_use_existing_keypair is true. If null, the submodule default (aviatrix_copilot_kp) is used."
  default     = null
}

variable "controller_use_existing_eip" {
  type        = bool
  default     = false
  description = "Flag to indicate whether to use an existing EIP for controller"
}

variable "controller_eip_id" {
  type        = string
  description = "Allocation ID of existing EIP for controller"
  default     = ""
  nullable    = false
}

variable "copilot_use_existing_eip" {
  type        = bool
  default     = false
  description = "Flag to indicate whether to use an existing EIP for copilot"
}

variable "copilot_eip_id" {
  type        = string
  description = "Allocation ID of existing EIP for copilot"
  default     = ""
  nullable    = false
}

variable "controlplane_subnet_cidr" {
  type        = string
  description = "CIDR for controlplane subnet."
  default     = "10.0.0.0/24"
}

variable "controlplane_vpc_cidr" {
  type        = string
  description = "CIDR for controller VPC."
  default     = "10.0.0.0/24"
}


variable "controller_version" {
  type        = string
  description = "Aviatrix Controller version"
  default     = "latest"
}

variable "incoming_ssl_cidrs" {
  type        = list(string)
  description = "Incoming cidrs for security group used by controller"
}

# terraform-docs-ignore
variable "ssh_sg_rule" {
  type        = bool
  description = "Enable/disable SSH security group rule"
  default     = false
  nullable    = false
}

variable "use_existing_vpc" {
  type        = bool
  description = "Flag to indicate whether to use an existing VPC"
  default     = false
}

variable "vpc_id" {
  type        = string
  description = "VPC name, only required when use_existing_vpc is true"
  default     = ""
}

variable "subnet_id" {
  type        = string
  description = "Subnet ID, only required when use_existing_vpc is true."
  default     = ""
}

variable "availability_zone" {
  description = "The Availability zone in which to deploy the controlplane."
  default     = ""
  type        = string
}

variable "controller_instance_type" {
  description = "The instance type used for deploying the controller."
  type        = string
  default     = "t3.large"
}

variable "copilot_instance_type" {
  type        = string
  description = "The instance type used for deploying copilot."
  default     = null
}

variable "controller_root_volume_size" {
  type        = number
  description = "Root volume size (GiB) for the controller. Can be increased in place on an existing deployment; EBS volumes cannot be shrunk."
  default     = null
}

variable "controller_root_volume_type" {
  type        = string
  description = "Root volume type for the controller."
  default     = null
}

variable "copilot_root_volume_size" {
  type        = number
  description = "Root volume size (GiB) for copilot. Can be increased in place on an existing deployment; EBS volumes cannot be shrunk."
  default     = null
}

variable "copilot_root_volume_type" {
  type        = string
  description = "Root volume type for copilot."
  default     = null
}

variable "module_config" {
  type = map(bool)
  default = {
    controller_deployment     = true,
    controller_initialization = true,
    copilot_deployment        = true,
    copilot_initialization    = true,
    iam_roles                 = true,
    account_onboarding        = true,
    sg_management             = true,
  }
}

variable "cloud_type" {
  type        = number
  description = "Aviatrix cloud type of the access account used for account onboarding and CoPilot security group management (1 = AWS Commercial, 256 = AWS GovCloud, 1024 = AWS China)."
  default     = 1
  nullable    = false

  validation {
    condition     = contains([1, 256, 1024], var.cloud_type)
    error_message = "cloud_type must be one of 1 (AWS), 256 (AWS GovCloud), or 1024 (AWS China)."
  }
}

# terraform-docs-ignore
variable "environment" {
  description = "Determines the deployment environment. For internal use only."
  type        = string
  default     = "prod"
  nullable    = false

  validation {
    condition     = contains(["prod", "staging"], var.environment)
    error_message = "The environment must be either 'prod' or 'staging'."
  }
}

# terraform-docs-ignore
variable "registry_auth_token" {
  description = "The token used to authenticate to the controller artifact registry. For internal use only."
  type        = string
  default     = ""
  nullable    = false
}

# terraform-docs-ignore
variable "additional_bootstrap_args" {
  description = "Additional bootstrap arguments. For internal use only."
  type        = map(any)
  default     = {}
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default     = {}
}

variable "name_prefix" {
  description = "Prefix to apply to all resources"
  type        = string
  default     = ""
}

variable "controller_termination_protection" {
  type        = bool
  description = "Enable/disable switch for termination protection"
  default     = null
}

variable "secondary_account_ids" {
  type    = list(string)
  default = []
}

variable "external_controller_account_id" {
  type    = string
  default = ""
}

variable "default_data_volume_size" {
  type        = number
  description = "Size (GiB) of the Copilot data volume. Can be increased in place on an existing deployment; EBS volumes cannot be shrunk."
  default     = null
}

variable "controller_root_volume_kms_key_id" {
  type        = string
  description = "KMS key (ID, ARN or alias) used to encrypt the root volume of the controller. When not set, the AWS default EBS key is used. The identity running Terraform needs access to this key. See docs/CUSTOMER-MANAGED-KEYS.md."
  default     = null
}

variable "copilot_root_volume_kms_key_id" {
  type        = string
  description = "KMS key (ID, ARN or alias) used to encrypt the root volume of Copilot. When not set, the AWS default EBS key is used. The identity running Terraform needs access to this key. See docs/CUSTOMER-MANAGED-KEYS.md."
  default     = null
}

variable "copilot_default_data_volume_kms_key_id" {
  type        = string
  description = "KMS key (ID, ARN or alias) used to encrypt the default data volume of Copilot. When not set, the AWS default EBS key is used. The identity running Terraform needs access to this key. See docs/CUSTOMER-MANAGED-KEYS.md."
  default     = null
}

variable "gateway_kms_key_arns" {
  type        = list(string)
  description = "ARNs of the KMS keys used to encrypt gateway volumes (customer_managed_keys on gateways deployed by this controller). When set, a scoped KMS policy is added to the Aviatrix APP role created by this module. Not applied to a role you bring yourself. See docs/CUSTOMER-MANAGED-KEYS.md."
  default     = []
  nullable    = false
}
