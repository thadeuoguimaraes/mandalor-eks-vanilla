# A role dos nodes é criada pelo módulo (Worker, CNI e ECR read-only).
# Aqui entram só os complementos da aula e o instance profile usado pelo
# Karpenter nos EC2NodeClass (os nodes do Karpenter reusam a mesma role).
locals {
  nodes_role_arn  = module.eks.node_group_role_arn
  nodes_role_name = regex("[^/]+$", module.eks.node_group_role_arn)
}

resource "aws_iam_role_policy_attachment" "nodes_ssm" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
  role       = local.nodes_role_name
}

resource "aws_iam_role_policy_attachment" "nodes_cloudwatch" {
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
  role       = local.nodes_role_name
}

resource "aws_iam_instance_profile" "nodes" {
  name = var.project_name
  role = local.nodes_role_name

  tags = var.tags
}
