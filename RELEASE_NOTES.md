# terraform-aviatrix-aws-controlplane - release notes

## v1.2.0
- Add support for customer managed KMS keys (CMK). See [docs/CUSTOMER-MANAGED-KEYS.md](./docs/CUSTOMER-MANAGED-KEYS.md).
  - New inputs `controller_root_volume_kms_key_id`, `copilot_root_volume_kms_key_id` and `copilot_default_data_volume_kms_key_id` encrypt the control plane volumes with your own key. Default is `null`, which keeps the AWS default key.
  - New input `gateway_kms_key_arns`. When set, a scoped inline KMS policy (`gateway-kms`) is added to the Aviatrix APP role created by this module, so gateways deployed with `customer_managed_keys` can launch. The policy is inline on purpose, so that the controller account audit, which only inspects the first attached managed policy, is not affected. Default is an empty list, in which case nothing is created and the role is unchanged. Without KMS permissions on the APP role, launching a CMK-encrypted gateway fails.
- New documentation page and example for using customer managed keys.

## v1.1.1
- Expose root volume size and type for the controller and Copilot (`controller_root_volume_size`, `controller_root_volume_type`, `copilot_root_volume_size`, `copilot_root_volume_type`).
- Controller root volume now defaults to 100 GiB (was 64) and must be at least 100 GiB. Existing deployments using the default grow in place.
- `default_data_volume_size` on the root module is now a `number` defaulting to `null`, and the `copilot_build` submodule's default is now 100 GiB (was 50) with `nullable = false`. Root module users see no change. **Direct callers of `copilot_build` that did not set `default_data_volume_size` will see their data volume grow from 50 to 100 GiB in place** (EBS volumes cannot be shrunk); set it to 50 explicitly to keep the current size.
- Expose key pair settings for the controller and Copilot (`controller_key_pair_name`, `controller_use_existing_keypair`, `copilot_key_pair_name`, `copilot_use_existing_keypair`), so multiple control planes can be deployed in one account and region ([#32](https://github.com/terraform-aviatrix-modules/terraform-aviatrix-aws-controlplane/issues/32)).
- Fix Copilot being deployed without a key pair. Copilot now uses `aviatrix_copilot_kp` by default; existing Copilot instances are not replaced.
- Cloud Shell script now deploys module v1.1.1 and adds `--controller-version` (default `latest`).

## v1.1.0
- Add support for g5 images for version 10.0 and later.

## v1.0.13
- Resolved an issue where VPC's without a name were causing an error.

## v1.0.12
- Add support for enabling Copilot Security Group Management

## v1.0.11
- Add support for bring your own EIP for controller and Copilot.

## v1.0.10
- Fix an issue where empty strings propagated to the account_onboarding submodule. This caused the module to error out on account onboarding.
- Allow for additional bootstrap arguments in production deployments.

## v1.0.9
- Fixed an issue where refreshing availability-related data could trigger an unintended controller instance replacement.
- Removed an unused variable.
- Updated EC2 network interface attachment to use the supported (non-deprecated) method.
- Fixed an issue with custom ec2 role names.
- Implemented a mechanism to disable security group management on destroy (Credits @ashishavx)

## v1.0.8
- Fix issue with incorrect AWS provider version

## v1.0.7
- Copilot root disk is now gp3 and encrypted.
- Resolved an issue where empty optional `user_data` values were preventing the controller from fully initializing with the latest g4 image (released 2025-12-22).
- Moved from using `user_data` to using `user_data_base64` for bootstrapping the controller.

## v1.0.6
- Add ability to provide secondary account ID's
- Expose controller data volume size

## v1.0.5
- Increase timeout for fetching controller image data.

## v1.0.4
- Add cloudshell launch option
- Add ability to disable termination protection

## v1.0.3
- Fix an issue with security groups

## v1.0.2
- Update security group entries for controller to allow copilot to connect on tcp ports 50441-50443.

## v1.0.1
- Solve issue where g3 images were selected by default. To deploy g3 images with this module, use the 0.9.x release train.
- Added output for VPC ID

## v1.0.0
g4 image support
