# 1. Application para as CRDs (Sync Wave -2)
resource "argocd_application" "toolhive_crds_dev" {
  metadata {
    name      = "toolhive-crds-dev"
    namespace = "argocd"
    annotations = {
      "argocd.argoproj.io/sync-wave" = "-2"
    }
  }

  wait = true

  spec {
    project = "default"


    source {
      repo_url        = "https://github.com/sergiomacedo/devops-lab.git"
      path            = "apps/toolhive-crds/chart"
      target_revision = "HEAD"
      helm {
        value_files = ["../dev/values.yaml"]
      }
    }

    destination {
      server    = "https://kubernetes.default.svc"
      namespace = "toolhive-system"
    }

    sync_policy {
      automated {
        prune     = false
        self_heal = true
      }

      sync_options = [
        "CreateNamespace=true",
        "ServerSideApply=true"
      ]
    }
  }
}

# 2. Application para o Operador (Sync Wave -1)
resource "argocd_application" "toolhive_operator_dev" {
  depends_on = [argocd_application.toolhive_crds_dev]

  metadata {
    name      = "toolhive-operator-dev"
    namespace = "argocd"
    annotations = {
      "argocd.argoproj.io/sync-wave" = "-1"
    }
  }

  wait = true

  spec {
    project = "default"


    source {
      repo_url        = "https://github.com/sergiomacedo/devops-lab.git"
      path            = "apps/toolhive-operator/chart"
      target_revision = "HEAD"
      helm {
        value_files  = ["../dev/values.yaml"]
        release_name = "toolhive-operator"
        values = yamlencode({
          crds = {
            install = false
          }
        })
      }
    }

    destination {
      server    = "https://kubernetes.default.svc"
      namespace = "toolhive-system"
    }

    sync_policy {
      automated {
        prune     = true
        self_heal = true
      }

      sync_options = [
        "CreateNamespace=true"
      ]
    }
  }
}
