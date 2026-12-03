output "provisioned_dir" {
  value = var.target_dir
}

output "env_file_path" {
  value = local_file.env_config.filename
}

output "generated_inventory_path" {
  value = local_file.inventory_generated.filename
}
