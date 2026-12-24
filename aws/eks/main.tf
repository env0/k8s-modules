locals {
  managed_node_group_name = "deployment_v2"
}

module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "21.30.2"

  name               = var.cluster_name
  kubernetes_version = var.kubernetes_version

  enable_irsa = true

  enable_cluster_creator_admin_permissions = true

  access_entries = var.cluster_access_entries

  vpc_id     = var.vpc_id
  subnet_ids = var.subnet_ids


  # https://docs.aws.amazon.com/eks/latest/userguide/control-plane-logs.html
  enabled_log_types = ["api", "scheduler", "controllerManager"]

  endpoint_public_access = true

  eks_managed_node_groups = {
    deployment_v2 = {
      name            = "deployment_v2"
      use_name_prefix = false

      min_size     = var.min_capacity
      desired_size = var.min_capacity
      max_size     = var.max_capacity

      update_config = {
        max_unavailable_percentage = 50
      }

      ami_type = "AL2023_x86_64_STANDARD"

      enable_monitoring              = true
      use_latest_ami_release_version = false

      block_device_mappings = {
        xvda = {
          device_name = "/dev/xvda"
          ebs = {
            volume_size           = 50
            volume_type           = "gp3"
            delete_on_termination = true
          }
        }
      }

      metadata_options = {
        http_endpoint               = "enabled"
        http_tokens                 = "required"
        http_put_response_hop_limit = 2
      }

      instance_types = var.instance_types
      capacity_type  = var.capacity_type
    }
  }

  addons = {
    coredns = {
      preserve      = true
      most_recent   = false
      addon_version = var.coredns_version

      timeouts = {
        create = "25m"
        delete = "10m"
      }
    }
    kube-proxy = {
      before_compute = true
      most_recent    = false
      addon_version  = var.kube_proxy_version
    }
    vpc-cni = {
      before_compute       = true
      most_recent          = false
      addon_version        = var.vpc_cni_version
      configuration_values = var.enable_network_policy ? jsonencode({ enableNetworkPolicy = "true" }) : null
    }
  }

  create_kms_key          = false
  enable_kms_key_rotation = false
  encryption_config       = null
}

moved {
  from = module.eks.aws_eks_addon.this["kube-proxy"]
  to   = module.eks.aws_eks_addon.before_compute["kube-proxy"]
}

moved {
  from = module.eks.aws_eks_addon.this["vpc-cni"]
  to   = module.eks.aws_eks_addon.before_compute["vpc-cni"]
}
