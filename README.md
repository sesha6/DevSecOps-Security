# DevSecOps Security Automation

A sample GitHub Actions pipeline demonstrating security checks before publishing a container image.

## Pipeline
Checkout -> Python dependency install -> unit tests -> Bandit source scan -> Trivy filesystem scan -> Docker build -> Trivy image scan.

## Safety
The workflow builds an image locally in the GitHub-hosted runner; it does not push to a registry. Pin third-party actions to reviewed commit SHAs for hardened production use. Review findings rather than blindly suppressing them.
