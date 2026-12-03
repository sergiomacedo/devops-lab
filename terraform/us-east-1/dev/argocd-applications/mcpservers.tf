resource "argocd_application" "aws_mcp_dev" {
  depends_on = [argocd_application.toolhive_operator_dev]

  metadata {
    name      = "aws-mcp-dev"
    namespace = "argocd"
    annotations = {
      "argocd.argoproj.io/sync-wave" = "0"
    }
  }

  wait = true

  spec {
    project = "default"

    source {
      repo_url        = "https://github.com/sergiomacedo/devops-lab.git"
      path            = "apps/aws-mcp/chart"
      target_revision = "HEAD"
      helm {
        # value_files = ["$values/apps/sample/dev/values.yaml"]
        value_files = ["../dev/values.yaml"]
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

      sync_options = ["CreateNamespace=true"]
    }
  }
}

resource "argocd_application" "kubernetes_mcp_dev" {
  depends_on = [argocd_application.toolhive_operator_dev]

  metadata {
    name      = "kubernetes-mcp-dev"
    namespace = "argocd"
    annotations = {
      "argocd.argoproj.io/sync-wave" = "0"
    }
  }

  wait = true

  spec {
    project = "default"

    source {
      repo_url        = "https://github.com/sergiomacedo/devops-lab.git"
      path            = "apps/kubernetes-mcp/chart"
      target_revision = "HEAD"
      helm {
        # value_files = ["$values/apps/sample/dev/values.yaml"]
        value_files = ["../dev/values.yaml"]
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

      sync_options = ["CreateNamespace=true"]
    }
  }
}
