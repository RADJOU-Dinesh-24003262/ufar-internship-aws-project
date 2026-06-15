packer {
  required_plugins {
    amazon = {
      version = ">= 1.2.0"
      source  = "github.com/hashicorp/amazon"
    }
  }
}

source "amazon-ebs" "jupyter" {
  region        = "eu-north-1"
  instance_type = "t3.micro"

  source_ami_filter {
    filters = {
      name                = "ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"
      root-device-type    = "ebs"
      virtualization-type = "hvm"
    }

    owners      = ["099720109477"]
    most_recent = true
  }

  ssh_username = "ubuntu"

  ami_name = "jupyter-{{timestamp}}"
}

build {
  sources = ["source.amazon-ebs.jupyter"]

  provisioner "shell" {
    script = "setup.sh"
  }
}
