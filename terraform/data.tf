data "digitalocean_image" "ubuntu" {
  slug = var.droplet_image
}