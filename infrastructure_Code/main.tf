module "vpc" {
  source       = "./modules/vpc"
  project_name = var.project_name
}

module "ec2" {
  source                   = "./modules/ec2"
  project_name             = var.project_name
  vpc_id                   = module.vpc.Cravita_VPC_ID
  public_subnet_1_id       = module.vpc.Cravita_Public_Subnet_1_ID
  public_subnet_2_id       = module.vpc.Cravita_Public_Subnet_2_ID
  private_subnet_1_id      = module.vpc.Cravita_Private_Subnet_1_ID
  private_subnet_2_id      = module.vpc.Cravita_Private_Subnet_2_ID
  Cravita_IAM_S3_Role_Name = module.iam.Cravita_IAM_S3_Role_Name
}

module "s3" {
  source       = "./modules/s3"
  project_name = var.project_name
  bucket_name  = var.bucket_name
}

module "iam" {

  source       = "./modules/iam"
  project_name = var.project_name
}