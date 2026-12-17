module "iam_roles" {
  count  = var.module_config.iam_roles ? 1 : 0
  source = "./modules/iam_roles"

  secondary_account_ids          = var.secondary_account_ids
  external_controller_account_id = var.external_controller_account_id
  ec2_role_name                  = var.controller_ec2_role_name
  app_role_name                  = var.controller_app_role_name
  app_role_max_session_duration  = var.controller_app_role_max_session_duration
  gateway_kms_key_arns           = var.gateway_kms_key_arns
  name_prefix                    = var.name_prefix
}

module "controller_build" {
  count = var.module_config.controller_deployment ? 1 : 0

  source = "./modules/controller_build"
  // please do not use special characters such as `\/"[]:|<>+=;,?*@&~!#$%^()_{}'` in the controller_name
  controller_name    = var.controller_name
  controller_version = var.controller_version

  instance_type          = var.controller_instance_type
  root_volume_size       = var.controller_root_volume_size
  root_volume_type       = var.controller_root_volume_type
  root_volume_kms_key_id = var.controller_root_volume_kms_key_id
  incoming_ssl_cidrs     = local.controller_allowed_cidrs
  use_existing_vpc       = var.use_existing_vpc
  vpc_id                 = var.vpc_id
  subnet_id              = var.subnet_id

  availability_zone         = var.availability_zone == "" ? local.default_az : var.availability_zone
  vpc_cidr                  = var.controlplane_vpc_cidr
  subnet_cidr               = var.controlplane_subnet_cidr
  environment               = var.environment       #For internal use only
  ami_id                    = var.controller_ami_id #For internal use only
  use_existing_keypair      = var.controller_use_existing_keypair
  key_pair_name             = var.controller_key_pair_name
  registry_auth_token       = var.registry_auth_token       #For internal use only
  additional_bootstrap_args = var.additional_bootstrap_args #For internal use only
  ssh_sg_rule               = var.ssh_sg_rule               #For internal use only
  tags                      = var.tags
  name_prefix               = var.name_prefix
  ec2_role_name             = var.module_config.iam_roles ? module.iam_roles[0].aviatrix_role_ec2_name : var.controller_ec2_role_name
  termination_protection    = var.controller_termination_protection
  use_existing_eip          = var.controller_use_existing_eip #For internal use only
  eip_id                    = var.controller_eip_id           #For internal use only
  depends_on = [
    module.iam_roles
  ]
}

module "controller_init" {
  count = var.module_config.controller_initialization ? 1 : 0

  source  = "terraform-aviatrix-modules/controller-init/aviatrix"
  version = "v1.0.4"

  controller_public_ip      = module.controller_build[0].public_ip
  controller_private_ip     = module.controller_build[0].private_ip
  controller_admin_email    = var.controller_admin_email
  controller_admin_password = var.controller_admin_password
  customer_id               = var.customer_id
  wait_for_setup_duration   = "0s"
  controller_version        = var.controller_version

  depends_on = [
    module.controller_build
  ]
}

#Copilot
module "copilot_build" {
  count = var.module_config.copilot_deployment ? 1 : 0

  source = "./modules/copilot_build"

  use_existing_vpc = true
  subnet_id        = module.controller_build[0].subnet_id
  vpc_id           = module.controller_build[0].vpc_id

  controller_public_ip           = module.controller_build[0].public_ip
  controller_private_ip          = module.controller_build[0].private_ip
  copilot_name                   = var.copilot_name
  ami_id                         = var.copilot_ami_id
  instance_type                  = var.copilot_instance_type
  root_volume_size               = var.copilot_root_volume_size
  root_volume_type               = var.copilot_root_volume_type
  root_volume_kms_key_id         = var.copilot_root_volume_kms_key_id
  default_data_volume_name       = "/dev/sdf"
  default_data_volume_size       = var.default_data_volume_size
  default_data_volume_kms_key_id = var.copilot_default_data_volume_kms_key_id
  environment                    = var.environment #For internal use only
  use_existing_keypair           = var.copilot_use_existing_keypair
  key_pair_name                  = var.copilot_key_pair_name
  tags                           = var.tags
  name_prefix                    = var.name_prefix
  use_existing_eip               = var.copilot_use_existing_eip #For internal use only
  eip_id                         = var.copilot_eip_id           #For internal use only
  allowed_cidrs = {
    "tcp_cidrs" = {
      protocol  = "Tcp"
      from_port = 443
      cidrs     = var.incoming_ssl_cidrs
    }
    "udp_5000_cidrs" = {
      protocol  = "Udp"
      from_port = 5000
      cidrs     = [format("%s/32", module.controller_build[0].public_ip)]
    },
    "udp_31283_cidrs" = {
      protocol  = "Udp"
      from_port = 31283
      cidrs     = [format("%s/32", module.controller_build[0].public_ip)]
    }
    "tcp_50441_50443_cidrs" = {
      protocol  = "Tcp"
      from_port = 50441
      to_port   = 50443
      cidrs = [
        format("%s/32", module.controller_build[0].public_ip),
        format("%s/32", module.controller_build[0].private_ip)
      ]
    }
  }
}

module "copilot_init" {
  count = var.module_config.copilot_initialization ? 1 : 0

  source  = "terraform-aviatrix-modules/copilot-init/aviatrix"
  version = "v1.0.6"

  controller_public_ip             = module.controller_build[0].public_ip
  controller_admin_password        = var.controller_admin_password
  copilot_public_ip                = module.copilot_build[0].public_ip
  service_account_email            = var.controller_admin_email
  copilot_service_account_password = local.copilot_service_account_password

  depends_on = [
    module.controller_init
  ]
}

#Onboard the account
module "account_onboarding" {
  count  = var.module_config.account_onboarding ? 1 : 0
  source = "./modules/account_onboarding"

  controller_public_ip      = module.controller_build[0].public_ip
  controller_admin_password = var.controller_admin_password

  access_account_name = var.access_account_name
  account_email       = var.account_email
  cloud_type          = var.cloud_type
  aws_role_ec2        = var.module_config.iam_roles ? module.iam_roles[0].aviatrix_role_ec2_name : var.controller_ec2_role_name
  aws_role_app        = var.module_config.iam_roles ? module.iam_roles[0].aviatrix_role_app_name : var.controller_app_role_name

  depends_on = [
    module.copilot_init,
  ]
}

#Security group management on controller and Copilot
module "sg_mgmt" {
  count                                    = var.module_config.sg_management ? 1 : 0
  source                                   = "./modules/sg_mgmt"
  controller_public_ip                     = module.controller_build[0].public_ip
  controller_admin_password                = var.controller_admin_password
  controller_admin_username                = null #Placeholder for future use
  enable_copilot_security_group_management = var.module_config.copilot_deployment
  cloud_type                               = var.cloud_type
  access_account_name                      = var.access_account_name
  vpc_id                                   = local.vpc_id
  instance_id                              = var.module_config.copilot_deployment ? module.copilot_build[0].instance_id : ""

  depends_on = [
    module.account_onboarding,
    module.copilot_init,
  ]
}
