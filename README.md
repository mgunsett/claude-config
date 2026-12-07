# claude-config: flujo de modelos para Claude Code

Configuración personal de Claude Code para proyectos **React + Vite + Chakra UI + Framer Motion/Motion + GSAP**.

| Modelo | Rol |
|---|---|
| **Haiku** (`asistente-haiku`) | Tareas simples: explorar, revisar, buscar, cambios triviales en 1 archivo |
| **Sonnet** (sesión principal + `dev-sonnet`) | Coordina, toma decisiones y hace el código complejo: features, backend, pagos, DB |
| **Opus** (`disenador-opus`) | 100% diseño, animaciones y preview visual con capturas desktop/móvil |

**Reglas de decisión**
- Sonnet es el coordinador y decide a quién va cada tarea.
- Haiku tiene una **regla de escalado obligatoria**: si la tarea no es simple, la devuelve con `ESCALAR`.
- Los subagentes no pueden preguntarte; **las preguntas las hace el coordinador** antes de delegar.
- Los agentes **detectan la versión de Chakra (v2/v3)** y framer-motion/motion en cada proyecto.
- **Tu pedido explícito siempre gana** sobre las reglas (ver "Trabajar de otra forma").

---

## Estructura del repo

```
claude-config/
├── README.md
├── instalar.ps1             ← instala global (-Proyecto para un proyecto puntual)
├── desinstalar.ps1
├── claude/
│   ├── flujo-modelos.md     ← reglas del coordinador (se insertan en CLAUDE.md)
│   ├── agents/              ← asistente-haiku, dev-sonnet, disenador-opus
│   └── commands/            ← /modo-libre, /modo-flujo, /con-haiku, /con-sonnet, /con-opus
└── plantilla-proyecto/      ← CLAUDE.md y settings opcionales para documentar un proyecto
```

**Fuente de verdad**: los archivos de `claude/`. Editás acá, hacés commit y reinstalás en cada PC o proyecto.

---

## Requisitos (cada PC)

```powershell
claude --version
node -v
git --version
```

- Claude Code en Windows necesita **Git for Windows**.
- Para usar Opus, la cuenta con la que inicies sesión en esa PC tiene que incluirlo.

---

## Opción 2: instalación global en cada PC (trabajo y personal)

Aplica a **todos los proyectos** de esa computadora. Se instala en `%USERPROFILE%\.claude`.

### Primera vez en una PC

```powershell
cd $HOME
git clone https://github.com/<tu-usuario>/claude-config.git
cd claude-config
powershell -ExecutionPolicy Bypass -File .\instalar.ps1
```

El instalador:
1. Copia los agentes a `%USERPROFILE%\.claude\agents\` y los comandos a `...\commands\`.
2. Pone `"model": "sonnet"` en `settings.json` y **conserva el resto** de tu configuración.
3. Agrega las reglas del flujo a tu `CLAUDE.md` global entre marcadores, **sin borrar** lo que ya tengas.
4. Hace backup de todo lo que reemplaza en `%USERPROFILE%\.claude\backup-flujo-<fecha>\`.

Se puede ejecutar las veces que quieras: no duplica nada.

### Mantener las dos PCs iguales

Cuando cambies algo (por ejemplo un agente), en la PC donde lo editaste:

```powershell
git add .
git commit -m "Ajusto agente de diseño"
git push
```

En la otra PC:

```powershell
cd $HOME\claude-config
git pull
powershell -ExecutionPolicy Bypass -File .\instalar.ps1
```

> Editá siempre en el repo (`claude/agents/...`), no en `%USERPROFILE%\.claude`, porque el instalador sobrescribe esa copia.

---

## Opción 3: instalar en un proyecto puntual

Copia la configuración **dentro del repo del proyecto**, así viaja con él:
- funciona en cualquier PC que clone el proyecto, aunque no tenga la instalación global;
- funciona en **sesiones en la nube** de Claude Code (claude.ai/code), que solo ven el repo;
- si trabajás en equipo, todos usan el mismo flujo.

```powershell
cd $HOME\claude-config
powershell -ExecutionPolicy Bypass -File .\instalar.ps1 -Proyecto "C:\ruta\a\mi-proyecto"
```

Esto crea o actualiza en el proyecto:

```
mi-proyecto/
├── CLAUDE.md                 ← bloque del flujo (tu contenido se conserva)
├── .gitignore                ← agrega previews/ y backups
└── .claude/
    ├── settings.json         ← "model": "sonnet"
    ├── agents/               ← los 3 agentes
    └── commands/             ← los 5 comandos
