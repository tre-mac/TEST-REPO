mock_provider "aws" {}               # use a pretend AWS; {} means no extra settings

variables {                          # answers to the questions in variables.tf
  bucket_name = "plan-test-bucket"   # the name both tests use
}

run "uses_the_given_name" {          # test 1; the label is the test's name
  command = plan                     # preview only, build nothing

  assert {                           # "check that this is true"
    condition     = aws_s3_bucket.this.bucket == "plan-test-bucket"  # is the bucket's name the one we gave?
    error_message = "The bucket name should match bucket_name."      # shown if the answer is no
  }
}

run "blocks_public_access" {         # test 2
  command = plan                     # preview only again

  assert {
    condition = alltrue([            # are ALL the items in this list true?
      aws_s3_bucket_public_access_block.this.block_public_acls,        # setting 1
      aws_s3_bucket_public_access_block.this.block_public_policy,      # setting 2
      aws_s3_bucket_public_access_block.this.ignore_public_acls,       # setting 3
      aws_s3_bucket_public_access_block.this.restrict_public_buckets,  # setting 4
    ])
    error_message = "All four public access settings should be true."  # shown if any is false
  }
}

run "enables_bucket_versioning" {
  command = plan

  assert {
    condition     = aws_s3_bucket_versioning.this.versioning_configuration[0].status == "Enabled"
    error_message = "S3 bucket versioning should be enabled."
  }
}