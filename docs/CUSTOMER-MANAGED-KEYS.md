# Using customer managed KMS keys (CMK)

Customer managed keys can encrypt two different sets of volumes. They are configured in different places and need different permissions.

| What is encrypted | Configured on | Who needs access to the key |
| --- | --- | --- |
| Controller root volume, Copilot root and data volumes | This module: `controller_root_volume_kms_key_id`, `copilot_root_volume_kms_key_id`, `copilot_default_data_volume_kms_key_id` | The identity running `terraform apply` |
| Gateway volumes | The gateway modules (`customer_managed_keys` and `enable_encrypt_volume`) | The Aviatrix APP role (`aviatrix-role-app`) that the controller assumes |

If you want to encrypt gateway volumes with a CMK, **the controller must be allowed to use that key**. Otherwise, launching the gateway fails with a KMS access error. See [Gateway volumes](#gateway-volumes).

## Controller and Copilot volumes

```hcl
module "control_plane" {
  source = "terraform-aviatrix-modules/aws-controlplane/aviatrix"
  # ...

  controller_root_volume_kms_key_id      = "arn:aws:kms:eu-west-1:111122223333:key/11111111-2222-3333-4444-555555555555"
  copilot_root_volume_kms_key_id         = "arn:aws:kms:eu-west-1:111122223333:key/11111111-2222-3333-4444-555555555555"
  copilot_default_data_volume_kms_key_id = "arn:aws:kms:eu-west-1:111122223333:key/11111111-2222-3333-4444-555555555555"
}
```

- Each input accepts a key ID, key ARN, alias name or alias ARN. When not set, the AWS default EBS key is used, as before.
- The identity running Terraform needs permission to use the key for EBS (`kms:CreateGrant`, `kms:GenerateDataKeyWithoutPlaintext`, `kms:Decrypt`, `kms:DescribeKey`), through the key policy or an IAM policy.
- Changing the key on an existing deployment replaces the volume or instance. Plan carefully before changing it on a running control plane.

## Gateway volumes

Gateways are launched by the controller, using the Aviatrix APP role. For gateways with `enable_encrypt_volume = true` and `customer_managed_keys = <key>`, this role needs access to the key. The published Aviatrix IAM policy does not contain KMS permissions.

### Option 1: control plane deployed with this module

List the gateway key ARNs in `gateway_kms_key_arns`:

```hcl
module "control_plane" {
  source = "terraform-aviatrix-modules/aws-controlplane/aviatrix"
  # ...

  gateway_kms_key_arns = [
    "arn:aws:kms:eu-west-1:111122223333:key/66666666-7777-8888-9999-000000000000",
  ]
}
```

When the list is not empty, the module adds an inline policy named `gateway-kms` to the APP role, scoped to exactly these keys. When it is empty, nothing is created and the role is unchanged, so existing deployments are not affected.

See [Why an inline policy](#why-an-inline-policy) for the reasoning.

- Only full key ARNs are accepted, since IAM policies do not support aliases or bare key IDs.
- This only applies when the module creates the IAM roles (`module_config.iam_roles = true`). With your own roles, use option 2.
- Secondary accounts: this only covers the APP role in the account the module is deployed to. See [Secondary accounts](#secondary-accounts).

### Option 2: your own role

Add the following to the APP role, with the key ARNs in `Resource`:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "UseGatewayVolumeKeys",
      "Effect": "Allow",
      "Action": [
        "kms:Decrypt",
        "kms:DescribeKey",
        "kms:GenerateDataKeyWithoutPlaintext",
        "kms:ReEncryptFrom",
        "kms:ReEncryptTo"
      ],
      "Resource": ["<key ARN>"]
    },
    {
      "Sid": "GrantsForAwsResources",
      "Effect": "Allow",
      "Action": "kms:CreateGrant",
      "Resource": ["<key ARN>"],
      "Condition": { "Bool": { "kms:GrantIsForAWSResource": "true" } }
    }
  ]
}
```

### Secondary accounts

Gateways in a secondary account are launched with the APP role of that account, so that role needs the same KMS permissions. The root module does not create roles in other accounts. Use the `iam_roles` submodule directly, with a provider for the secondary account, and pass the same `gateway_kms_key_arns`:

```hcl
module "iam_roles_secondary" {
  source    = "terraform-aviatrix-modules/aws-controlplane/aviatrix//modules/iam_roles"
  version   = "1.2.0"
  providers = { aws = aws.secondary }

  external_controller_account_id = "111122223333" # account of the controller
  gateway_kms_key_arns           = ["arn:aws:kms:eu-west-1:444455556666:key/66666666-7777-8888-9999-000000000000"]
}
```

Use keys from the secondary account here, or keys whose key policy allows that role. A complete example, including onboarding the account on the controller, is in [examples/secondary-account-iam-roles](../examples/secondary-account-iam-roles). Roles that you created by other means need the policy from option 2.

### Why an inline policy

The KMS permissions are added as an inline policy on the APP role, and not as a second managed policy next to the Aviatrix policy. This is deliberate:

- The controller's account audit (and its "update policy" action) only inspects the first managed policy attached to the APP role and compares it with the published Aviatrix policy. The order in which AWS lists attached policies is not guaranteed, so a second managed policy could be picked up instead. The audit would then report the account as outdated, and the update action would append the Aviatrix permissions to the wrong policy. Inline policies are not part of the managed policies the audit looks at.
- The published Aviatrix policy is already close to the 6,144 character limit of a managed policy (about 5,150 characters), so there is little room to merge the KMS statements into it. Every key ARN adds about 150 characters. Inline policies have a combined limit of 10,240 characters per role.
- The policy is specific to this role and its keys, so there is no need for it to be reusable.

An inline policy does not give the role extra permissions beyond what a managed policy would: when the controller assumes the role, it gets the combined permissions of all policies.

If you manage the role yourself, you can attach the permissions in the way that suits your organization, but keep the Aviatrix policy as the first attached managed policy.

### Key policy

IAM permissions are not enough when the key lives in another account, or when its key policy does not delegate to IAM. In those cases, the key policy must also allow the APP role. See the [AWS documentation on key policies for EBS encryption](https://docs.aws.amazon.com/kms/latest/developerguide/key-policy-modifying-external-accounts.html).

### Finding the key ARN

The key ARN is shown on the key's page in the KMS console. With the AWS CLI:

```bash
# From a key ID or alias
aws kms describe-key --key-id alias/my-gateway-key --query KeyMetadata.Arn --output text

# Overview of aliases and the keys behind them
aws kms list-aliases --query 'Aliases[].[AliasName,TargetKeyId]' --output text
```

Use the ARN that starts with `arn:aws:kms:` and contains `:key/`. An alias ARN (`:alias/`) is not valid in the policy.
For GovCloud and China, the partition in the ARN is `aws-us-gov` and `aws-cn`.

### Configuring the gateways

Set the key on the gateway modules. The `customer_managed_keys` value takes a key ID or ARN.

```hcl
module "mc_transit" {
  source = "terraform-aviatrix-modules/mc-transit/aviatrix"
  # ...

  enable_encrypt_volume = true
  customer_managed_keys = "arn:aws:kms:eu-west-1:111122223333:key/66666666-7777-8888-9999-000000000000"
}
```

`mc-spoke` takes the same inputs. For `mc-transit-group` and `mc-spoke-group`, set them on the module as a default, or per instance in the `instances` map.

A complete example is in [examples/customer-managed-keys](../examples/customer-managed-keys).
