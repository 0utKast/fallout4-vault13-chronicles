# Reglas de Trabajo y Ramas — Crónicas del Refugio 13 / Vault 13 Chronicles

Este archivo complementa las normas globales de [AGENTS.md](../AGENTS.md) con el protocolo obligatorio de ramas para este repositorio:

## 1. Dos Ramas y Dos Worktrees Separados
- **`release/v1.0.x` (`c:\proyectos_python\Mods_Fallout\cronicas_refugio_13_v10x`):**
  - Espejo exacto de la rama publicada en Nexus Mods (`v1.0.6+`, `mod_id = 111327`), con el mundo `v1.0.4` congelado.
  - Solo recibe *hotfixes* urgentes (misiones, diálogos, scripts, condiciones `CTDA`/`TIQS`, alias o cámara/HUD) tras reportes reales de la comunidad o auditorías de juego.
- **`dev/v1.1-mundo` (`c:\proyectos_python\Mods_Fallout\cronicas_refugio_13`):**
  - Rama local de desarrollo con la remodelación integral del mundo exterior (terreno, LOD, Junktown ampliado en 5 distritos, biomas, vegetación, colisiones y POIs de exploración libre).
  - No se sube a Nexus Mods ni se empaqueta como actualización pública mientras continúe en fase de auditoría local.

## 2. Sincronización Obligatoria (`release/v1.0.x` -> `dev/v1.1-mundo`)
Todo cambio aplicado en `release/v1.0.x` **DEBE** replicarse en la misma sesión de trabajo sobre `dev/v1.1-mundo`:
1. Aplicar el arreglo equivalente en `build_cronicas_refugio_13.py` y/o `papyrus_src/*.psc` (+ `edition_en/`).
2. Ejecutar `python edition_en/sync_papyrus_en.py`, `python build_cronicas_refugio_13.py` y `python edition_en/build_cronicas_refugio_13_en.py`.
3. Ejecutar y superar con **0 advertencias y 0 errores**:
   - `python audit_qa_cronicas_refugio_13.py`
   - `python audit_qa_cronicas_refugio_13.py --en`
   - `python verify_v13_mod.py`
4. Guardar el commit correspondiente también en `dev/v1.1-mundo` para garantizar paridad total antes del futuro lanzamiento de `v1.1`.

## 3. Prohibición de Fugas Inversas (`dev/v1.1-mundo` ↛ `release/v1.0.x`)
Al preparar o compilar un *hotfix* en `release/v1.0.x`:
- Trabajar siempre dentro de `c:\proyectos_python\Mods_Fallout\cronicas_refugio_13_v10x`.
- Verificar con `verify_v10x_release.py` que no existen coordenadas ni registros del nuevo mundo (`0x010F0000..0x0112FFFF`, `SmoothStepV13`, `GetTerrainZ`, Junktown 5 distritos).
- Mantener los commits locales usando Conventional Commits (`git-formatter`) y jamás subir a Nexus Mods sin permiso explícito del usuario.
