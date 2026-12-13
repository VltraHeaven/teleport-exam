# Teleport Exam

## Overview
Ansible calls Terraform to provision three DigitalOcean droplets, firewall rules, and an HTTP(S) LoadBalancer. Next, Ansible uses the DigitalOcean dynamic inventory plugin to discover hosts by tag and run cluster configuration tasks. 

## Roadmap

Completed:
- Created common, control_plane, containerd, infra, k8s_packages and worker Ansible roles
- cert-manager, longhorn, and Gateway API deployments
- Gateway controller (Traefik) Installation
- Teleport installation tasks
- Deploy Nginx application on Kubernetes through user access and confirm access over LoadBalancer
- Configure K8s RBAC to use Certificate Signing Requests for user auth to the K8s API
- Use Cert Manager for Issuing SSL certs for Nginx site

## To Do
- Configure Gateway/HTTPRoute for Teleport deployment
- Store the terraform state on an S3 bucket
- Configure Github Actions to deploy on commit
- Add conditional to terraform that will only add the ssh key to DigitalOcean if it doesn't already exist

## Dependencies
- terraform
- ansible-core

## Usage

- Copy `vars/main.yml.example` to `vars/main.yml` and fill out all variables to fit your environment
- Store your DigitalOcean API key as the `DO_TOKEN` environment variable
```bash
export DO_TOKEN="do_xxxxxxxxxxxxxxxxxxxxxx"
```
- Run `ansible-galaxy collection install -r collections/requirements.yml --force` to ensure all collections have be installed successfully
- Run `touch ./digitalocean.yml` in the repo's root directory to generate an empty inventory file. Ansible will use DigitalOcean's dynamic inventory to fill this file.
- Run `ansible-playbook main.yml` to kick off the deployment process 
