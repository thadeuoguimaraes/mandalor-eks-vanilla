# Cluster, IAM do control plane/nodes, addons (vpc-cni, coredns, kube-proxy)
# e node group principal ficam encapsulados no módulo vanilla.
module "eks" {
  source = "github.com/thadeuoguimaraes/modulo_vanilla?ref=c60c03affa8a3e2006bd965e287149364765dcdf"

  # o módulo usa project_name como nome do cluster e prefixo das roles
  project_name = var.cluster_name
  region       = var.region
  k8s_version  = var.k8s_version

  vpc_id          = data.aws_ssm_parameter.vpc.value
  private_subnets = data.aws_ssm_parameter.private_subnets[*].value
  public_subnets  = data.aws_ssm_parameter.public_subnets[*].value

  nodes_instance_sizes = var.nodes_instance_sizes
  auto_scale_options   = var.auto_scale_options

  addon_cni_version       = var.addon_cni_version
  addon_coredns_version   = var.addon_coredns_version
  addon_kubeproxy_version = var.addon_kubeproxy_version

  tags = var.tags
}
