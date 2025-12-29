#!/bin/bash
apt-get update
apt-get install -y nodejs npm git
cd /home/ubuntu
git https://github.com/Ksrawat123/frontend_demo.git
cd app
npm install
nohup npm start &