```

Después hacé commit en el proyecto:

```powershell
cd C:\ruta\a\mi-proyecto
git add .claude CLAUDE.md .gitignore
git commit -m "Agrego flujo de modelos de Claude Code"
git push
```

**Opciones útiles**
- `-SinModelo`: no toca el modelo del proyecto (usa el de cada persona/PC).
- `-Model haiku` (u `opus` / `opusplan`): otro coordinador para ese proyecto.

> **Proyectos del trabajo**: antes de commitear `.claude/` en un repo de la empresa,
> confirmá que esté bien compartir esa configuración con tu equipo. Si no, usá solo la opción 2.

### Global + proyecto a la vez
Puede convivir. Si un agente existe en los dos lugares, **gana la versión del proyecto**. Las reglas de ambos `CLAUDE.md` se cargan; como son iguales, no hay conflicto.

---

## Verificar

Abrí Claude Code en un proyecto (cerralo antes si estaba abierto):

| Comando | Qué deberías ver |
|---|---|
| `/agents` | `asistente-haiku`, `dev-sonnet`, `disenador-opus` |
| `/model` | Sonnet |
| `/memory` | El bloque "Flujo de trabajo por modelos" |
| `/` | `/modo-libre`, `/modo-flujo`, `/con-haiku`, `/con-sonnet`, `/con-opus` |

**Prueba rápida**
1. `Explicame la estructura de este proyecto y qué versión de Chakra usa` → Haiku
2. `Agregá un formulario de contacto con validación y envío a una API` → Sonnet
3. `Rediseñá la sección hero con una animación de entrada y mostrame el preview` → Opus

## Preview de diseños

El agente de diseño saca capturas con Playwright. Instalá el navegador una vez por PC:

```powershell
npx -y playwright install chromium
```

Las capturas quedan en `previews/` del proyecto.

## Documentar cada proyecto (recomendado)

En cada proyecto ejecutá `/init` en Claude Code. Después copiá las secciones de `plantilla-proyecto/CLAUDE.md` (Chakra v2/v3, colores, tipografías, comandos) y completalas. Así el agente de diseño respeta tu identidad visual.

---

## Trabajar de otra forma

| Quiero… | Cómo |
|---|---|
| Trabajar sin el flujo en esta sesión | `/modo-libre` (y `/modo-flujo` para volver) |
| Forzar un agente para una tarea | `/con-haiku <tarea>`, `/con-sonnet <tarea>`, `/con-opus <tarea>` |
| Cambiar el modelo de la sesión ahora | `/model` |
| Abrir una sesión con otro modelo | `claude --model opus` (o `haiku`) |
| Desactivar el flujo en UN proyecto | En su `CLAUDE.md`: `Flujo de modelos: desactivado` |
| Cambiar el modelo de un agente | Editá `model:` en `claude/agents/<agente>.md`, commit y reinstalá |
| Pedirlo con tus palabras | "Hacelo vos sin delegar", "Usá Opus para esto" |

**Prioridad**: tu pedido explícito > `CLAUDE.md` del proyecto > reglas globales.

---

## Desinstalar

```powershell
powershell -ExecutionPolicy Bypass -File .\desinstalar.ps1
```

```powershell
powershell -ExecutionPolicy Bypass -File .\desinstalar.ps1 -Proyecto "C:\ruta\a\mi-proyecto"
```

Los backups quedan guardados.

## Problemas frecuentes

| Problema | Solución |
|---|---|
| "la ejecución de scripts está deshabilitada" | Usá `powershell -ExecutionPolicy Bypass -File ...`. Si la empresa lo bloquea igual, copiá a mano `claude/agents` y `claude/commands` a `%USERPROFILE%\.claude\` |
| No aparecen los agentes | Cerrá y volvé a abrir Claude Code |
| `/model` no muestra Sonnet en la PC del trabajo | La empresa puede administrar la configuración y pisar el modelo |
| "settings.json no es JSON válido" | Corregilo o restauralo del backup y reinstalá |
| Tu plan no incluye Opus | En `claude/agents/disenador-opus.md` cambiá `model: opus` por `model: sonnet` |
| Haiku hace cosas que no debería | Agregá el caso a la "Regla de escalado" de `asistente-haiku.md` |
| El preview falla | `npx -y playwright install chromium` y verificá que `npm run dev` funcione |

> Guardá los `.md` como **UTF-8** (VS Code ya lo hace por defecto).
