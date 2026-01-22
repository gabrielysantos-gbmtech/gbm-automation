packer {
  required_plugins {
    amazon = {
      version = ">= 1.2.8"
      source  = "github.com/hashicorp/amazon"
    }
    ansible = {
      version = ">= 1.0.3"
      source  = "github.com/hashicorp/ansible"
    }
  }
}

variable "ami_name" {
  type    = string
  default = "packer-build-ami-testing"
}

variable "access_key" {
  type    = string
}

variable "secret_key" {
  type    = string
}

variable "environment" {
  type    = string
}

source "amazon-ebs" "ubuntu" {
  ami_name      = var.ami_name
  instance_type = "t3.small"
  access_key    = var.access_key 
  secret_key    = var.secret_key 
  region        = "us-east-1"
  source_ami = "ami-025519fcd70c2d939"
  iam_instance_profile = "ec2_profile"
  source_ami_filter {
    filters = {
      name                = "ubuntu-24-base-image"
      root-device-type    = "ebs"
      virtualization-type = "hvm"
    }
    most_recent = true
    owners      = ["763446847676"]
  }
  launch_block_device_mappings {
    device_name = "/dev/sda1"
    volume_size = 50
    volume_type = "gp3"
    delete_on_termination = true
  }

  ssh_username = "ubuntu"
}

build {
  name = "learn-packer"
  sources = [
    "source.amazon-ebs.ubuntu"
  ]

  #AMI criada a partir da role libs já vem com ansible instalado

  provisioner "ansible-local" { // provisioner "ansible-local" to run playbook
    playbook_file = "../ansible/apps.yml"
    role_paths    = ["../ansible/roles/pm2_start"]
    extra_arguments = [
      "--extra-vars", "bucket_name=backup-gbm-releases",
      "--extra-vars", "env=${var.environment}",
      "--extra-vars", "download_dest=/home/ubuntu/pm2_deployments"
    ]

  }

}
