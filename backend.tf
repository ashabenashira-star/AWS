terraform {
  backend "s3" {
    bucket         = "en-tf-unique-state-bucket-2026"
    key            = "dev/terraform.tfstate"
    region         = "ap-south-1"
    encrypt        = true
    dynamodb_table = "terraform-lock-table" 
  }
}
