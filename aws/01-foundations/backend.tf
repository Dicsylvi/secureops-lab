terraform {
  backend "s3" {
    bucket              = "secureops-lab-tfstate-330986845167"
    key                 = "aws/01-foundations/terraform.tfstate"
    region              = "us-east-2"
    profile             = "secureops-lab"
    encrypt             = true
    use_lockfile        = true
    allowed_account_ids = ["330986845167"]
  }
}