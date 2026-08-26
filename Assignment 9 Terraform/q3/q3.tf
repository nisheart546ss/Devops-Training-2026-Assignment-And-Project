
# 1. Create IAM User
resource "aws_iam_user" "admin_user" {
  name = "terraform-admin-user"
}

# 2. Attach AdministratorAccess Policy
resource "aws_iam_user_policy_attachment" "admin_access" {
  user       = aws_iam_user.admin_user.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

# 3. Attach EC2FullAccess Policy
resource "aws_iam_user_policy_attachment" "ec2_full_access" {
  user       = aws_iam_user.admin_user.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2FullAccess"
}
