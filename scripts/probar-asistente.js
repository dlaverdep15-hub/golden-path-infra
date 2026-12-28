// Prueba de solo lectura, dentro del pod, con el código y las credenciales desplegados.
const base = '/app/packages/backend/';
const { createRequire } = require('module');
const pedir = createRequire(base + 'package.json');
const { crearLaboratorio } = pedir(base + 'dist/ia/core.cjs.js');
const repos = [
  'golden-path-app',
  'golden-path-apigee',
  'golden-path-infra',
  'cordillera-infra',
].map(r => `dlaverdep15-hub/${r}`);
const id = n => ({
  clientId: process.env[`IA_${n}_ID`],
  clientSecret: process.env[`IA_${n}_SECRET`],
});
// Muestra el detalle de cualquier rechazo de la pasarela (nunca cabeceras).
const registrar = async (url, init) => {
  const r = await fetch(url, init);
  if (!r.ok) console.log(`DETALLE ${r.status} ${new URL(url).pathname}: ${(await r.clone().text()).slice(0, 900)}`);
  return r;
};
const lab = crearLaboratorio({
  gatewayUrl: process.env.GATEWAY_URL,
  projectId: process.env.PROJECT_ID,
  repos,
  githubApi: 'https://api.github.com',
  identidades: {
    laboratorio: id('LABORATORIO'),
    revisor: id('REVISOR'),
    remediador: id('REMEDIADOR'),
  },
}, registrar);
const modelo = 'gemini-3.5-flash-lite';
(async () => {
  let fallas = 0;
  const probar = async (nombre, hacer) => {
    try {
      console.log(`== ${nombre}`);
      console.log(JSON.stringify(await hacer(), null, 1).slice(0, 2500));
    } catch (e) {
      fallas++;
      console.log(`FALLA: ${e.message}`);
    }
  };
  for (const texto of ['¿Qué repositorios tengo?', '¿Qué pull requests recientes tiene golden-path-app?'])
    await probar(texto, () =>
      lab.conversar('user:default/dlaverdep15-hub', modelo, [{ rol: 'usuario', texto }]),
    );
  await probar('skills', () => lab.listarSkills());
  await probar('revisar-iac', () => lab.ejecutarSkill('revisar-iac', repos[3], modelo));
  await probar('revisar-gobierno', () => lab.ejecutarSkill('revisar-gobierno', repos[0], modelo));
  process.exit(fallas ? 1 : 0);
})();
