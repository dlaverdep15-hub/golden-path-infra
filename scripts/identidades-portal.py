#!/usr/bin/env python3
"""Crea en Apigee las identidades del portal y escribe sus credenciales en un archivo .env.

Se puede repetir: conserva las llaves existentes. Variables: PROJECT_ID, APIGEE_TOKEN.
Uso: identidades-portal.py <archivo de salida>
"""

import json
import os
import secrets
import sys
import urllib.error
import urllib.request

MODELOS = ["gemini-3.8-flash", "gemini-3.5-flash-lite"]
# nombre: (tokens por hora, usa MCP)
IDENTIDADES = {"laboratorio": (500000, True), "revisor": (500000, True), "remediador": (500000, True)}
DUENO = "plataforma@banco-andino.example"


def producto(nombre, entorno="demo"):
    cuota, mcp = IDENTIDADES[nombre]
    body = {
        "name": f"gp-portal-{nombre}",
        "displayName": f"gp-portal-{nombre}",
        "approvalType": "auto",
        "environments": [entorno],
        "attributes": [{"name": "access", "value": "private"}],
        "llmOperationGroup": {
            "operationConfigs": [
                {
                    "apiSource": "gemini",
                    "llmOperations": [{"resource": "/", "methods": ["POST"], "model": m}],
                    "llmTokenQuota": {"limit": str(cuota), "interval": "60", "timeUnit": "minute"},
                }
                for m in MODELOS
            ],
        },
    }
    if mcp:
        body["operationGroup"] = {
            "operationConfigType": "proxy",
            "operationConfigs": [
                {"apiSource": "mcp-github", "operations": [{"resource": "/", "methods": ["POST", "GET", "DELETE"]}]}
            ],
        }
    return body


def llamar(base, token, metodo, ruta, body=None):
    req = urllib.request.Request(
        base + ruta,
        method=metodo,
        data=None if body is None else json.dumps(body).encode(),
        headers={"Authorization": f"Bearer {token}", "Content-Type": "application/json"},
    )
    try:
        with urllib.request.urlopen(req, timeout=30) as r:
            return r.status, json.loads(r.read() or b"{}")
    except urllib.error.HTTPError as e:
        if e.code == 404:
            return 404, {}
        detalle = e.read().decode(errors="replace")[:500]
        raise RuntimeError(f"{metodo} {ruta}: {e.code} {detalle}") from e


def aplicar(api):
    """api(metodo, ruta, body) -> (estado, json). Devuelve las variables de entorno."""
    if api("GET", f"/developers/{DUENO}")[0] == 404:
        api("POST", "/developers", {"email": DUENO, "firstName": "plataforma", "lastName": "gp", "userName": "plataforma"})
    variables = {}
    for nombre in IDENTIDADES:
        p = producto(nombre)
        existe = api("GET", f"/apiproducts/{p['name']}")[0] == 200
        api("PUT" if existe else "POST", f"/apiproducts/{p['name']}" if existe else "/apiproducts", p)
        apps = f"/developers/{DUENO}/apps"
        estado, app = api("GET", f"{apps}/{p['name']}")
        if estado == 404:
            api("POST", apps, {"name": p["name"]})
            app = {}
        cid = f"portal-{nombre}"
        llaves = {c["consumerKey"]: c.get("consumerSecret") for c in app.get("credentials", [])}
        secreto = llaves.get(cid)
        if not secreto:
            secreto = secrets.token_urlsafe(32)
            api("POST", f"{apps}/{p['name']}/keys", {"consumerKey": cid, "consumerSecret": secreto})
        api("POST", f"{apps}/{p['name']}/keys/{cid}", {"apiProducts": [p["name"]]})
        variables[f"IA_{nombre.upper()}_ID"] = cid
        variables[f"IA_{nombre.upper()}_SECRET"] = secreto
    return variables


if __name__ == "__main__":
    base = f"https://apigee.googleapis.com/v1/organizations/{os.environ['PROJECT_ID']}"
    valores = aplicar(lambda *a: llamar(base, os.environ["APIGEE_TOKEN"], *a))
    with open(os.open(sys.argv[1], os.O_WRONLY | os.O_CREAT, 0o600), "a") as f:
        f.writelines(f"{k}={v}\n" for k, v in valores.items())
    print(f"{len(IDENTIDADES)} identidades listas.")
