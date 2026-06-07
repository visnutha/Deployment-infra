# Create Identity
module "postgres_identity" {
  source = "https://github.com/visnutha/Core-CKM-Modules/tree/main/modules/managed-identity"

  name                = "postgres-mi-dev"
  location            = var.location
  resource_group_name = var.resource_group_name
}
# Create Key Vault and CMK
module "postgres_cmk" {
  source = "https://github.com/visnutha/Core-CKM-Modules/tree/main/modules/keyvault"

  keyvault_name       = "kv-dev-postgres001"
  key_name            = "postgres-cmk"

  location            = var.location
  resource_group_name = var.resource_group_name
}
# Grant CMK Permissions
resource "azurerm_role_assignment" "postgres_crypto_user" {
  scope                = module.postgres_cmk.vault_id
  role_definition_name = "Key Vault Crypto Service Encryption User"

  principal_id = data.terraform_remote_state.identity.outputs.principal_id
}
# Create PostgreSQL with CMK
module "postgres" {
  source = "https://github.com/visnutha/Core-CKM-Modules/tree/main/modules/postgresql-flexible-server"

  server_name         = "postgres-dev-001"
  location            = var.location
  resource_group_name = var.resource_group_name

  admin_username      = var.admin_username
  admin_password      = var.admin_password

  identity_id         = module.postgres_identity.id
  key_id              = module.postgres_cmk.key_id

  depends_on = [
    azurerm_role_assignment.postgres_crypto_user
  ]
}


data "terraform_remote_state" "identity" {
  backend = "azurerm"

  config = {
    resource_group_name  = "rg-tfstate"
    storage_account_name = "sttfstate"
    container_name       = "tfstate"
    key                  = "managed-identity.tfstate"
  }
}