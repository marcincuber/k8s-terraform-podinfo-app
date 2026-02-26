module "eks_cluster_eu" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 21.0"

  name               = "code-project-1"
  kubernetes_version = "1.35"

  addons = {
    coredns    = {}
    kube-proxy = {}
    vpc-cni = {
      before_compute = true
    }
    metrics-server = {}
  }

  vpc_id     = "vpc-12345678"
  subnet_ids = ["subnet-eu-west-1a", "subnet-eu-west-1b", "subnet-eu-west-1c"]
  eks_managed_node_groups = {
    green = {
      min_size       = 3
      max_size       = 9
      desired_size   = 3
      instance_types = ["t3a.small"]
      subnet_ids     = ["subnet-eu-west-1a", "subnet-eu-west-1b", "subnet-eu-west-1c"]
      disk_size      = 10
    }
  }
}
