## Why

La configuración de Apigee necesita gobierno propio, y el borde público y el contenido de los prompts no tenían protección.

## What Changes

- Los proxies y su despliegue pasan a `golden-path-apigee`; este repositorio deja de publicarlos.
- WAF (Cloud Armor) en el balanceador de la API.
- API de Model Armor habilitada y permiso de uso para la identidad de la pasarela.

## Capabilities

### New Capabilities
- `borde-y-guardrails`: protección del borde y base para revisar contenido.

## Impact

Sustituye la publicación de proxies del cambio 001. El rol `roles/modelarmor.admin` del pipeline lo concede el dueño del proyecto, fuera de Terraform. Fuera de alcance: endpoint regional del modelo.
