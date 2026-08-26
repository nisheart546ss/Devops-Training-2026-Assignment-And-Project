terraform {
  backend "s3" {
    bucket         = "nimbuscart-tf-state-2341019138"
    key            = "state/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "nimbuscart-tf-locks"
  }
}
