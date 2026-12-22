# The Gateway reads verified historical files from the staging uploads bucket.
# The copy operator has separate credentials; the runtime must not write here.
resource "aws_iam_role_policy" "historical_media_read" {
  name = "kybern-v2-staging-historical-media-read"
  role = data.aws_iam_role.existing_host.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid      = "ReadStagingHistoricalMedia"
      Effect   = "Allow"
      Action   = "s3:GetObject"
      Resource = "${module.uploads.arn}/legacy-imports/*"
    }]
  })
}
