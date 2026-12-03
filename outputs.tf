# ── Cluster ────────────────────────────────────────────────────────────────────

output "cluster_name" {
  description = "Nome do cluster EKS"
  value       = module.eks.cluster_name
}

output "cluster_endpoint" {
  description = "Endpoint da API do cluster"
  value       = module.eks.cluster_endpoint
}

output "cluster_version" {
  description = "Versão do Kubernetes"
  value       = data.aws_eks_cluster.main.version
}

output "cluster_arn" {
  description = "ARN do cluster EKS"
  value       = data.aws_eks_cluster.main.arn
}

output "cluster_security_group_id" {
  description = "ID do security group do cluster"
  value       = local.cluster_security_group_id
}

# ── OIDC ───────────────────────────────────────────────────────────────────────

output "oidc_provider_arn" {
  description = "ARN do OIDC provider (para criar IRSA roles)"
  value       = aws_iam_openid_connect_provider.eks.arn
}

# ── IAM ────────────────────────────────────────────────────────────────────────

output "node_role_arn" {
  description = "ARN da IAM role dos worker nodes (node group e Karpenter)"
  value       = module.eks.node_group_role_arn
}

output "karpenter_role_arn" {
  description = "ARN da IAM role do controller do Karpenter"
  value       = aws_iam_role.karpenter.arn
}

output "karpenter_queue_name" {
  description = "Fila SQS de interrupções do Karpenter"
  value       = aws_sqs_queue.karpenter.name
}
