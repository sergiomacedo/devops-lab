# ArgoCD Configuration

ArgoCD and Flux are the two main tools for deploying applications following the GitOps approach. ArgoCD is better suited when developers need access to their applications details and you can't provide direct cluster access to them.

## Retrieving Credentials and Access Information

Follow the steps below to retrieve the default administrator password and configure the ArgoCD provider.

### 1. Retrieve Default Admin Password

Execute the following command to retrieve the initial administrator password. If the command does not return a value immediately, wait a few seconds and repeat it until the password is displayed:

```bash
kubectl -n argocd get secret argocd-initial-admin-secret \
  -o jsonpath="{.data.password}" | base64 -d; echo
```

### 2. Accessing the Interface

Access the ArgoCD interface in a web browser at `https://argocd.local`. Use the following credentials for the initial login:

- **Username:** `admin`
- **Password:** The password retrieved in Step 1.

> **Important:** In a production environment, for security reasons, you must change the administrator password immediately after your first successful login.

### 3. Obtaining the API Key

After logging in as `admin`, open **Settings -> Accounts**, select the `devops-lab` account created in [argocd.tf](../k8s-platform/argocd.tf), and generate a new token.

### 4. Configuring the provider in `tf_config.tf`

```hcl
provider "argocd" {
  server_addr = "argocd.local"
  auth_token  = "ApiToken from Step 3"
}
```

In production, this token should be available to Atlantis or another CI/CD tool used to provision and manage the infrastructure.

## Managing Applications in ArgoCD

There are two approaches to configuring application management in a production environment:

- Each application in ArgoCD points to its own repository and retrieves all of its configuration from that repository.
- All application configurations, including Helm `values.yaml` files, are stored in a single repository.

The first approach is better to give developer teams autonomy, but ArgoCD has historically encountered scaling problems when more than 50 applications point to different repositories. The second approach is more stable as the number of applications grows, but it is more complex to configure reliably, especially when updating application image versions.

In this laboratory we'll follow the second approach, adding the values for each application under directory `apps/` in this same repository.

This ArgoCD instance is configured to work with the provisioned Kubernetes cluster. Consult the ArgoCD documentation to learn how to connect additional clusters.

## ArgoCD `Application` resources created

The following ArgoCD `Application` resources are created with the ArgoCD Terraform provider:

- **`sample-nginx-dev`**: deploys the simple nginx application.
- **`toolhive-crds-dev`**: deploys ToolHive's CRDs.
- **`toolhive-operator-dev`**: deploys the ToolHive operator.
- **`aws_mcp_dev`**: deploys a MCP for AWS API and aws-cli commands.
- **`kubernetes_mcp_dev`**: deploys a MCP to interact with the cluster.
- **`vmcp_dev`**: deploys a MCP gateway to expose both MCPs with a single endpoint


The source for all these applications is inside this same repository: each resource points to its Helm chart under the `devops-lab/apps` directory.
