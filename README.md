# eks-simple-app

A minimal, working Terraform stack that stands up an EKS cluster on AWS and
deploys a simple demo app to it. Built to act as the "existing PE-owned
Terraform module" you bring into StackGen for the Producer/Consumer demo.

## What it creates

- VPC (2 AZs, public + private subnets, single NAT gateway) via
  `terraform-aws-modules/vpc/aws`
- EKS cluster + managed node group (2x t3.medium) via
  `terraform-aws-modules/eks/aws`
- A demo app (`nginxdemos/hello`) deployed as a Kubernetes Deployment +
  ClusterIP Service in its own namespace

## Structure

```
versions.tf   - provider requirements + provider config (aws, kubernetes)
variables.tf  - all inputs, sane defaults
vpc.tf        - networking + common tags/locals
eks.tf        - EKS cluster + node group
app.tf        - namespace, deployment, service for the demo app
outputs.tf    - cluster name/endpoint, kubectl config command
```

## Usage

```bash
terraform init
terraform plan
terraform apply

# once applied
aws eks update-kubeconfig --region us-east-1 --name ledger-demo
kubectl get pods -n ledger-demo-app
```

Default region is `us-east-1`; override with `-var="aws_region=..."` or a
`terraform.tfvars` file.

## Notes for the StackGen demo

- **Tags** (`Project`, `Environment`, `CostCenter`, `ManagedBy`) are applied
  via `local.common_tags` — this is your hook for the cost-allocation
  tagging policy. It's currently just a convention baked into the module;
  the point of the demo is showing StackGen *enforcing* it rather than
  trusting every future PR to remember it.
- **Networking is intentionally private-by-default**: node group runs in
  private subnets, the app Service is `ClusterIP` (no public ingress). This
  gives you a clean "before" state to show a governance policy either
  confirming compliance or catching a drift/violation if someone flips it
  to a `LoadBalancer` type later.
- This stack does **not** include a database — that's deliberate. The
  ledger's Aurora/RDS PostgreSQL tier and the on-prem migration path should
  be modeled as a separate module/AppStack, since in the real scenario
  that's owned by a different workstream (DB migration vs. app platform)
  and StackGen would manage them as distinct, independently versioned
  components.
- I was not able to run `terraform validate`/`init` in this environment (no
  network access on my end) — run `terraform init && terraform validate`
  yourself before you rely on this for a live demo, and skim through the
  files once so you can speak to every resource if asked.
