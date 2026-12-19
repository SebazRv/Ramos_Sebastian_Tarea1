
targetScope = 'resourceGroup'

@description('Ambiente lógico del despliegue.')
@allowed([
  'dev'
  'test'
])
param environment string

@description('Región para los recursos.')
param location string = resourceGroup().location

@description('Prefijo corto para la cuenta de almacenamiento.')
@minLength(3)
@maxLength(10)
param resourcePrefix string = 'stdevops'

@description('Nivel de redundancia.')
@allowed([
  'Standard_LRS'
  'Standard_GRS'
  'Standard_ZRS'
])
param storageSku string = 'Standard_LRS'

@description('Retención de blobs eliminados.')
@minValue(1)
@maxValue(365)
param blobRetentionDays int

@description('Contenedor privado.')
param containerName string = 'documentos'

var accountName = '${resourcePrefix}${uniqueString(resourceGroup().id, environment)}'

var resourceTags = {
  proyecto: 'ComercialAndina'
  entorno: environment
  responsable: 'equipo-estudiante'
}

module storage './modules/storage.bicep' = {
  name: 'storage-${environment}'
  params: {
    storageName: accountName
    location: location
    skuName: storageSku
    tags: resourceTags
    blobRetentionDays: blobRetentionDays
    containerName: containerName
  }
}

output storageAccountName string = storage.outputs.storageAccountName
output storageAccountId string = storage.outputs.storageAccountId
output deployedContainer string = storage.outputs.containerName
output configuredRetentionDays int = storage.outputs.retentionDays
