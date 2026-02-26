
data "aws_eks_cluster" "cluster_eu" {
  name = module.eks_cluster_eu.cluster_id
}
data "aws_eks_cluster_auth" "cluster_eu" {
  name = module.eks_cluster_eu.cluster_id
}
