# Servidor local para la pagina de temperaturas.
# Lee los sensores desde LibreHardwareMonitor (servidor web en el puerto 8085)
# y sirve la pagina en http://localhost:8765/
#
# Uso:  powershell -ExecutionPolicy Bypass -File servidor.ps1
#       powershell -ExecutionPolicy Bypass -File servidor.ps1 -Demo   (datos de prueba)

param(
    [int]$Puerto = 8765,
    [string]$Lhm = "http://localhost:8085/data.json",
    [switch]$Demo
)

$ErrorActionPreference = "Stop"
$carpeta = Split-Path -Parent $MyInvocation.MyCommand.Path
$pagina = Join-Path $carpeta "temperatura.html"

function Get-DemoJson {
    $t = [DateTime]::Now.TimeOfDay.TotalSeconds
    function S($nombre, $base, $amp, $per) {
        $v = [math]::Round($base + $amp * [math]::Sin($t / $per) + (Get-Random -Minimum -10 -Maximum 10) / 10, 1)
        @{ Text = $nombre; Value = ("{0:0.0} " -f $v) + [char]0xB0 + "C"; Type = "Temperature" }
    }
    $obj = @{ Text = "Sensor"; Children = @(@{ Text = "DEMO-PC"; Children = @(
        @{ Text = "AMD Ryzen 7 5700G"; Children = @(
            @{ Text = "Temperatures"; Children = @( (S "Core (Tctl/Tdie)" 58 12 20), (S "CCD1 (Tdie)" 55 10 22) ) },
            @{ Text = "Load"; Children = @( @{ Text = "CPU Total"; Value = ("{0:0.0} %" -f (35 + 25 * [math]::Sin($t / 20))).Replace(",", "."); Type = "Load" } ) }
        ) },
        @{ Text = "AMD Radeon(TM) Graphics"; Children = @(
            @{ Text = "Temperatures"; Children = @( (S "GPU Core" 52 8 30) ) }
        ) },
        @{ Text = "Samsung SSD 980 1TB"; Children = @(
            @{ Text = "Temperatures"; Children = @( (S "Temperature" 41 2 60) ) }
        ) },
        @{ Text = "Nuvoton NCT6797D"; Children = @(
            @{ Text = "Temperatures"; Children = @( (S "Motherboard" 36 1 90), (S "System" 33 1 80) ) }
        ) }
    ) }) }
    $obj | ConvertTo-Json -Depth 20 -Compress
}

$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$Puerto/")
$listener.Start()

Write-Host ""
Write-Host "  Temperatura PC funcionando en http://localhost:$Puerto/" -ForegroundColor Green
if ($Demo) { Write-Host "  (modo demo: datos simulados)" -ForegroundColor Yellow }
Write-Host "  Cerra esta ventana o apreta Ctrl+C para detenerlo."
Write-Host ""
if (-not $env:TEMP_NO_ABRIR) { Start-Process "http://localhost:$Puerto/" }

$wc = New-Object System.Net.WebClient
$wc.Encoding = [System.Text.Encoding]::UTF8

try {
    while ($listener.IsListening) {
        $ctx = $listener.GetContext()
        $res = $ctx.Response
        $ruta = $ctx.Request.Url.AbsolutePath
        try {
            if ($ruta -eq "/api") {
                if ($Demo) { $json = Get-DemoJson } else { $json = $wc.DownloadString($Lhm) }
                $bytes = [System.Text.Encoding]::UTF8.GetBytes($json)
                $res.ContentType = "application/json; charset=utf-8"
            }
            elseif ($ruta -eq "/" -or $ruta -eq "/index.html") {
                $bytes = [System.IO.File]::ReadAllBytes($pagina)
                $res.ContentType = "text/html; charset=utf-8"
            }
            else {
                $res.StatusCode = 404
                $bytes = [System.Text.Encoding]::UTF8.GetBytes("No encontrado")
            }
        }
        catch {
            $res.StatusCode = 502
            $res.ContentType = "application/json; charset=utf-8"
            $bytes = [System.Text.Encoding]::UTF8.GetBytes('{"error":"No se pudo leer LibreHardwareMonitor"}')
        }
        $res.Headers.Add("Cache-Control", "no-store")
        $res.ContentLength64 = $bytes.Length
        $res.OutputStream.Write($bytes, 0, $bytes.Length)
        $res.OutputStream.Close()
    }
}
finally {
    $listener.Stop()
}
