locals {
  use_existing_network     = var.existing_network_name != ""
  use_existing_subnet      = var.existing_subnet_name != ""
  use_existing_nat_gateway = var.existing_nat_gateway != ""

  network     = local.use_existing_network ? one(data.azurerm_virtual_network.existing[*]) : one(azurerm_virtual_network.gitlab[*])
  subnet      = local.use_existing_subnet ? one(data.azurerm_subnet.existing[*]) : one(azurerm_subnet.gitlab[*])
  nat_gateway = local.use_existing_nat_gateway ? one(data.azurerm_nat_gateway.existing[*]) : one(azurerm_nat_gateway.gitlab[*])
}

data "azurerm_virtual_network" "existing" {
  count               = local.use_existing_network ? 1 : 0
  name                = var.existing_network_name
  resource_group_name = var.resource_group_name
}

data "azurerm_subnet" "existing" {
  count                = local.use_existing_subnet ? 1 : 0
  name                 = var.existing_subnet_name
  virtual_network_name = one(data.azurerm_virtual_network.existing[*]).name
  resource_group_name  = var.resource_group_name
}

data "azure_nat_gateway" "existing" {
  count               = local.use_existing_nat_gateway ? 1 : 0
  name                = var.existing_nat_gateway
  resource_group_name = var.resource_group_name
}

resource "azurerm_virtual_network" "gitlab" {
  count               = local.use_existing_network ? 0 : 1
  name                = "${var.prefix}-default-network"
  address_space       = var.vnet_address_space
  location            = var.location
  resource_group_name = var.resource_group_name
}

resource "azurerm_subnet" "gitlab" {
  count                = local.use_existing_subnet ? 0 : 1
  name                 = "${var.prefix}-internal-subnet"
  virtual_network_name = local.network.name
  address_prefixes     = var.subnet_address_ranges
  resource_group_name  = var.resource_group_name
}

# External IPs
## Setup NAT when not using external IPs for internet access
resource "azurerm_public_ip" "nat_gateway_public_ip" {
  count = var.setup_external_ips && !local.use_existing_nat_gateway ? 0 : 1

  name                = "${var.prefix}-nat-gateway-public-ip"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"

  lifecycle {
    # Ignore changes in the Zones which force recreation of the resource. This
    # avoids accidental deletion of IPs after AzureRM v3.0 upgrade
    # https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/guides/3.0-upgrade-guide#resource-azurerm_public_ip
    ignore_changes = [
      zones
    ]
  }
}

resource "azurerm_nat_gateway" "nat_gateway" {
  count = var.setup_external_ips && !local.use_existing_nat_gateway ? 0 : 1

  name                    = "${var.prefix}-nat-gateway"
  location                = var.location
  resource_group_name     = var.resource_group_name
  sku_name                = "Standard"
  idle_timeout_in_minutes = var.nat_gateway_idle_timeout_in_minutes
}

resource "azurerm_nat_gateway_public_ip_association" "nat_gateway" {
  count = var.setup_external_ips && !local.use_existing_nat_gateway ? 0 : 1

  nat_gateway_id       = azurerm_nat_gateway.nat_gateway[0].id
  public_ip_address_id = azurerm_public_ip.nat_gateway_public_ip[0].id
}

resource "azurerm_subnet_nat_gateway_association" "nat_gateway" {
  count = var.setup_external_ips && !local.use_existing_nat_gateway ? 0 : 1

  subnet_id      = local.subnet.id
  nat_gateway_id = azurerm_nat_gateway.nat_gateway[0].id
}

output "network" {
  value = {
    network = local.network
    subnet  = local.subnet
  }
}