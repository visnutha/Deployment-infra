output "postgres_server_id" {
  value = module.postgres.server_id
}

output "keyvault_id" {
  value = module.postgres_cmk.vault_id
}

output "identity_principal_id" {
  value = module.postgres_identity.principal_id
}
output "principal_id" {
  value = azurerm_user_assigned_identity.this.principal_id
}