output "ecr_repo_url" {
  value = aws_ecr_repository.springboot.repository_url
}

output "db_endpoint" {
  value = aws_db_instance.postgres.endpoint
}

output "eks_cluster_name" {
  value = module.eks.cluster_id
}

output "springboot_service_url" {
  value = kubernetes_service.springboot.status[0].load_balancer[0].ingress[0].hostname
}
