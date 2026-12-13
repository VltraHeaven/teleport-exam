resource "digitalocean_tag" "foobar" {
  for_each = toset([var.project_tag, var.user_tag, "${var.project_tag}-init", "${var.project_tag}-controlplanes", "${var.project_tag}-workers"])
  name     = each.key
}

resource "digitalocean_ssh_key" "ssh_key" {
  name       = var.ssh_key_pair_name
  public_key = var.ssh_public_key_path
}

resource "digitalocean_droplet" "init_node" {
  image     = data.digitalocean_image.ubuntu.id
  size      = var.droplet_size
  name      = "${var.prefix}-${var.user_tag}-controlplane-1"
  tags      = ["user:${var.user_tag}", "${var.project_tag}", "init", "${var.project_tag}-init"]
  ssh_keys  = [resource.digitalocean_ssh_key.ssh_key.id]
  user_data = var.user_data
  region    = var.region

  lifecycle {
    create_before_destroy = true
    ignore_changes        = [image]
  }
}

resource "digitalocean_droplet" "controlplane_nodes" {
  count     = var.controlplane_count > 1 ? var.controlplane_count - 1 : 0
  image     = data.digitalocean_image.ubuntu.id
  size      = var.droplet_size
  name      = "${var.prefix}-${var.user_tag}-controlplane-${count.index + var.tag_begin}"
  tags      = ["user:${var.user_tag}", "${var.project_tag}", "controlplanes", "${var.project_tag}-controlplanes"]
  ssh_keys  = [resource.digitalocean_ssh_key.ssh_key.id]
  user_data = var.user_data
  region    = var.region

  lifecycle {
    create_before_destroy = true
    ignore_changes        = [image]
  }
}

resource "digitalocean_droplet" "worker_nodes" {
  count     = var.worker_count > 0 ? var.worker_count : 0
  image     = data.digitalocean_image.ubuntu.id
  size      = var.droplet_size
  name      = "${var.prefix}-${var.user_tag}-worker-${count.index + 1}"
  tags      = ["user:${var.user_tag}", "${var.project_tag}", "workers", "${var.project_tag}-workers"]
  ssh_keys  = [resource.digitalocean_ssh_key.ssh_key.id]
  user_data = var.user_data
  region    = var.region

  lifecycle {
    create_before_destroy = true
    ignore_changes        = [image]
  }
}

resource "digitalocean_firewall" "k8s_cluster" {
  name = "${var.prefix}-allow-nodes"

  tags = ["${var.project_tag}"]

  inbound_rule {
    protocol         = "tcp"
    port_range       = "22"
    source_addresses = ["0.0.0.0/0", "::/0"]
  }

  inbound_rule {
    protocol         = "tcp"
    port_range       = "6443"
    source_addresses = ["0.0.0.0/0", "::/0"]
  }

  inbound_rule {
    protocol         = "tcp"
    port_range       = "443"
    source_addresses = ["0.0.0.0/0", "::/0"]
  }

  inbound_rule {
    protocol         = "tcp"
    port_range       = "80"
    source_addresses = ["0.0.0.0/0", "::/0"]
  }

  inbound_rule {
    protocol         = "tcp"
    port_range       = "10250"
    source_addresses = ["0.0.0.0/0", "::/0"]
  }

  inbound_rule {
    protocol         = "tcp"
    port_range       = "30000-32767"
    source_addresses = ["0.0.0.0/0", "::/0"]
  }

  inbound_rule {
    protocol   = "tcp"
    port_range = "1-65535"
    source_tags = [
      "${var.project_tag}-controlplanes",
      "${var.project_tag}-init",
      "${var.project_tag}-workers"
    ]
  }

  inbound_rule {
    protocol   = "udp"
    port_range = "1-65535"
    source_tags = [
      "${var.project_tag}-controlplanes",
      "${var.project_tag}-init",
      "${var.project_tag}-workers"
    ]
  }

  inbound_rule {
    protocol = "icmp"
    source_tags = [
      "${var.project_tag}-controlplanes",
      "${var.project_tag}-init",
      "${var.project_tag}-workers"
    ]
  }

  outbound_rule {
    protocol              = "tcp"
    port_range            = "1-65535"
    destination_addresses = ["0.0.0.0/0", "::/0"]
  }

  outbound_rule {
    protocol              = "udp"
    port_range            = "1-65535"
    destination_addresses = ["0.0.0.0/0", "::/0"]
  }

  outbound_rule {
    protocol              = "icmp"
    destination_addresses = ["0.0.0.0/0", "::/0"]
  }

  depends_on = [
    digitalocean_droplet.init_node,
    digitalocean_droplet.controlplane_nodes
  ]
  lifecycle {
    create_before_destroy = true
  }
}

resource "digitalocean_loadbalancer" "https_loadbalancer" {
  count  = var.create_https_loadbalancer ? 1 : 0
  name   = "${var.project_tag}-443-lb"
  region = var.region
  forwarding_rule {
    entry_port     = 443
    entry_protocol = "https"

    target_port     = 443
    target_protocol = "https"

    tls_passthrough = true
  }

  forwarding_rule {
    entry_port     = 80
    entry_protocol = "http"

    target_port     = 80
    target_protocol = "http"
  }

  healthcheck {
    port     = 443
    protocol = "tcp"
  }
  droplet_tag = var.project_tag
  depends_on = [
    digitalocean_droplet.controlplane_nodes,
    digitalocean_droplet.init_node,
    digitalocean_droplet.worker_nodes
  ]
}
