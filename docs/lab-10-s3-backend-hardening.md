# Lab 10 — S3 Backend Security Controls

> **Documentation scope:** S3 backend bucket hardening and validation, extracted from the remote-state report.

## S3 Backend Configuration and Object Access Verification

### S3 Backend Configuration

Migrated Terraform state from the local backend to Amazon S3 in `us-east-2`.

The backend uses:

\- **Bucket:** `secureops-lab-tfstate-<ACCOUNT_ID>`

\- **State key:** `aws/01-foundations/terraform.tfstate`

\- **Encryption:** SSE-S3 (`AES256`)

\- **Bucket versioning:** Enabled

\- **Public access:** All four S3 Block Public Access settings enabled

\- **Transport security:** Bucket policy denies insecure HTTP requests from non-AWS-service principals

\- **State locking:** Native S3 locking configured using `use_lockfile = true`

The S3 bucket was created through the AWS Console. Its security configuration and bucket policy were verified through the AWS CLI.

### Access and Locking Validation

Validated S3 `PutObject`, `GetObject`, and `DeleteObject` operations using temporary test objects.

SHA-256 comparison confirmed that the downloaded validation object matched the uploaded file.

Verified S3 conditional object creation using `If-None-Match: *`. A second conditional upload to the same key returned `PreconditionFailed`, demonstrating conflict prevention.

Temporary validation object versions were permanently deleted.
