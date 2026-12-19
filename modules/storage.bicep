
@description('Nombre globalmente único de almacenamiento.')
param storageName string

@description('Ubicación Azure.')
param location string

@description('SKU de la cuenta.')
param skuName string

@description('Etiquetas operativas.')
param tags object

@description('Días de retención de blobs eliminados.')
@minValue(1)
@maxValue(365)
param blobRetentionDays int

@description('Nombre del contenedor privado.')
param containerName string

resource storage 'Microsoft.Storage/storageAccounts@2023-05-01' = {
  name: storageName
  location: location
  kind: 'StorageV2'
  sku: {
    name: skuName
  }
  tags: tags
  properties: {
    supportsHttpsTrafficOnly: true
    minimumTlsVersion: 'TLS1_2'
    allowBlobPublicAccess: false
    accessTier: 'Hot'
  }
}

resource blobService 'Microsoft.Storage/storageAccounts/blobServices@2023-05-01' = {
  parent: storage
  name: 'default'
  properties: {
    deleteRetentionPolicy: {
      enabled: true
      days: blobRetentionDays
    }
  }
}

resource documentsContainer 'Microsoft.Storage/storageAccounts/blobServices/containers@2023-05-01' = {
  parent: blobService
  name: containerName
  properties: {
    publicAccess: 'None'
  }
}

output storageAccountName string = storage.name
output storageAccountId string = storage.id
output containerName string = documentsContainer.name
output retentionDays int = blobRetentionDays
