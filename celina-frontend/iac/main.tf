provider "kubernetes" {
  config_path = "C:/Users/alanb/.kube/config/k3s.yaml"
}

resource "kubernetes_service" "celina_frontend_service" {
  metadata {
    name = var.app_name
  }

  spec {
    type = "ClusterIP"
    selector = {
      app = var.app_name
    }

    port {
      port = 5173
      target_port = var.app_container_port
    }
  }
}

resource "kubernetes_deployment" "celina_frontend_deployment" {
  metadata {
    name = var.app_name
    labels = {
      app = var.app_name
    }
  }

  spec {
    replicas = var.total_replicas

    selector {
      match_labels = {
        app = var.app_name
      }
    }

    template {
      metadata {
        labels = {
          app = var.app_name
        }
      }

      spec {
        container {
          name = var.app_name
          image = "${var.docker_repository_name}/${var.app_name}:latest"

          port {
            container_port = var.app_container_port
          }

          env {
            name = "VITE_CELINA_API"
            value = var.celina_backend_api_url
          }
        }
      }
    }
  }
}

resource "kubernetes_ingress_v1" "celina_frontend_ingress" {
  metadata {
    name      = "${var.app_name}-ingress"
    annotations = {
      "kubernetes.io/ingress.class" = "traefik"
    }
  }

  spec {
    ingress_class_name = "traefik"

    rule {
      host = var.domain_name

      http {
        path {
          path     = "/"
          path_type = "Prefix"
          backend {
            service {
              name = kubernetes_service.celina_frontend_service.metadata[0].name
              port {
                number = 5173
              }
            }
          }
        }
      }
    }
  }
}
