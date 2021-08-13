locals {
  total_node_pool_count = sum([var.webservice_node_pool_count, var.sidekiq_node_pool_count, var.supporting_node_pool_count])
}

# Cluster

resource "aws_eks_cluster" "gitlab_cluster" {
  count = min(local.total_node_pool_count, 1)

  name = var.prefix
  role_arn = aws_iam_role.gitlab_eks_role[0].arn

  vpc_config {
    subnet_ids = coalesce(local.subnet_ids, local.default_subnet_ids)

    security_group_ids = [
      aws_security_group.gitlab_internal_networking.id,
    ]
  }

  tags = {
    gitlab_node_prefix = var.prefix
    gitlab_node_type = "gitlab-cluster"
  }

  depends_on = [
    aws_iam_role_policy_attachment.AmazonEKSClusterPolicy,
    aws_iam_role_policy_attachment.AmazonEKSVPCResourceController,
  ]
}

// # HACK HACK HACK HACK
// # See https://docs.aws.amazon.com/eks/latest/userguide/add-user-role.html

data "aws_eks_cluster" "gitlab_cluster" {
  name = var.prefix
  depends_on = [aws_eks_cluster.gitlab_cluster]
}

data "aws_eks_cluster_auth" "gitlab_cluster" {
  name = var.prefix
  depends_on = [aws_eks_cluster.gitlab_cluster]
}

provider "kubernetes" {
  host                   = data.aws_eks_cluster.gitlab_cluster.endpoint
  cluster_ca_certificate = base64decode(data.aws_eks_cluster.gitlab_cluster.certificate_authority[0].data)
  token                  = data.aws_eks_cluster_auth.gitlab_cluster.token
  // load_config_file       = false
}

data "aws_caller_identity" "current" {}

resource "kubernetes_config_map" "aws_auth" {
  # NOTE: this is AWS only
  count      = 1
  depends_on = [aws_eks_cluster.gitlab_cluster]

  metadata {
    name      = "aws-auth"
    namespace = "kube-system"
  }

  # SECURITY CHECK: should we allow system:masters here?
  # WHAT SHOULD THE USERNAME BE?
  data = {
    // AWS IAM Authenticator does not permit a path in the role ARN used in the configuration map. Therefore, before you specify rolearn, remove the path.
    // For example, change arn:aws:iam::<123456789012>:role/<team>/<developers>/<eks-admin> to arn:aws:iam::<123456789012>:role/<eks-admin>.
    // https://docs.aws.amazon.com/eks/latest/userguide/troubleshooting_iam.html#security-iam-troubleshoot-ConfigMap
    mapRoles = yamlencode(
        [{
          rolearn  = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/configuration_ansible@${var.prefix}"
          username = "gitlab_dedicated:${var.prefix}:{{SessionName}}"
          groups   = [
            "system:masters"
          ]
        }]
    )
    mapUsers    = yamlencode([])
    mapAccounts = yamlencode([])
  }

  lifecycle {
    # Other processes will update this configmap, but sure
    # not to overwrite them
    ignore_changes = [data]
  }
}

# Node Pools

resource "aws_eks_node_group" "gitlab_webservice_pool" {
  count = min(var.webservice_node_pool_count, 1)

  cluster_name = aws_eks_cluster.gitlab_cluster[count.index].name
  node_group_name = "gitlab_webservice_pool"
  node_role_arn = aws_iam_role.gitlab_eks_node_role[0].arn
  subnet_ids = coalesce(local.subnet_ids, local.default_subnet_ids)
  instance_types = [var.webservice_node_pool_instance_type]
  disk_size = var.webservice_node_pool_disk_size

  scaling_config {
    desired_size = var.webservice_node_pool_count
    max_size = var.webservice_node_pool_count
    min_size = var.webservice_node_pool_count
  }

  labels = {
    workload = "webservice"
  }

  depends_on = [
    kubernetes_config_map.aws_auth,
    aws_iam_role_policy_attachment.AmazonEKSWorkerNodePolicy,
    aws_iam_role_policy_attachment.AmazonEC2ContainerRegistryReadOnly,
    aws_iam_role.gitlab_addon_vpc_cni_role,
  ]
}

resource "aws_eks_node_group" "gitlab_sidekiq_pool" {
  count = min(var.sidekiq_node_pool_count, 1)

  cluster_name = aws_eks_cluster.gitlab_cluster[count.index].name
  node_group_name = "gitlab_sidekiq_pool"
  node_role_arn = aws_iam_role.gitlab_eks_node_role[0].arn
  subnet_ids = coalesce(local.subnet_ids, local.default_subnet_ids)
  instance_types = [var.sidekiq_node_pool_instance_type]
  disk_size = var.sidekiq_node_pool_disk_size

  scaling_config {
    desired_size = var.sidekiq_node_pool_count
    max_size = var.sidekiq_node_pool_count
    min_size = var.sidekiq_node_pool_count
  }

  labels = {
    workload = "sidekiq"
  }

  depends_on = [
    kubernetes_config_map.aws_auth,
    aws_iam_role_policy_attachment.AmazonEKSWorkerNodePolicy,
    aws_iam_role_policy_attachment.AmazonEC2ContainerRegistryReadOnly,
    aws_iam_role.gitlab_addon_vpc_cni_role,
  ]
}

