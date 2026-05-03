module "eks" {
  # It also creates cluster securityGroup and updates rules so that it allows traffic from MNG
  source                                   = "terraform-aws-modules/eks/aws"
  version                                  = "21.19.0"
  enable_cluster_creator_admin_permissions = true
  name                                     = var.eks_cluster_name
  kubernetes_version                       = var.kubernetes_version
  vpc_id                                   = module.vpc.vpc_id
  subnet_ids                               = module.vpc.private_subnets
  addons = {
    coredns    = {}
    kube-proxy = {}
    vpc-cni = {
      before_compute = true
    }
  }
  eks_managed_node_groups = {
    basic_node_group = {
      instance_types = ["t3.medium"],
      ami_type       = "AL2023_x86_64_STANDARD"
      min_size       = 2
      max_size       = 5
      # This value is ignored after the initial creation
      # https://github.com/bryantbiggs/eks-desired-size-hack
      desired_size           = 2
      # There will be default securityGroup/IAM role created by eks-module itself.
      # Provided below is an additional Node securityGroup.
      vpc_security_group_ids = [aws_security_group.eks_mng_securityGroup.id]
    }
  }
  endpoint_public_access = var.endpoint_public_access
  endpoint_public_access_cidrs = var.endpoint_public_access_cidrs
}
