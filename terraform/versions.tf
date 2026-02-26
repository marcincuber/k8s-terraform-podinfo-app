terraform {
  required_version = ">= 1.0.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.32.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 3.0.1"
    }
  }
}
provider "aws" {
  profile = "production"
  region  = "eu-west-1"
}

provider "kubernetes" {
  host                   = data.aws_eks_cluster.cluster_eu.endpoint
  token                  = data.aws_eks_cluster_auth.cluster_eu.token
  cluster_ca_certificate = base64decode(data.aws_eks_cluster.cluster_eu.certificate_authority.0.data)
}
