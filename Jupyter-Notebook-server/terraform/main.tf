# 1. Définition du provider
provider "aws" {
  region = "eu-north-1"
}

# 2. Récupération automatique de la dernière AMI créée par Packer
data "aws_ami" "jupyter_ami" {
  most_recent = true
  owners       = ["self"]

  filter {
    name   = "name"
    values = ["jupyter-*"]
  }
}

# 3. Security Group
resource "aws_security_group" "jupyter_sg" {
  name        = "jupyter_sg"
  description = "Autoriser SSH et Jupyter"

  ingress {
    description = "SSH depuis Internet"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "JupyterLab"
    from_port   = 8888
    to_port     = 8888
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Trafic sortant"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# 4. Instance EC2
resource "aws_instance" "jupyter_server" {
  ami                    = data.aws_ami.jupyter_ami.id
  instance_type          = "t3.micro"
  vpc_security_group_ids = [aws_security_group.jupyter_sg.id]

  tags = {
    Name = "Jupyter-Notebook-Server"
  }
}

# 5. Affichage des informations utiles
output "adresse_ip_publique" {
  description = "Adresse IP publique du serveur Jupyter"
  value       = aws_instance.jupyter_server.public_ip
}

output "ami_utilisee" {
  description = "AMI utilisée pour créer l'instance"
  value       = data.aws_ami.jupyter_ami.id
}

output "jupyter_url" {
  value = "http://${aws_instance.jupyter_server.public_ip}:8888/lab?token=4f8c0c7a2b9e6d1f3a5b8c9d0e2f7a1b"
}
