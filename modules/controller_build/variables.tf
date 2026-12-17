variable "availability_zone" {
  type        = string
  description = "Availability zone"
  default     = ""
  nullable    = false
}

variable "vpc_cidr" {
  type        = string
  description = "VPC in which you want launch Aviatrix controller"
  default     = "10.0.0.0/16"
  nullable    = false
}

variable "subnet_cidr" {
  type        = string
  description = "Subnet in which you want launch Aviatrix controller"
  default     = "10.0.1.0/24"
  nullable    = false
}

variable "use_existing_vpc" {
  type        = bool
  description = "Flag to indicate whether to use an existing VPC"
  default     = false
  nullable    = false
}

variable "vpc_id" {
  type        = string
  description = "VPC ID, required when use_existing_vpc is true"
  default     = ""
  nullable    = false
}

variable "subnet_id" {
  type        = string
  description = "Subnet ID, only required when use_existing_vpc is true"
  default     = ""
  nullable    = false
}

variable "use_existing_keypair" {
  type        = bool
  default     = false
  description = "Use an existing key pair instead of creating one"
  nullable    = false
}

variable "key_pair_name" {
  type        = string
  description = "Name of the key pair to create, or of the existing key pair when use_existing_keypair is true"
  default     = "aviatrix_controller_kp"
  nullable    = false
}

variable "use_existing_eip" {
  type        = bool
  default     = false
  description = "Flag to indicate whether to use an existing EIP"
  nullable    = false
}

variable "eip_id" {
  type        = string
  description = "Allocation ID of existing EIP"
  default     = ""
  nullable    = false
}

variable "ec2_role_name" {
  type        = string
  description = "EC2 role for controller"
  default     = ""
  nullable    = false
}

variable "tags" {
  type        = map(string)
  description = "Map of common tags which should be used for module resources"
  default     = {}
  nullable    = false
}

variable "termination_protection" {
  type        = bool
  description = "Enable/disable switch for termination protection"
  default     = true
  nullable    = false
}

variable "incoming_ssl_cidrs" {
  type        = list(string)
  description = "Incoming cidr for security group used by controller"
}

# terraform-docs-ignore
variable "ssh_sg_rule" {
  type        = bool
  description = "Enable/disable switch for SSH security group rule"
  default     = false
  nullable    = false
}

variable "root_volume_size" {
  type        = number
  description = "Root volume disk size for controller. Minimum 100 GiB."
  default     = 100
  nullable    = false

  validation {
    condition     = var.root_volume_size >= 100
    error_message = "The minimum root volume size is 100G."
  }
}

variable "root_volume_type" {
  type        = string
  description = "Root volume type for controller"
  default     = "gp3"
  nullable    = false
}

variable "instance_type" {
  type        = string
  description = "Controller instance size"
  default     = "t3.xlarge"
  nullable    = false
}

variable "name_prefix" {
  type        = string
  description = "Additional name prefix for your environment resources"
  default     = ""
  nullable    = false
}

variable "ami_id" {
  type        = string
  description = "AMI ID for controller. If unset, use official image."
  default     = ""
  nullable    = false
}

variable "user_data" {
  type        = string
  description = "User data for starting the controller"
  default     = ""
  nullable    = false
}

variable "controller_name" {
  type        = string
  description = "Name of controller that will be launched. If not set, default name will be used."
  default     = ""
  nullable    = false
}

variable "controller_version" {
  type        = string
  description = "Aviatrix Controller version"
  default     = "latest"
}

variable "root_volume_encrypted" {
  type        = bool
  description = "Whether the root volume is encrypted"
  default     = true
  nullable    = false
}

variable "root_volume_kms_key_id" {
  type        = string
  description = "Key ID, ARN or alias of the key used to encrypt the root volume"
  default     = null

  validation {
    condition     = var.root_volume_kms_key_id == null || var.root_volume_kms_key_id == "" || can(regex("^(arn:aws[a-z-]*:kms:[a-z0-9-]+:[0-9]{12}:(key|alias)/.+|alias/.+|(mrk-)?[0-9a-f]{32}|[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12})$", var.root_volume_kms_key_id))
    error_message = "root_volume_kms_key_id must be unset, or a KMS key ID, key ARN, alias name (alias/...) or alias ARN."
  }
}

data "aws_region" "current" {}

resource "random_integer" "fetch_jitter" {
  min = 0
  max = 3
}

resource "time_sleep" "before_http" {
  create_duration = "${random_integer.fetch_jitter.result}s"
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
  type     = map(any)
  default  = {}
  nullable = false
}

locals {
  name_prefix     = var.name_prefix != "" ? "${var.name_prefix}_" : ""
  controller_name = var.controller_name != "" ? var.controller_name : "${local.name_prefix}AviatrixController"
  ec2_role_name   = var.ec2_role_name != "" ? var.ec2_role_name : "aviatrix-role-ec2"
  is_aws_cn       = element(split("-", data.aws_region.current.region), 0) == "cn" ? true : false

  common_tags = merge(
    var.tags, {
      module    = "aviatrix-controller-build"
      Createdby = "Terraform+Aviatrix"
  })

  #Image selection
  ## Single boundary at major version 10: below 10 uses g4, 10 and above uses g5.
  ## To be refactored to some sort of list of map if/when g6 and up become available.
  controller_major = try(tonumber(split(".", var.controller_version)[0]), 999) #Default to 999 for non-numeric versions (latest), which will resolve to g5.
  image_family     = local.controller_major < 10 ? "g4" : "g5"
  images           = jsondecode(data.http.avx_ami_id.response_body)[local.image_family]["amd64"]
  ami_id           = var.ami_id != "" ? var.ami_id : local.images[data.aws_region.current.region]

  cloud_init_prod = base64encode(templatefile("${path.module}/cloud-init-prod.tftpl", {
    controller_version        = var.controller_version
    environment               = var.environment
    additional_bootstrap_args = length(var.additional_bootstrap_args) > 0 ? indent(4, yamlencode(var.additional_bootstrap_args)) : ""
  }))

  cloud_init_staging = base64encode(templatefile("${path.module}/cloud-init-staging.tftpl", {
    controller_version        = var.controller_version
    environment               = var.environment
    registry_auth_token       = var.registry_auth_token
    additional_bootstrap_args = length(var.additional_bootstrap_args) > 0 ? indent(4, yamlencode(var.additional_bootstrap_args)) : ""
  }))

  cloud_init = var.environment == "staging" ? local.cloud_init_staging : local.cloud_init_prod
}

data "http" "avx_ami_id" {
  depends_on = [time_sleep.before_http]
  url = format(
    "https://cdn.%s.sre.aviatrix.com/image-details/aws_controller_image_details.json",
    var.environment
  )

  request_headers = {
    Accept = "application/json"
  }

  request_timeout_ms = 60000
}
