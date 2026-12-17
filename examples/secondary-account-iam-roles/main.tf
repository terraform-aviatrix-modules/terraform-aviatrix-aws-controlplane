# Creates the Aviatrix IAM roles in a secondary AWS account, using the iam_roles submodule standalone.
# The Aviatrix Controller runs in another (primary) account and assumes these roles.
# See docs/CUSTOMER-MANAGED-KEYS.md for the optional KMS part.

variable "controller_account_id" {
  type        = string
  description = "AWS account ID of the account the Aviatrix Controller runs in (the primary account)."
}

# Credentials for the SECONDARY account
provider "aws" {
  alias   = "secondary"
  region  = "eu-west-1"
  profile = "secondary-account"
}

module "iam_roles_secondary" {
  source    = "terraform-aviatrix-modules/aws-controlplane/aviatrix//modules/iam_roles"
  version   = "1.2.0"
  providers = { aws = aws.secondary }

  # Lets the roles in this account be assumed by the controller account.
  external_controller_account_id = var.controller_account_id

  # Optional: KMS keys used for gateway volumes in this account (full key ARNs only).
  # Adds a scoped KMS policy to the APP role. Leave out when you do not use customer managed keys.
  # gateway_kms_key_arns = ["arn:aws:kms:eu-west-1:444455556666:key/66666666-7777-8888-9999-000000000000"]
}

output "aviatrix_role_app_arn" {
  value = module.iam_roles_secondary.aviatrix_role_app_arn
}

output "aviatrix_role_ec2_arn" {
  value = module.iam_roles_secondary.aviatrix_role_ec2_arn
}

# Next, onboard the account on the controller, for example:
#
# resource "aviatrix_account" "secondary" {
#   account_name       = "secondary"
#   cloud_type         = 1
#   aws_account_number = "444455556666"
#   aws_iam            = true
#   aws_role_app       = module.iam_roles_secondary.aviatrix_role_app_arn
#   aws_role_ec2       = module.iam_roles_secondary.aviatrix_role_ec2_arn
# }
