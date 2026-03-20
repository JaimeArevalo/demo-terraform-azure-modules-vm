terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
    random = {
      source  = "hashicorp/random"
      version = ">= 3.4.0"
    }
  }
}

resource "random_id" "vm_dns" {
  byte_length = 4
}

provider "azurerm" {
  features {}
}

resource "azurerm_resource_group" "main" {
  name     = var.resource_group_name
  location = var.location
}

resource "azurerm_virtual_network" "main" {
  name                = "vnet-vm-demo"
  address_space       = ["10.0.0.0/16"]
  location            = var.location
  resource_group_name = azurerm_resource_group.main.name
}

resource "azurerm_subnet" "main" {
  name                 = "subnet-vm-demo"
  resource_group_name  = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = ["10.0.1.0/24"]
}

module "linux_vm" {
  source  = "Azure/compute/azurerm"
  version = "~> 4.1.0"

  resource_group_name = azurerm_resource_group.main.name
  location            = var.location

  vm_os_simple   = "UbuntuServer"
  vm_size        = var.vm_size
  admin_username = var.admin_username
  admin_password = var.admin_password

  vnet_subnet_id = azurerm_subnet.main.id

  public_ip_dns = ["vmdemo-${random_id.vm_dns.hex}"]

  tags = {
    environment = "Demo"
    project     = "VM-Terraform"
  }
}