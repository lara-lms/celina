resource "kubernetes_secret" "celina_backend_secret" {
  metadata {
    name = "${var.app_name}-secret"
  }

  data = {
    db-url = var.db_url
  }

  type = "Opaque"
}

resource "kubernetes_deployment" "celina_backend_deployment" {
  depends_on = [ kubernetes_deployment.celina_backend_database_deployment ]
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
            name = "DB_URL"
            value_from {
              secret_key_ref {
                name = kubernetes_secret.celina_backend_secret.metadata[0].name
                key = "db-url"
              }
            }
          }
        }
      }
    }
  }
}

resource "kubernetes_service" "celina_backend_service" {
  depends_on = [ kubernetes_deployment.celina_backend_database_deployment ]
  metadata {
    name = var.app_name
  }

  spec {
    type = "ClusterIP"
    selector = {
      app = var.app_name
    }

    port {
      port = 4000
      target_port = var.app_container_port
    }
  }
}

resource "kubernetes_ingress_v1" "celina_backend_ingress" {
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
              name = kubernetes_service.celina_backend_service.metadata[0].name
              port {
                number = 4000
              }
            }
          }
        }
      }
    }
  }
}
