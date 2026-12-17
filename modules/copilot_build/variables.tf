variable "availability_zone" {
  type        = string
  description = "Availability zone"
  default     = ""
}

variable "vpc_cidr" {
  type        = string
  description = "VPC in which you want launch Aviatrix Copilot"
  default     = "10.0.0.0/16"
}

variable "subnet_cidr" {
  type        = string
  description = "Subnet in which you want launch Aviatrix Copilot"
  default     = "10.0.1.0/24"
}

variable "use_existing_vpc" {
  type        = bool
  description = "Flag to indicate whether to use an existing VPC"
  default     = false
}

variable "vpc_id" {
  type        = string
  description = "VPC ID, required when use_existing_vpc is true"
  default     = ""
}

variable "subnet_id" {
  type        = string
  description = "Subnet ID, only required when use_existing_vpc is true"
  default     = ""
}

variable "use_existing_keypair" {
  type        = bool
  description = "Use an existing key pair instead of creating one"
  default     = false
  nullable    = false
}

variable "key_pair_name" {
  type        = string
  description = "Name of the key pair to create, or of the existing key pair when use_existing_keypair is true"
  default     = "aviatrix_copilot_kp"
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

variable "tags" {
  type        = map(string)
  description = "Map of common tags which should be used for module resources"
  default     = {}
}

variable "type" {
  type        = string
  description = "Type of billing, can be 'Copilot' or 'CopilotARM'"
  default     = "Copilot"
  nullable    = false
}

variable "root_volume_size" {
  type        = number
  description = "Root volume size for copilot"
  default     = 30
  nullable    = false

  validation {
    condition     = var.root_volume_size >= 30
    error_message = "The minimum root volume size is 30G."
  }
}

variable "root_volume_type" {
  type        = string
  description = "Root volume type for copilot"
  default     = "gp3"
  nullable    = false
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

variable "allowed_cidrs" {
  type = map(object({
    protocol  = string,
    from_port = number,
    to_port   = optional(number),
    cidrs     = set(string),
  }))
}

variable "instance_type" {
  type        = string
  description = "Copilot instance size"
  default     = ""
  nullable    = false
}

variable "ami_id" {
  type        = string
  description = "AMI ID for copilot. If unset, use official image."
  default     = ""
  nullable    = false
}

variable "name_prefix" {
  type        = string
  description = "Additional name prefix for your environment resources"
  default     = ""
}

variable "copilot_name" {
  default     = ""
  type        = string
  description = "Name of copilot that will be launched"
}

variable "default_data_volume_name" {
  default     = ""
  type        = string
  description = "Name of default data volume. If not set, no default data volume will be created"
}

variable "default_data_volume_size" {
  default     = 100
  type        = number
  description = "Size of default data volume"
  nullable    = false
}

variable "default_data_volume_type" {
  type        = string
  description = "Type of default data volume"
  default     = "gp3"
}

variable "default_data_volume_encrypted" {
  type        = bool
  description = "Whether the default data volume is encrypted"
  default     = true
  nullable    = false
}

variable "default_data_volume_kms_key_id" {
  type        = string
  description = "Key ID, ARN or alias of the key used to encrypt the default data volume"
  default     = null

  validation {
    condition     = var.default_data_volume_kms_key_id == null || var.default_data_volume_kms_key_id == "" || can(regex("^(arn:aws[a-z-]*:kms:[a-z0-9-]+:[0-9]{12}:(key|alias)/.+|alias/.+|(mrk-)?[0-9a-f]{32}|[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12})$", var.default_data_volume_kms_key_id))
    error_message = "default_data_volume_kms_key_id must be unset, or a KMS key ID, key ARN, alias name (alias/...) or alias ARN."
  }
}

variable "additional_volumes" {
  default = {}
  type = map(object({
    device_name = string,
    volume_id   = string,
  }))
}

variable "private_mode" {
  type        = bool
  description = "Flag to indicate whether the copilot is for private mode"
  default     = false
}

variable "is_cluster" {
  type        = bool
  description = "Flag to indicate whether the copilot is for a cluster"
  default     = false
}

variable "controller_public_ip" {
  type        = string
  description = "Controller public IP"
  default     = "0.0.0.0"
}

variable "controller_private_ip" {
  type        = string
  description = "Controller private IP"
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


data "aws_region" "current" {}

data "http" "copilot_iam_id" {
  url = format("https://cdn.%s.sre.aviatrix.com/image-details/aws_copilot_image_details.json", var.environment)

  request_headers = {
    "Accept" = "application/json"
  }
}

data "aws_availability_zones" "all" {
  filter {
    name   = "opt-in-status"
    values = ["opt-in-not-required"]
  }
}

data "aws_ec2_instance_type_offering" "offering" {
  for_each = toset(data.aws_availability_zones.all.names)

  filter {
    name   = "instance-type"
    values = ["t2.micro", "t3.micro", local.instance_type]
  }

  filter {
    name   = "location"
    values = [each.value]
  }

  location_type = "availability-zone"

  preferred_instance_types = [local.instance_type, "t3.micro", "t2.micro"]
}

locals {
  name_prefix         = var.name_prefix != "" ? "${var.name_prefix}_" : ""
  images_copilot      = jsondecode(data.http.copilot_iam_id.response_body).Copilot
  images_copilotarm   = jsondecode(data.http.copilot_iam_id.response_body).CopilotARM
  ami_id              = var.ami_id != "" ? var.ami_id : var.type == "Copilot" ? local.images_copilot[data.aws_region.current.region] : local.images_copilotarm[data.aws_region.current.region]
  instance_type       = var.instance_type != "" ? var.instance_type : (var.type == "Copilot" ? "m5.2xlarge" : "t4g.2xlarge")
  default_az          = keys({ for az, details in data.aws_ec2_instance_type_offering.offering : az => details.instance_type if details.instance_type == local.instance_type })[0]
  availability_zone   = var.availability_zone != "" ? var.availability_zone : local.default_az
  controller_ip       = var.private_mode ? var.controller_private_ip : var.controller_public_ip
  controller_ips      = [var.controller_private_ip, var.controller_public_ip]
  validate_public_ips = (var.private_mode == false && var.controller_public_ip == "0.0.0.0") ? tobool("Please pass in valid controller_public_ip when private_mode is false.") : true

  common_tags = merge(
    var.tags, {
      module    = "aviatrix-copilot-aws"
      Createdby = "Terraform+Aviatrix"
  })
}
