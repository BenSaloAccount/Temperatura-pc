# 🌡️ Temperatura PC

Página web simple para ver en tiempo real la temperatura de tu computadora con Windows: procesador, gráficos, discos y placa madre.

- Temperatura del procesador en grande, con gráfico de los últimos 5 minutos
- Mínima y máxima registradas desde que abriste la página
- Una tarjeta por cada sensor, agrupadas por componente
- Colores según la temperatura: 🟢 menos de 70 °C · 🟠 70 a 85 °C · 🔴 85 °C o más
- Se actualiza sola cada 2 segundos
- Modo claro y oscuro automático

## ¿Cómo funciona?

Windows no deja leer la temperatura del procesador directamente, así que se usa **[LibreHardwareMonitor](https://github.com/LibreHardwareMonitor/LibreHardwareMonitor)** (gratis y de código abierto) para leer los sensores. Un pequeño servidor en PowerShell toma esos datos y los muestra en la página.

```
LibreHardwareMonitor (puerto 8085)  →  servidor.ps1 (puerto 8765)  →  navegador
```

Todo corre en tu propia PC: no se envía ningún dato a internet.

## Requisitos

- Windows 10 u 11
- [LibreHardwareMonitor](https://github.com/LibreHardwareMonitor/LibreHardwareMonitor/releases)

No hace falta instalar nada más: PowerShell ya viene con Windows.

## Cómo usarlo

1. **Descargá LibreHardwareMonitor** desde sus [releases](https://github.com/LibreHardwareMonitor/LibreHardwareMonitor/releases) y descomprimilo.
2. **Abrí `LibreHardwareMonitor.exe` como administrador** (clic derecho → *Ejecutar como administrador*).
3. En el menú, activá **Options → Remote Web Server → Run**.
4. **Descargá este proyecto** (botón verde **Code → Download ZIP**) y descomprimilo.
5. Hacé doble clic en **`Iniciar.bat`**. La página se abre sola en <http://localhost:8765/>.

Para cerrarla, cerrá la ventana negra de PowerShell.

### Probar sin LibreHardwareMonitor

Para ver cómo se ve la página con datos simulados, abrí una terminal en la carpeta del proyecto y ejecutá:

```
Iniciar.bat -Demo
```

## Archivos

| Archivo | Para qué sirve |
|---|---|
| `temperatura.html` | La página que muestra las temperaturas |
| `servidor.ps1` | Servidor local que lee los datos de LibreHardwareMonitor |
| `Iniciar.bat` | Acceso directo para arrancar todo con doble clic |

## Problemas comunes

- **La página dice "No se pueden leer los sensores":** revisá que LibreHardwareMonitor esté abierto como administrador y que el *Remote Web Server* esté activado.
- **Faltan algunas temperaturas:** LibreHardwareMonitor necesita permisos de administrador para leer todos los sensores.
- **El puerto 8765 está ocupado:** podés usar otro puerto con `Iniciar.bat -Puerto 9000`.
