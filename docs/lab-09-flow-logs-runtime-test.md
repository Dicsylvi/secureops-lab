# Lab 09 — VPC Flow Logs Runtime Test

> **Documentation scope:** Traffic delivery status was observed; an actual `REJECT` flow record was **not** demonstrated.

## VPC Flow Logs — Runtime Validation

Deployed a temporary Amazon Linux 2023 EC2 instance in the private subnet to investigate VPC Flow Logs delivery and security group enforcement.

### Test Configuration

\- Instance type: `t3a.micro`

\- Subnet: `secureops-private-a`

\- Private IP: `10.20.11.39`

\- Public IPv4: None

\- Security group: `secureops-isolated-sg`

\- Root storage: 8 GiB encrypted gp3, configured for deletion on termination

The instance was configured to attempt outbound UDP traffic to `10.20.12.250:9999`.

### Validation Results

\- AWS reported the VPC Flow Log as `ACTIVE` with delivery status `SUCCESS`.

\- CloudWatch created log stream `<FLOW_LOG_STREAM_NAME>`.

\- A `NODATA` record was delivered, confirming delivery of Flow Logs status data.

\- No matching `REJECT` record was found.

\- EC2 console output showed cloud-init entering its final stage and subsequently receiving SIGTERM during shutdown.

**Outcome:** Flow Log delivery was verified. Packet-level traffic reporting and security group rejection were not demonstrated.

### Resource Cleanup

The temporary EC2 instance `<TEST_INSTANCE_ID>` was terminated through Terraform.

AWS confirmed that root EBS volume `<TEST_VOLUME_ID>` no longer exists.

A subsequent `terraform plan` reported no infrastructure drift.

### Follow-up

A future connectivity test should capture explicit startup-script execution evidence and allow sufficient time for CloudWatch Flow Log aggregation and delivery before shutting down the test workload.