resource "aws_eks_node_group" "gitlab_supporting_pool" {
  count = min(var.supporting_node_pool_count, 1)

  cluster_name = aws_eks_cluster.gitlab_cluster[count.index].name
  node_group_name = "gitlab_supporting_pool"
  node_role_arn = aws_iam_role.gitlab_eks_node_role[0].arn
  subnet_ids = coalesce(local.subnet_ids, local.default_subnet_ids)
  instance_types = [var.supporting_node_pool_instance_type]
  disk_size = var.supporting_node_pool_disk_size

  scaling_config {
    desired_size = var.supporting_node_pool_count
    max_size = var.supporting_node_pool_count
    min_size = var.supporting_node_pool_count
  }

  labels = {
    workload = "support"
  }

  depends_on = [
    kubernetes_config_map.aws_auth,
    aws_iam_role_policy_attachment.AmazonEKSWorkerNodePolicy,
    aws_iam_role_policy_attachment.AmazonEC2ContainerRegistryReadOnly,
    aws_iam_role.gitlab_addon_vpc_cni_role,
  ]
}

# Roles

resource "aws_iam_role" "gitlab_eks_role" {
  count = min(local.total_node_pool_count, 1)
  name = "${var.prefix}-eks-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action: "sts:AssumeRole"
        Effect: "Allow"
        Principal: {
          Service: "eks.amazonaws.com"
        }
      },
    ]
  })
}

resource "aws_iam_role" "gitlab_eks_node_role" {
  count = min(local.total_node_pool_count, 1)
  name = "${var.prefix}-eks-node-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action: "sts:AssumeRole"
        Effect: "Allow"
        Principal: {
          Service: "ec2.amazonaws.com"
        }
      },
    ]
  })

  depends_on = [
    kubernetes_config_map.aws_auth
  ]
}

# Policies

resource "aws_iam_role_policy_attachment" "AmazonEKSClusterPolicy" {
  count = min(local.total_node_pool_count, 1)
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
  role = aws_iam_role.gitlab_eks_role[0].name
}

resource "aws_iam_role_policy_attachment" "AmazonEKSVPCResourceController" {
  count = min(local.total_node_pool_count, 1)
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSVPCResourceController"
  role = aws_iam_role.gitlab_eks_role[0].name
}

resource "aws_iam_role_policy_attachment" "AmazonEKSWorkerNodePolicy" {
  count = min(local.total_node_pool_count, 1)
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
  role = aws_iam_role.gitlab_eks_node_role[0].name

  depends_on = [
    kubernetes_config_map.aws_auth
  ]
}

resource "aws_iam_role_policy_attachment" "AmazonEC2ContainerRegistryReadOnly" {
  count = min(local.total_node_pool_count, 1)
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
  role = aws_iam_role.gitlab_eks_node_role[0].name
}

# Addons

resource "aws_eks_addon" "kube-proxy" {
  count = min(local.total_node_pool_count, 1)

  cluster_name = aws_eks_cluster.gitlab_cluster[count.index].name
  addon_name = "kube-proxy"

  depends_on = [
    kubernetes_config_map.aws_auth
  ]
}

resource "aws_eks_addon" "coredns" {
  count = min(local.total_node_pool_count, 1)

  cluster_name = aws_eks_cluster.gitlab_cluster[count.index].name
  addon_name = "coredns"

  depends_on = [
    kubernetes_config_map.aws_auth
  ]
}

## vpc-cni Addon

resource "aws_eks_addon" "vpc_cni" {
  count = min(local.total_node_pool_count, 1)

  cluster_name = aws_eks_cluster.gitlab_cluster[count.index].name
  addon_name = "vpc-cni"
  service_account_role_arn = aws_iam_role.gitlab_addon_vpc_cni_role[count.index].arn

  depends_on = [
    kubernetes_config_map.aws_auth
  ]
}

data "tls_certificate" "gitlab_cluster_oidc" {
  count = min(local.total_node_pool_count, 1)

  url = aws_eks_cluster.gitlab_cluster[count.index].identity[0].oidc[0].issuer
}

resource "aws_iam_openid_connect_provider" "gitlab_cluster_openid" {
  count = min(local.total_node_pool_count, 1)

  client_id_list = ["sts.amazonaws.com"]
  thumbprint_list = [data.tls_certificate.gitlab_cluster_oidc[count.index].certificates[0].sha1_fingerprint]
  url = aws_eks_cluster.gitlab_cluster[count.index].identity[0].oidc[0].issuer
}

data "aws_iam_policy_document" "assume_role_policy" {
  count = min(local.total_node_pool_count, 1)

  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]
    effect  = "Allow"

    condition {
      test = "StringEquals"
      variable = "${replace(aws_iam_openid_connect_provider.gitlab_cluster_openid[count.index].url, "https://", "")}:sub"
      values = ["system:serviceaccount:kube-system:aws-node"]
    }

    principals {
      identifiers = [aws_iam_openid_connect_provider.gitlab_cluster_openid[count.index].arn]
      type = "Federated"
    }
  }
}

resource "aws_iam_role" "gitlab_addon_vpc_cni_role" {
  count = min(local.total_node_pool_count, 1)

  assume_role_policy = data.aws_iam_policy_document.assume_role_policy[count.index].json
  name = "${var.prefix}-gitlab_addon_vpc_cni_role"
}

resource "aws_iam_role_policy_attachment" "gitlab_addon_vpc_cni_policy" {
  count = min(local.total_node_pool_count, 1)

  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
  role = aws_iam_role.gitlab_addon_vpc_cni_role[count.index].name
}
