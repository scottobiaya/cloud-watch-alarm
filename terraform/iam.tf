
# IAM assume role policy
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

# EC2 IAM role
resource "aws_iam_role" "monitoring_role" {
  name               = "CloudWatch-Monitoring-EC2-Role"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json
}

# Attach SSM permissions
resource "aws_iam_role_policy_attachment" "ssm_policy" {
  role = aws_iam_role.monitoring_role.name

  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# Instance profile
resource "aws_iam_instance_profile" "monitoring_profile" {
  name = "CloudWatch-Monitoring-Instance-Profile"
  role = aws_iam_role.monitoring_role.name
}
