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

source "amazon-ebs" "ubuntu" {
  ami_name      = "production"
  instance_type = "t2.micro"
  access_key = ""
  secret_key = ""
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

  # provisioner "file" {
  #   sources = [
  #     "../ansible/playbook.yml", 
  #     "../ansible/roles/libs/tasks/install_nodejs.yml", 
  #     "../ansible/roles/libs/tasks/install_aws_cli.yml", 
  #     "../ansible/roles/libs/tasks/main.yml", 
  #     "../ansible/roles/pm2_start/tasks/s3_latest_object.yml", 
  #     "../ansible/roles/pm2_start/tasks/main.yml"
  #   ]
  #   destination = "/tmp/ansible"
  # }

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
    playbook_file = "../ansible/playbook.yml"
    role_paths   = ["../ansible/roles/libs", "../ansible/roles/pm2_start"]
    extra_arguments = [
      "--extra-vars", "bucket_name=backup-gbm-releases", 
      "--extra-vars", "env=Develop", 
      "--extra-vars", "download_dest=/home/ubuntu/pm2_deployments"
    ]

  }

}
