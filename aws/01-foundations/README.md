# AWS Foundations

The Terraform source in this directory provisions and validates SecureOps Lab's AWS foundations. The long historical write-up was refactored into individual reports in [`../../docs/`](../../docs/). Start at the [repository README](../../README.md) for the evidence index.

## Operational guidance

Run Terraform from this directory using the `secureops-lab` AWS CLI profile, unless explicitly testing a separate role. Terraform uses the configured S3 backend and native lockfile. Do not run Terraform while a manual lockfile test is active.

The live `backend.tf` retains the actual AWS bucket name; the public reports show `<ACCOUNT_ID>` placeholders.
