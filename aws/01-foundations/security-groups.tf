
# Baseline security group for isolated workloads.
# No ingress or egress rules are permitted.

resource "aws_security_group" "isolated" {
  name        = "secureops-isolated-sg"
  description = "Baseline security group with no permitted traffic"
  vpc_id      = aws_vpc.secureops.id

  ingress = []
  egress  = []

  tags = {
    Name = "secureops-isolated-sg"
  }
}
