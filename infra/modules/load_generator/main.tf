data "aws_ssm_parameter" "amazon_linux_2023_ami" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-6.1-x86_64"
}

data "aws_iam_policy_document" "ec2_assume_role" {
  statement {
    effect = "Allow"
    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "this" {
  name               = "${var.service_name}-${var.env}-loadtest-generator"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json

  tags = {
    Name        = "${var.service_name}-${var.env}-loadtest-generator-role"
    ServiceName = var.service_name
    Env         = var.env
    Purpose     = "loadtest"
  }
}

resource "aws_iam_role_policy_attachment" "ssm_core" {
  role       = aws_iam_role.this.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

data "aws_iam_policy_document" "artifact_s3_access" {
  count = var.artifact_bucket_name == "" ? 0 : 1

  statement {
    sid = "ReadWriteLoadtestArtifacts"
    actions = [
      "s3:GetObject",
      "s3:PutObject"
    ]
    resources = [
      "arn:aws:s3:::${var.artifact_bucket_name}/${trimsuffix(var.artifact_prefix, "/")}/*"
    ]
  }
}

resource "aws_iam_role_policy" "artifact_s3_access" {
  count = var.artifact_bucket_name == "" ? 0 : 1

  name   = "${var.service_name}-${var.env}-loadtest-generator-artifacts"
  role   = aws_iam_role.this.id
  policy = data.aws_iam_policy_document.artifact_s3_access[0].json
}

resource "aws_iam_instance_profile" "this" {
  name = "${var.service_name}-${var.env}-loadtest-generator-profile"
  role = aws_iam_role.this.name
}

resource "aws_instance" "this" {
  ami                         = data.aws_ssm_parameter.amazon_linux_2023_ami.value
  instance_type               = var.instance_type
  subnet_id                   = var.subnet_id
  vpc_security_group_ids      = var.security_group_ids
  iam_instance_profile        = aws_iam_instance_profile.this.name
  key_name                    = var.key_name == "" ? null : var.key_name
  associate_public_ip_address = var.associate_public_ip_address

  user_data = <<-EOF
    #!/bin/bash
    dnf update -y
    dnf install -y docker git jq unzip tar gzip
    systemctl enable --now docker
    usermod -aG docker ec2-user
  EOF

  root_block_device {
    volume_size = var.root_volume_size
    volume_type = "gp3"
    encrypted   = true
  }

  tags = {
    Name        = "${var.service_name}-${var.env}-loadtest-generator"
    ServiceName = var.service_name
    Env         = var.env
    Purpose     = "loadtest"
  }
}
