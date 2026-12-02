<h2 align="center">
  <a href="https://nullplatform.com" target="_blank">
    <img height="100" alt="nullplatform" src="https://nullplatform.com/favicon/android-chrome-192x192.png" />
  </a>
  <br><br>
  Nullplatform Tofu modules
  <br>
</h2>

Shared **OpenTofu / Terraform** modules used by nullplatform to standardize and reuse infrastructure across cloud providers and the nullplatform control plane.

## Repository structure

```
infrastructure/
├── aws/        # AWS modules (EKS, VPC, IAM, ALB, ACM, ...)
├── azure/      # Azure modules (AKS, VNet, ACR, DNS, ...)
├── gcp/        # GCP modules (GKE, VPC, Cloud DNS, ...)
├── oci/        # OCI modules (OKE, VCN, ...)
└── commons/    # Cloud-agnostic modules (cert-manager, external-dns, istio, prometheus)

nullplatform/   # Nullplatform control-plane modules (agent, api_key, scope_definition, ...)
```

Each module has its own `README.md` documenting inputs, outputs, and usage.

## Usage

Reference any module via its Git source, pinned to a release tag:

```hcl
module "vpc" {
  source = "git::https://github.com/nullplatform/tofu-modules.git//infrastructure/aws/vpc?ref=v6.19.1"

  # module inputs ...
}
```

Then:

```bash
tofu init
tofu plan
tofu apply
```

See the [latest releases](https://github.com/nullplatform/tofu-modules/releases) for available versions.

Several modules require you to pin a chart version, an image tag or a git ref, with no
default. **[VERSIONS.md](VERSIONS.md) lists every one of them with its current value and a
ready-to-paste block** — read it before your first apply rather than hunting the numbers down
one variable at a time.

## Versioning

Releases follow [Semantic Versioning](https://semver.org/) and are automated via [release-please](https://github.com/googleapis/release-please). See [CHANGELOG.md](CHANGELOG.md) for the full release history.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md): branch names, commit messages, hand-written module READMEs and the checks
a pull request must pass, each with the command that checks it locally.
