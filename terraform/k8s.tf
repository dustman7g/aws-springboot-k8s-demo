# Fetch cluster metadata and auth token
data "aws_eks_cluster" "cluster" {
  name = module.eks.cluster_id
}

data "aws_eks_cluster_auth" "cluster" {
  name = module.eks.cluster_id
}

# Kubernetes provider
provider "kubernetes" {
  host                   = data.aws_eks_cluster.cluster.endpoint
  cluster_ca_certificate = base64decode(data.aws_eks_cluster.cluster.certificate_authority[0].data)
  token                  = data.aws_eks_cluster_auth.cluster.token
}

# Spring Boot Deployment
resource "kubernetes_deployment" "springboot" {
  metadata {
    name = "springboot"
  }

  spec {
    replicas = 2

    selector {
      match_labels = {
        app = "springboot"
      }
    }

    template {
      metadata {
        labels = {
          app = "springboot"
        }
      }

      spec {
        container {
          name  = "springboot"
          image = "<ECR-IMAGE-URL>:latest"  # replace with your ECR URL

          port {
            container_port = 8080
          }

          env {
            name  = "SPRING_DATASOURCE_URL"
            value = "jdbc:postgresql://${aws_db_instance.postgres.endpoint}:5432/${var.project_name}"
          }

          env {
            name  = "SPRING_DATASOURCE_USERNAME"
            value = var.db_username
          }

          env {
            name  = "SPRING_DATASOURCE_PASSWORD"
            value = var.db_password
          }
        }
      }
    }
  }
}

# Spring Boot Service
resource "kubernetes_service" "springboot" {
  metadata {
    name = "springboot-service"
  }

  spec {
    selector = {
      app = "springboot"
    }
    type = "LoadBalancer"

    port {
      port        = 80
      target_port = 8080
    }
  }
}