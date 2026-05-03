resource "aws_security_group" "eks_mng_securityGroup" {
  name        = "eks-managed-ng-sg"
  vpc_id      = module.vpc.vpc_id
  description = "Security group going to get attached to EKS MNG"
}

resource "aws_security_group_rule" "eks_mng_securityGroup_ingress" {
  security_group_id        = aws_security_group.eks_mng_securityGroup.id
  from_port                = 0
  to_port                  = 0
  protocol                 = "-1"
  type                     = "ingress"
  source_security_group_id = module.eks.cluster_security_group_id
}

resource "aws_security_group_rule" "eks_mng_securityGroup_egress" {
  security_group_id = aws_security_group.eks_mng_securityGroup.id
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  type              = "egress"
  cidr_blocks       = ["0.0.0.0/0"]
}
