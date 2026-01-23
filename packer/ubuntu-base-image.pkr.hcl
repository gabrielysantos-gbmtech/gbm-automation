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
  default = "ubuntu-24-base-image"
}

variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
}

variable "access_key" {
  type    = string
}

variable "secret_key" {
  type    = string
}

source "amazon-ebs" "ubuntu" {
  ami_name      = var.ami_name
  instance_type = "t3.micro"
  access_key    = var.access_key
  secret_key    = var.secret_key 
  region        = "us-east-1"
  source_ami_filter {
    filters = {
      name                = "ubuntu/images/*ubuntu-noble-24.04-amd64-server-*"
      root-device-type    = "ebs"
      virtualization-type = "hvm"
    }
    most_recent = true
    owners      = ["099720109477"]
  }

  ssh_username = "ubuntu"
}

build {
  name = "learn-packer"
  sources = [
    "source.amazon-ebs.ubuntu"
  ]

  provisioner "shell" { //install ansible
    inline = [
      "sudo apt-get update",
      "sudo apt-get install software-properties-common -y",
      "sudo apt-add-repository ppa:ansible/ansible -y",
      "sudo apt-get update",
      "sudo apt-get install ansible -y",
      "ls",
      "ls -a",
      "pwd"
    ]
  }

  provisioner "ansible-local" { // provisioner "ansible-local" to run playbook
    playbook_file = "../ansible/base_image.yml"
    role_paths    = ["../ansible/roles/libs"]
  }

}
