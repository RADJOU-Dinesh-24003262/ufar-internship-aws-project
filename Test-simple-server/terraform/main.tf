# 1. Définition du Provider
provider "aws" {
  region = "eu-north-1"
}

# 2. Récupération dynamique de l'AMI créée par Packer
data "aws_ami" "custom_web_ami" {
  most_recent = true
  owners      = ["self"] # Cherche parmi TES images

  filter {
    name   = "name"
    values = ["ubuntu-web-server-*"]
  }
}

# 3. Création du Security Group (Pare-feu)
resource "aws_security_group" "web_sg" {
  name        = "web_sg"
  description = "Autoriser le trafic HTTP et SSH"

  ingress {
    description = "HTTP depuis internet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "SSH depuis internet"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] 
  }

  egress {
    description = "Autoriser tout le trafic sortant"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# 4. Création de l'instance EC2
resource "aws_instance" "web_server" {
  ami                    = data.aws_ami.custom_web_ami.id
  instance_type          = "t3.micro"
  vpc_security_group_ids = [aws_security_group.web_sg.id]

  tags = {
    Name = "Serveur-Web-Terraform"
  }
}

# 5. Afficher l'IP publique à la fin
output "adresse_ip_publique" {
  value       = aws_instance.web_server.public_ip
  description = "L'adresse IP publique pour accéder au serveur web"
}
