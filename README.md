# Teleport Exam

## Roadmap

Completed:
- Terraform provisions a 1 control-plane/2 worker kubeadm cluster on DigitalOcean droplets 
- Created common, control_plane, containerd, infra, k8s_packages and worker Ansible roles
- cert-manager, longhorn, and Gateway API installations are functional
- Gateway controller (Traefik) Installation complete

Next steps:
- Add Teleport installation tasks
- Deploy Nginx application on Kubernetes through user access and confirm access over LoadBalancer
- Configure K8s RBAC to use Certificate Signing Requests to get access to the K8s API
- Use Cert Manager for Issuing SSL certs for Nginx site
- Configure Github Actions deployment on commit