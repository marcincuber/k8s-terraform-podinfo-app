resource "kubernetes_namespace" "podinfo" {
  metadata {
    name = "podinfo"
  }
  depends_on = [
    module.eks_cluster_eu
  ]
}

resource "kubernetes_deployment" "podinfo" {
  metadata {
    name      = "podinfo"
    namespace = kubernetes_namespace.podinfo.metadata.0.name
    labels    = { app = "podinfo" }
  }

  spec {
    replicas = 3

    strategy {
      type = "RollingUpdate"
      rolling_update {
        max_unavailable = 0
        max_surge       = 1
      }
    }

    selector {
      match_labels = { app = "podinfo" }
    }

    template {
      metadata {
        labels = { app = "podinfo" }
      }

      spec {
        termination_grace_period_seconds = 30

        container {
          name  = "podinfopod"
          image = "ghcr.io/stefanprodan/podinfo:6.1.6"

          resources {
            requests = {
              cpu    = "200m"
              memory = "256Mi"
            }
            limits = {
              memory = "256Mi"
            }
          }

          liveness_probe {
            http_get {
              path = "/healthz"
              port = 9898
            }
            initial_delay_seconds = 10
            period_seconds        = 10
          }

          readiness_probe {
            http_get {
              path = "/readyz"
              port = 9898
            }
            initial_delay_seconds = 5
            period_seconds        = 5
          }
        }

        topology_spread_constraint {
          max_skew           = 1
          topology_key       = "topology.kubernetes.io/zone"
          when_unsatisfiable = "ScheduleAnyway"
          label_selector {
            match_labels = { app = "podinfo" }
          }
        }
      }
    }
  }
}

resource "kubernetes_service_v1" "podinfo" {
  metadata {
    name      = "podinfo"
    namespace = kubernetes_namespace.podinfo.metadata.0.name

    labels = {
      app = "podinfo"
    }
  }

  spec {
    selector = {
      app = "podinfo"
    }

    port {
      name        = "http"
      port        = 9898
      target_port = 9898
      protocol    = "TCP"
    }

    type = "ClusterIP"

    session_affinity = "None"
  }
}


resource "kubernetes_pod_disruption_budget_v1" "podinfo" {
  metadata {
    name      = "podinfo-pdb"
    namespace = kubernetes_namespace.podinfo.metadata.0.name
  }

  spec {
    min_available = 2

    selector {
      match_labels = { app = "podinfo" }
    }
  }
}

resource "kubernetes_horizontal_pod_autoscaler_v2" "podinfo" {
  metadata {
    name      = "podinfo-hpa"
    namespace = kubernetes_namespace.podinfo.metadata.0.name
  }

  spec {
    min_replicas = 3
    max_replicas = 10

    scale_target_ref {
      kind = "Deployment"
      name = kubernetes_deployment.podinfo.metadata[0].name
    }

    metric {
      type = "Resource"
      resource {
        name = "cpu"
        target {
          type                = "Utilization"
          average_utilization = 70
        }
      }
    }
  }
}

resource "kubernetes_ingress_v1" "podinfo" {
  metadata {
    name      = "podinfo"
    namespace = kubernetes_namespace.podinfo.metadata.0.name

    annotations = {
      "kubernetes.io/ingress.class"           = "alb"
      "alb.ingress.kubernetes.io/scheme"      = "internet-facing"
      "alb.ingress.kubernetes.io/target-type" = "ip"
    }
  }

  spec {
    rule {
      http {
        path {
          path = "/"
          backend {
            service {
              name = kubernetes_service_v1.podinfo.metadata[0].name
              port { number = 9898 }
            }
          }
        }
      }
    }
  }
}
