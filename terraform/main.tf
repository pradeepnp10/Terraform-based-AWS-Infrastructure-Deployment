resource "aws_security_group" "flask_sg" {
  name        = "flask-sg"
  description = "Security group for Flask application on EC2"

  ingress {
    description = "SSH access"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Flask application"
    from_port   = 5000
    to_port     = 5000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "flask-sg"
  }
}
# Get the latest Ubuntu 22.04 LTS AMI
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_instance" "flask_ec2" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  key_name               = var.key_name
  vpc_security_group_ids = [aws_security_group.flask_sg.id]

  user_data = <<-EOF
              #!/bin/bash
              set -e
              
              # Update system
              apt-get update -y
              apt-get install -y python3 python3-pip git
              
              # Create app directory
              mkdir -p /opt/flask-app
              cd /opt/flask-app
              
              # Create Flask application
              cat > app.py << 'PYEOF'
from flask import Flask

app = Flask(__name__)

@app.route("/")
def home():
    return "Terraform + AWS + DevOps Project Running!"

@app.route("/health")
def health():
    return {"status": "healthy"}, 200

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
PYEOF
              
              # Create requirements.txt
              cat > requirements.txt << 'REQEOF'
Flask==3.0.0
REQEOF
              
              # Install dependencies
              pip3 install -r requirements.txt
              
              # Create systemd service for Flask app
              cat > /etc/systemd/system/flask-app.service << 'SVCEOF'
[Unit]
Description=Flask Application
After=network.target

[Service]
Type=simple
User=root
WorkingDirectory=/opt/flask-app
Environment="PATH=/usr/bin:/usr/local/bin"
ExecStart=/usr/bin/python3 /opt/flask-app/app.py
Restart=always

[Install]
WantedBy=multi-user.target
SVCEOF
              
              # Enable and start the service
              systemctl daemon-reload
              systemctl enable flask-app
              systemctl start flask-app
              
              # Log status
              systemctl status flask-app
              EOF

  tags = {
    Name = "Terraform-Flask-App"
  }
}
