# golden-path-infra

Plataforma de la demostración de la etapa 2: GKE Autopilot, Apigee delante de Gemini (Vertex AI) y del MCP de GitHub, y balanceador HTTPS. Especificación en `openspec/`.

```
Cliente ── token de Apigee (Auth0 en el diseño) ──> Balanceador HTTPS ──PSC──> Apigee ──(identidad gp-apigee)──> Vertex AI
                                                        └──(token en KVM cifrado)────> MCP de GitHub (solo lectura)
Usuario ──> Ingress HTTPS ──> Backstage en GKE (nodos privados)
```

La configuración de Apigee (modelos, proxies, cuotas, Model Armor) vive en `golden-path-apigee`.

Orden: `subir` aquí sin aplicaciones → `desplegar` en `golden-path-apigee` → `aplicaciones` aquí.

Antes del primer despliegue, el dueño del proyecto concede al pipeline `roles/modelarmor.admin`.

## Puesta en marcha (todo desde GitHub Actions)

1. Secretos del repositorio: `WIF_PROVIDER` y `WIF_SERVICE_ACCOUNT`.
2. Workflow `arranque` (rama `arranque`): APIs, estado y registro de imágenes.
3. Identidad. Sin variables, Apigee emite los tokens. Con `AUTH0_DOMAIN` y `AUTH0_AUDIENCE`, valida contra el tenant de Auth0.

```bash
TOKEN=$(curl -s -u "$CLIENT_ID:$CLIENT_SECRET" -d grant_type=client_credentials https://$API_HOST/oauth/token | jq -r .access_token)
```
4. Fusionar en `main` y lanzar `ci` manualmente para aplicar. Apigee tarda cerca de una hora.
5. Secretos `BACKSTAGE_GITHUB_TOKEN`, `BACKSTAGE_OAUTH_CLIENT_ID`, `BACKSTAGE_OAUTH_CLIENT_SECRET` y `MCP_GITHUB_TOKEN` (token de solo lectura).
6. Publicar la imagen (workflow `portal` en `golden-path-app`) y lanzar `aplicaciones`.

## Auditoría en Grafana

Grafana no se publica. Desde Cloud Shell:

```bash
gcloud container clusters get-credentials gp-demo --region us-central1 --dns-endpoint
kubectl -n gp port-forward svc/grafana 8080:3000
```

Abrir la vista previa web en el puerto 8080; usuario `admin`; tablero «Auditoría».

## Destrucción

Workflow `destroy` (con aprobación). **Fecha límite: destruir antes de 30 días** desde el primer apply. Para no dejar nada facturable, borrar además el proyecto.

## Costo

Apigee de evaluación no se cobra durante 60 días. Sí se cobran GKE Autopilot (pods), balanceadores, NAT y tokens de Gemini. Medir en la calculadora de Google antes de dejarlo encendido.

## Límites declarados

- Evaluación de Apigee: sin SLA y con vencimiento.
- Modelo en endpoint `global`: no fija residencia de datos; para producción usar endpoint regional.
- WAF: límite por IP activo; reglas OWASP en vista previa.
- "Solo la pasarela invoca el modelo" se cumple entre identidades de carga; los propietarios del proyecto conservan acceso.
- Declaración de IA: código y documentación generados con Claude; el autor debe revisarlos.

## Subir y destruir a demanda

Actions → `subir`, desde `main`, con al menos dos horas de margen (Apigee tarda cerca de una hora). Backstage necesita antes la imagen publicada por `golden-path-app` y los secretos de GitHub descritos arriba; sin ellos, desmarca la casilla de aplicaciones.

Actions → `destruir`, escribiendo `DESTRUIR`. Conserva el estado, la federación y las imágenes. Con el modo `pausa` (predeterminado) conserva además Apigee y las dos direcciones, así no cambian las URL; `subir` repone lo demás.

## Laboratorio de IA del portal

El flujo `aplicaciones` crea en Apigee tres identidades (laboratorio, revisor y remediador) y las entrega a Backstage. Requiere el secreto `BACKSTAGE_GITHUB_TOKEN` con permiso de lectura y escritura sobre contenidos y pull requests de los repositorios autorizados: el remediador abre un pull request tras tu confirmación y nunca fusiona.

La contraseña de Grafana la genera el pipeline. Para leerla, con las credenciales del clúster: `kubectl -n gp get secret grafana-admin -o jsonpath='{.data.admin-password}' | base64 -d`
