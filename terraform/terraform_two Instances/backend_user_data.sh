#!/bin/bash
apt-get update
apt-get install -y python3 python3-pip git
cd /home/ubuntu
git clone https://github.com/<your-flask-repo>.git app
cd app
pip3 install -r requirements.txt
nohup python3 app.py --host=0.0.0.0 --port=${var.flask_port} &