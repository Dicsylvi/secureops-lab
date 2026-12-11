terraform {
  backend "s3" {
    assume_role = {
      role_arn     = "arn:aws:iam::330986845167:role/secureops-terraform-state-role"
      session_name = "SecureOpsTerraformBackend"
    }
    bucket              = "secureops-lab-tfstate-330986845167"
    key                 = "aws/01-foundations/terraform.tfstate"
    region              = "us-east-2"
    encrypt             = true
    use_lockfile        = true
    allowed_account_ids = ["330986845167"]
  }
}