## Why

El portal necesita credenciales de sus agentes en Apigee, y el plan no puede ejecutarse mientras no exista el bucket de estado.

## What Changes

El arranque crea el bucket antes de revisar los permisos de la plataforma. El despliegue de aplicaciones crea las identidades del portal y se las entrega como secreto de Kubernetes.

Fuera de alcance: otorgar roles a la identidad del pipeline.
