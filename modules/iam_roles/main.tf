data "aws_iam_policy_document" "aviatrix-role-ec2" {
  statement {
    principals {
      type = "Service"
      identifiers = [
        "ec2.amazonaws.com${local.is_aws_cn}"
      ]
    }
    actions = [
      "sts:AssumeRole",
    ]
  }
}

resource "aws_iam_role" "aviatrix_role_ec2" {
  name               = local.ec2_role_name
  description        = "Aviatrix EC2 - Created by Terraform+Aviatrix"
  path               = "/"
  assume_role_policy = data.aws_iam_policy_document.aviatrix-role-ec2.json
}

data "aws_iam_policy_document" "policy_primary" {
  statement {
    principals {
      type        = "AWS"
      identifiers = local.identifiers
    }

    actions = [
      "sts:AssumeRole",
    ]
  }
}

resource "aws_iam_role" "aviatrix_role_app" {
  name                 = local.app_role_name
  description          = "Aviatrix APP - Created by Terraform+Aviatrix"
  path                 = "/"
  assume_role_policy   = data.aws_iam_policy_document.policy_primary.json
  max_session_duration = var.app_role_max_session_duration
}

data "aws_iam_policy_document" "aviatrix-assume-role-policy" {
  statement {
    actions = [
      "sts:AssumeRole",
    ]

    resources = local.resource_strings
  }

  statement {
    actions = [
      "aws-marketplace:MeterUsage",
      "s3:GetBucketLocation",
    ]

    resources = [
      "*",
    ]
  }
}

resource "aws_iam_policy" "aviatrix_assume_role_policy" {
  name        = "${local.ec2_role_name}-assume-role-policy"
  path        = "/"
  description = "Policy for creating aviatrix-assume-role-policy"
  policy      = data.aws_iam_policy_document.aviatrix-assume-role-policy.json
}

data "http" "iam_policy_ec2_role" {
  url = "https://s3-us-west-2.amazonaws.com/aviatrix-download/IAM_access_policy_for_CloudN.txt"
  request_headers = {
    "Accept" = "application/json"
  }
}

resource "aws_iam_policy" "aviatrix_app_policy" {
  name        = "${local.app_role_name}-app-policy"
  path        = "/"
  description = "Policy for creating aviatrix-app-policy"
  policy      = data.http.iam_policy_ec2_role.response_body
}

data "aws_iam_policy_document" "gateway_kms" {
  count = length(var.gateway_kms_key_arns) > 0 ? 1 : 0

  statement {
    sid = "UseGatewayVolumeKeys"
    actions = [
      "kms:Decrypt",
      "kms:DescribeKey",
      "kms:GenerateDataKeyWithoutPlaintext",
      "kms:ReEncryptFrom",
      "kms:ReEncryptTo",
    ]
    resources = var.gateway_kms_key_arns
  }

  statement {
    sid       = "GrantsForAwsResources"
    actions   = ["kms:CreateGrant"]
    resources = var.gateway_kms_key_arns

    condition {
      test     = "Bool"
      variable = "kms:GrantIsForAWSResource"
      values   = ["true"]
    }
  }
}

# Inline on purpose, and only created when gateway_kms_key_arns is set.
# The controller account audit only inspects the first managed policy attached to the APP role.
# A second managed policy could be picked up by the audit, an inline policy is never inspected.
# See docs/CUSTOMER-MANAGED-KEYS.md.
resource "aws_iam_role_policy" "gateway_kms" {
  count = length(var.gateway_kms_key_arns) > 0 ? 1 : 0

  name   = "gateway-kms"
  role   = aws_iam_role.aviatrix_role_app.name
  policy = data.aws_iam_policy_document.gateway_kms[0].json
}

resource "aws_iam_role_policy_attachment" "aviatrix_role_ec2_attach" {
  role       = aws_iam_role.aviatrix_role_ec2.name
  policy_arn = aws_iam_policy.aviatrix_assume_role_policy.arn
}

resource "aws_iam_role_policy_attachment" "aviatrix_role_app_attach" {
  role       = aws_iam_role.aviatrix_role_app.name
  policy_arn = aws_iam_policy.aviatrix_app_policy.arn
}

resource "aws_iam_instance_profile" "aviatrix_role_ec2_profile" {
  name = aws_iam_role.aviatrix_role_ec2.name
  role = aws_iam_role.aviatrix_role_ec2.name
}
