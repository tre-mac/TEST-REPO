## Goal
Enable S3 bucket versioning unconditionally and verify it is enabled.

## Files to change
- `modules/s3-bucket/main.tf`
- `modules/s3-bucket/tests/s3_bucket.tftest.hcl`

## Steps
1. Add an `aws_s3_bucket_versioning` resource for the module’s bucket, with status set to `Enabled`.
2. Add a plan assertion that checks the versioning resource’s status is `Enabled`.

## Tests
Run the existing Terraform test for `modules/s3-bucket` and confirm the new assertion passes.

## Risks
The versioning resource must reference the existing bucket so Terraform orders its creation correctly.

## Status
APPROVED