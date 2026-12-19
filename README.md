# S1 – Implementación de infraestructura reproducible con Bicep

**Repositorio:** `Apellido_Nombre_Tarea1`  
**Caso:** Comercial Andina – recuperación de documentos eliminados en Azure Blob Storage.

## 1. Descripción

La solución implementa con Infraestructura como Código una cuenta de Azure Storage, el servicio Blob y un contenedor privado para documentos. La plantilla `main.bicep` es compartida por los entornos `dev` y `test`; los valores específicos se mantienen en archivos `.bicepparam` independientes.

Se habilita la eliminación temporal de blobs mediante `deleteRetentionPolicy`, parametrizando los días de retención. El contenedor se configura con `publicAccess: 'None'`. La cuenta deshabilita el acceso público anónimo a blobs, exige HTTPS y TLS 1.2. No se despliega ningún recurso automáticamente al ejecutar las validaciones locales.

> Nota: no se proporcionó el proyecto Bicep previo de clase. Esta entrega contiene una plantilla autónoma con controles de seguridad explícitos. Si el proyecto base ya tenía reglas adicionales (RBAC, firewall, private endpoint, diagnóstico, etc.), deben integrarse antes de sustituirlo para garantizar que se conserven literalmente.

## 2. Configuración de entornos

| Entorno | Retención inicial | Retención final |
|---|---:|---:|
| `dev` | 7 días | 7 días |
| `test` | 14 días | 30 días |

La configuración final se encuentra en `infra/parameters/dev.bicepparam` y `infra/parameters/test.bicepparam`.

## 3. Estructura

```text
Apellido_Nombre_Tarea1/
├── main.bicep
├── infra/
│   └── parameters/
│       ├── dev.bicepparam
│       └── test.bicepparam
├── snapshots/
├── scripts/
│   ├── create-snapshots.sh
│   └── validate.sh
├── .github/workflows/
└── README.md
```

Los snapshots oficiales de Bicep se generan junto a cada archivo `.bicepparam` como `dev.snapshot.json` y `test.snapshot.json`. Deben generarse con la versión de Bicep indicada abajo y agregarse al repositorio. No se incluyen snapshots simulados: el snapshot válido es el producido por la CLI sobre esta plantilla.

## 4. Requisitos y validación local

- Bicep CLI **v0.41.2 o posterior** (la funcionalidad Snapshot requiere esta versión).
- Git.
- No se requiere suscripción ni inicio de sesión en Azure para compilar, ejecutar el linter o generar/validar snapshots locales.

En Bash:

```bash
bicep --version
bicep build main.bicep --stdout
bicep lint main.bicep
```

Generar los snapshots de la configuración vigente:

```bash
./scripts/create-snapshots.sh
```

Validar que el código coincide con los snapshots guardados:

```bash
./scripts/validate.sh
```

El script utiliza el mismo contexto simulado (`caandina-iac-rg`, `eastus`) en todas las ejecuciones para evitar diferencias por contexto.

## 5. Procedimiento de cambio solicitado

1. Configurar inicialmente `blobRetentionDays = 7` en `dev.bicepparam` y `14` en `test.bicepparam`.
2. Ejecutar compilación, linter y `./scripts/create-snapshots.sh`.
3. Revisar que `dev.snapshot.json` represente 7 días y `test.snapshot.json` represente 14 días.
4. Registrar la línea base inicial en Git.
5. Cambiar únicamente `blobRetentionDays` de `test.bicepparam` de `14` a `30`.
6. Ejecutar `bicep snapshot infra/parameters/test.bicepparam --mode validate --resource-group caandina-iac-rg --location eastus` antes de actualizar su referencia. Debe mostrar una diferencia esperada en `deleteRetentionPolicy.days`.
7. Validar `dev` en modo `validate`: no debe presentar diferencias.
8. Actualizar únicamente la referencia Snapshot de `test` con `bicep snapshot infra/parameters/test.bicepparam --mode overwrite --resource-group caandina-iac-rg --location eastus`.
9. Ejecutar `./scripts/validate.sh`. Ambos entornos deben pasar.
10. Registrar la versión final mediante un segundo commit.

**Importante:** `--mode overwrite` actualiza la referencia; no debe ejecutarse antes de revisar la diferencia intencional. El snapshot describe lo que el código predice, no es una copia de seguridad ni consulta los recursos desplegados.

## 6. Historial Git esperado

- `chore: baseline inicial Bicep (dev 7d, test 14d)`
- `feat: ampliar retención de test a 30 días`

El historial debe reflejar que el segundo cambio modifica el parámetro de `test` y su snapshot, sin cambiar `dev` ni la plantilla compartida.

## 7. Evidencias y video

**Resultado esperado:** el snapshot inicial de `test` cambia de 14 a 30 días; el de `dev` permanece en 7 días y su validación no detecta cambios. No se deben observar cambios adicionales en las propiedades de los recursos.

**Video (máximo 1 minuto):** 


## 8. Despliegue opcional en Azure

Solo con una suscripción autorizada y un grupo de recursos de pruebas:

```bash
az deployment group what-if \
  --resource-group <grupo-recursos> \
  --template-file main.bicep \
  --parameters infra/parameters/test.bicepparam

az deployment group create \
  --resource-group <grupo-recursos> \
  --template-file main.bicep \
  --parameters infra/parameters/test.bicepparam
```

El despliegue real puede generar costos. Eliminar los recursos de prueba al finalizar, verificando antes que el grupo de recursos no contenga recursos ajenos a la actividad.

## 9. Referencias oficiales

- [Azure Blob Services en Bicep](https://learn.microsoft.com/es-es/azure/templates/microsoft.storage/storageaccounts/blobservices)
- [Contenedores Blob en Bicep](https://learn.microsoft.com/es-es/azure/templates/microsoft.storage/storageaccounts/blobservices/containers)
- [Bicep Snapshot: probar cambios](https://learn.microsoft.com/en-us/azure/azure-resource-manager/bicep/snapshots)
- [Comandos de Bicep CLI](https://learn.microsoft.com/en-us/azure/azure-resource-manager/bicep/bicep-cli)
- [Operación what-if](https://learn.microsoft.com/es-es/azure/azure-resource-manager/bicep/deploy-what-if)

## 10. Estado de esta entrega

El repositorio representa la configuración final solicitada (`dev=7`, `test=30`). El commit anterior conserva la línea base de parámetros (`dev=7`, `test=14`) para que el docente pueda revisar el cambio con `git log` y `git show`. En este entorno de preparación no está instalada la CLI de Bicep y no hay acceso a la red para instalarla; por eso no se presentan snapshots inventados como si fueran salida real de la herramienta. Antes de entregar, instala Bicep CLI v0.41.2+, genera las dos referencias iniciales en el commit base y actualiza únicamente `test.snapshot.json` en el commit final, siguiendo el procedimiento de la sección 5. El workflow de GitHub Actions valida los snapshots una vez que estén generados y versionados.
