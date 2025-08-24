resource "aws_iam_role" "this" {
  name               = var.name
  assume_role_policy = var.assume_role_policy

  tags = merge(
    {
      Name = var.name
    },
    var.tags
  )
}

resource "aws_iam_role_policy_attachment" "this" {
  for_each   = toset(var.policy_arns)
  role       = aws_iam_role.this.name
  policy_arn = each.value
}

resource "aws_iam_policy" "this" {
  count       = var.create_inline_policy ? 1 : 0
  name        = "${var.name}-inline-policy"
  policy      = var.inline_policy
  description = "Política inline para a role ${var.name}"
}

resource "aws_iam_role_policy_attachment" "inline_policy_attachment" {
  count      = var.create_inline_policy ? 1 : 0
  role       = aws_iam_role.this.name
  policy_arn = aws_iam_policy.this[0].arn
}

