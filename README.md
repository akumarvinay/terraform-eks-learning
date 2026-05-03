# terraform-eks

Terraform configuration for deploying an AWS EKS cluster using the `terraform-aws-modules/eks/aws` module.

## What this repo does

- Creates an AWS VPC
- Provisions an EKS cluster in that VPC
- Creates a managed node group
- Attaches custom security group rules for EKS worker nodes

## Structure

- `main.tf` - EKS module configuration
- `vpc.tf` - VPC and subnet resources
- `securitygroup_nodes.tf` - custom security group and rules for worker nodes
- `provider.tf` - AWS provider configuration
- `variables.tf` - input variables for the deployment
- `outputs.tf` - useful outputs like cluster endpoint and security group IDs
- `data.tf` - data sources if needed

## Quick start

1. Initialize Terraform:

```bash
terraform init
```

2. Review the plan:

```bash
terraform plan
```

3. Apply the configuration:

```bash
terraform apply
```

4. Destroy resources when done:

```bash
terraform destroy --auto-approve
```

## Important notes

- The EKS module is pinned to version `21.19.0`.
- This setup uses private subnets from the VPC for the cluster.
- If you need `kubectl` access from outside the VPC, enable public EKS endpoint access and whitelist your IP.

## Outputs

The project exposes the following outputs:

- `cluster_security_group_id` - security group attached to the EKS control plane
- `oidc_provider_arn` - IAM OIDC provider ARN
- `cluster_id` - EKS cluster ID
- `cluster_endpoint` - API server endpoint URL

## Troubleshooting / FAQ

### Why does `kubectl get nodes` time out?

If `kubectl` returns an error like:

```text
couldn't get current server API group list: Get "https://...eks.amazonaws.com/api?timeout=32s": dial tcp 10.0.2.54:443: i/o timeout
```

Then the EKS API endpoint is resolving to private VPC addresses such as `10.0.1.166` and `10.0.2.54`.

That means your local machine cannot reach the cluster API because the endpoint is private-only or you are not on a network with access to the VPC.

#### Fix:

- Use VPN/bastion access into the VPC, or
- enable `endpoint_public_access = true` and whitelist your public IP with `endpoint_public_access_cidrs`, or
- run `kubectl` from an instance inside the VPC.

### Why was the security group rule not working?

A common issue is defining the egress rule with the wrong `type`:

```hcl
type = "ingress"
```

For egress rules you must use:

```hcl
type = "egress"
```

### Does the module create a cluster-specific security group?

Yes. The `terraform-aws-modules/eks/aws` module creates the cluster control plane security group automatically unless you override it with `cluster_security_group_id`.

## Git ignore recommendations

This repo uses Terraform state files and local cache, so do not commit the following generated files:

- `.terraform/`
- `*.tfstate`
- `*.tfstate.backup`
- `crash.log`
- override files
- local variable definitions like `*.tfvars`

## Notes

This repo currently includes a local Terraform state file (`terraform.tfstate` and `terraform.tfstate.backup`). For best practice, use a remote backend for production deployments.
