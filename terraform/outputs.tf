output "init_node_public_ip" {
  value = digitalocean_droplet.init_node.ipv4_address
}

output "init_node_private_ip" {
  value = digitalocean_droplet.init_node.ipv4_address_private
}

output "controlplane_nodes_ips" {
  value = [
    for i in digitalocean_droplet.controlplane_nodes[*] :
    {
      public_ip  = i.ipv4_address
      private_ip = i.ipv4_address_private
    }
  ]
}

output "worker_nodes_ips" {
  value = [
    for i in digitalocean_droplet.worker_nodes[*] :
    {
      public_ip  = i.ipv4_address
      private_ip = i.ipv4_address_private
    }
  ]
}

output "init_node_ids" {
  value = digitalocean_droplet.init_node.id
}

output "controlplane_nodes_ids" {
  value = digitalocean_droplet.controlplane_nodes[*].id
}

output "https_loadbalancer_id" {
  value = digitalocean_loadbalancer.https_loadbalancer[0].id
}

output "https_loadbalancer_ip" {
  value = digitalocean_loadbalancer.https_loadbalancer[0].ip
}