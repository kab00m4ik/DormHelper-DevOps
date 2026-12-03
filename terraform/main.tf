resource "local_file" "env_config" {
  filename = "${var.target_dir}/dormhelper.env"
  content  = <<-EOT
    APP_NAME=${var.app_name}
    ENVIRONMENT=${var.environment}
    PROVISIONED_BY=terraform
  EOT
}

resource "local_file" "inventory_generated" {
  filename = "${var.target_dir}/hosts.ini"
  content  = <<-EOT
    [dormhelper_local]
    localhost ansible_connection=local ansible_python_interpreter=/usr/bin/python3
  EOT
}

resource "null_resource" "verify_workspace" {
  triggers = {
    env_hash = local_file.env_config.content_md5
  }

  provisioner "local-exec" {
    command = "echo 'Terraform provisioned ${var.app_name} config in ${var.target_dir}'"
  }
}
