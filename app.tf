resource "kubernetes_namespace" "app" {
  metadata {
    name = "${var.project_name}-app"
    labels = {
      environment = var.environment
      cost-center = var.cost_center
    }
  }

  depends_on = [module.eks]
}

resource "kubernetes_deployment" "app" {
  metadata {
    name      = "${var.project_name}-app"
    namespace = kubernetes_namespace.app.metadata[0].name
    labels    = { app = var.project_name }
  }

  spec {
    replicas = 2

    selector {
      match_labels = { app = var.project_name }
    }

    template {
      metadata {
        labels = { app = var.project_name }
      }

      spec {
        container {
          name  = "app"
          image = var.app_image

          port {
            container_port = 80
          }

          resources {
            requests = {
              cpu    = "100m"
              memory = "128Mi"
            }
            limits = {
              cpu    = "250m"
              memory = "256Mi"
            }
          }
        }
      }
    }
  }
}

resource "kubernetes_service" "app" {
  metadata {
    name      = "${var.project_name}-svc"
    namespace = kubernetes_namespace.app.metadata[0].name
  }

  spec {
    selector = { app = var.project_name }

    port {
      port        = 80
      target_port = 80
    }

    # Internal-only by default. No public ingress on data-tier resources
    # is a governance policy for this environment; this app-tier LB is
    # intentionally kept internal too until a policy explicitly opens it.
    type = "ClusterIP"
  }
}
