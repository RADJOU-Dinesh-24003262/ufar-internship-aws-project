#!/bin/bash
set -e

export DEBIAN_FRONTEND=noninteractive

TOKEN="4f8c0c7a2b9e6d1f3a5b8c9d0e2f7a1b"


echo "Updating packages..."
sudo apt update

echo "Installing Python..."
sudo apt install -y python3-pip python3-venv

echo "Creating Jupyter environment..."
python3 -m venv /home/ubuntu/jupyter-env

echo "Installing JupyterLab..."
/home/ubuntu/jupyter-env/bin/pip install --upgrade pip
/home/ubuntu/jupyter-env/bin/pip install jupyterlab

echo "Creating notebooks directory..."
mkdir -p /home/ubuntu/notebooks

echo "Creating Jupyter systemd service..."

sudo tee /etc/systemd/system/jupyter.service > /dev/null <<EOF
[Unit]
Description=JupyterLab
After=network.target

[Service]
Type=simple
User=ubuntu
WorkingDirectory=/home/ubuntu/notebooks
ExecStart=/home/ubuntu/jupyter-env/bin/jupyter lab \
    --ip=0.0.0.0 \
    --port=8888 \
    --no-browser \
    --ServerApp.token=${TOKEN} \
    --notebook-dir=/home/ubuntu/notebooks
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
EOF

echo "Enabling Jupyter service..."
sudo systemctl daemon-reload
sudo systemctl enable jupyter.service

echo "Starting Jupyter service..."
sudo systemctl start jupyter.service

echo "Setup completed."
