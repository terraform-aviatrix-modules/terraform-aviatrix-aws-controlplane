# Control plane with customer managed KMS keys.
# See docs/CUSTOMER-MANAGED-KEYS.md

locals {
  # Keys for the control plane volumes. The identity running Terraform needs access to these.
  controlplane_key = "arn:aws:kms:eu-west-1:111122223333:key/11111111-2222-3333-4444-555555555555"

  # Keys for gateway volumes. The controller (APP role) needs access to these.
  # Full key ARNs only.
  gateway_key = "arn:aws:kms:eu-west-1:111122223333:key/66666666-7777-8888-9999-000000000000"
}

module "control_plane" {
  source  = "terraform-aviatrix-modules/aws-controlplane/aviatrix"
  version = "1.2.0"

  controller_name           = "my_controller"
  incoming_ssl_cidrs        = ["1.2.3.4"]
  controller_admin_email    = "admin@domain.com"
  controller_admin_password = "mysecretpassword"
  account_email             = "admin@domain.com"
  access_account_name       = "AWS"
  customer_id               = "xxxxxxx-abu-xxxxxxxxx"

  # Part 1: encryption of the controller and Copilot volumes themselves
  controller_root_volume_kms_key_id      = local.controlplane_key
  copilot_root_volume_kms_key_id         = local.controlplane_key
  copilot_default_data_volume_kms_key_id = local.controlplane_key

  # Part 2: lets the controller use the key for gateways that you deploy with a customer managed key.
  # Adds a scoped KMS policy to the Aviatrix APP role.
  gateway_kms_key_arns = [local.gateway_key]
}

# Gateways that use the key. Requires part 2 above, or an equivalent policy on your own APP role.
#
# module "mc_transit" {
#   source  = "terraform-aviatrix-modules/mc-transit/aviatrix"
#   # ...
#   enable_encrypt_volume = true
#   customer_managed_keys = local.gateway_key
# }
