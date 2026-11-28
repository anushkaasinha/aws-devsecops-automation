# No inbound rules at all: there is no SSH port to attack.
# Access to the instance is through AWS Systems Manager Session Manager (see iam.tf).
resource "aws_security_group" "app" {
  name        = "${var.project_name}-sg"
  description = "No inbound access; HTTPS-only egress for SSM and package repos"
  vpc_id      = aws_vpc.main.id

  egress {
    description = "HTTPS outbound only"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] #tfsec:ignore:aws-ec2-no-public-egress-sgr
  }

  tags = {
    Name = "${var.project_name}-sg"
  }
}
