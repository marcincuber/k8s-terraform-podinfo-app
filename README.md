# k8s-terraform-podinfo-app

This is a simple allocation deployed to AWS EKS using Terraform. All parts of the setup are terraformed.

### Terraform
All templates located under `/terraform`

### List of improvements:
- updated provider versions and required providers
- version locking added to tf modules
- Multi-AZ managed node groups with min 3 nodes (1 per Availability zone)
- Rolling update strategy, multi-replica Podinfo deployment
- Liveness/readiness probes
- PodDisruptionBudget to always have two pods available
- Horizontal Pod Autoscaler implemented which requires metrics-server implemented via eks addon
- ALB backed ingress

High Availability architecture for the app. Route53 entry not implemented in my terraform
                Route53 (optional)
                       │
                ┌──────▼──────┐
                │   ALB       │  (multi‑AZ)
                └──────┬──────┘
                       │
        ┌──────────────┼──────────────┐
        │              │              │
   EKS Worker AZ‑A  EKS Worker AZ‑B  EKS Worker AZ‑C
        │              │              │
     Podinfo         Podinfo         Podinfo
     (Replica)       (Replica)       (Replica)

### Resulting Availability Guarantees
- Survives single node failure
- Survives single AZ failure
- Zero‑downtime deployments
- Safe node upgrades & scaling events
- Automatic traffic scaling

### Summary of Design Decisions
- Managed services first (EKS, ALB) to reduce operational risk
- Redundancy at every layer (AZ, node, pod)
- Kubernetes‑native protections through the use of PDB, probes, rolling updates
- Terraform implementation for reproducibility