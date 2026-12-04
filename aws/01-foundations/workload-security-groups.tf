
# Application workload security group
resource "aws_security_group" "app" {
  name        = "secureops-app-sg"
  description = "Application workload network policy"
  vpc_id      = aws_vpc.secureops.id

  tags = {
    Name = "secureops-app-sg"
    Tier = "Application"
  }
}

# Database workload security group
resource "aws_security_group" "db" {
  name        = "secureops-db-sg"
  description = "Database workload network policy"
  vpc_id      = aws_vpc.secureops.id

  tags = {
    Name = "secureops-db-sg"
    Tier = "Database"
  }
}

# Application egress: PostgreSQL traffic to database SG
resource "aws_vpc_security_group_egress_rule" "app_to_db" {
  security_group_id            = aws_security_group.app.id
  referenced_security_group_id = aws_security_group.db.id

  ip_protocol = "tcp"
  from_port   = 5432
  to_port     = 5432

  description = "Allow PostgreSQL connections to database tier"
}

# Database ingress: PostgreSQL traffic from application SG
resource "aws_vpc_security_group_ingress_rule" "db_from_app" {
  security_group_id            = aws_security_group.db.id
  referenced_security_group_id = aws_security_group.app.id

  ip_protocol = "tcp"
  from_port   = 5432
  to_port     = 5432

  description = "Allow PostgreSQL connections from application tier"
}
