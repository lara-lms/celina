resource "kubernetes_persistent_volume_claim" "celina_backend_database_pvc" {
  metadata {
    name = "${var.app_name}-pvc"
  }

  spec {
    resources {
      requests = {
        storage = "8Gi"
      }
    }
    storage_class_name = "local-path"
    # volume_mode = "Filesystem"
    access_modes = [ "ReadWriteOnce" ]
  }
}

resource "kubernetes_secret" "celina_backend_database_secret" {
  metadata {
    name = "${var.app_name}-postgres-secret"
  }

  data = {
    password = var.db_password
  }

  type = "Opaque"
}

resource "kubernetes_deployment" "celina_backend_database_deployment" {
  metadata {
    name = "${var.app_name}-postgres"
  }

  spec {
    replicas = 1

    selector {
      match_labels = {
        app = "${var.app_name}-postgres"
      }
    }

    template {
      metadata {
        labels = {
          app = "${var.app_name}-postgres"
        }
      }

      spec {
        volume {
          name = "${var.app_name}-storage"
          persistent_volume_claim {
            claim_name =  "${var.app_name}-pvc"
          }
        }

        container {
          name = "celina-postgres"
          image = "bitnami/postgresql:17"
          
          port {
            container_port = 5432
          }

          volume_mount {
            name = "${var.app_name}-storage"
            mount_path = "/bitnami/postgresql"
          }

          env {
            name = "POSTGRESQL_USERNAME"
            value = "celina"
          }
          env {
            name = "POSTGRESQL_DATABASE"
            value = "celina"
          }
          env {
            name = "POSTGRESQL_PASSWORD"
            value_from {
              secret_key_ref {
                name = kubernetes_secret.celina_backend_database_secret.metadata[0].name
                key = "password"
              }
            }
          }
        }
      }
    }
  }
}

resource "kubernetes_service" "celina_backend_database_service" {
  depends_on = [ kubernetes_deployment.celina_backend_database_deployment ]
  metadata {
    name = "${var.app_name}-postgres"
  }

  spec {
    type = "ClusterIP"
    selector = {
      app = "${var.app_name}-postgres"
    }

    port {
      port = 5432
      target_port = 5432
    }
  }
}
