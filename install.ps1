# Instala mi configuracion de Zed en Windows.
#   irm https://raw.githubusercontent.com/yagoEstudios/zed-config/main/install.ps1 | iex
& {
    $ErrorActionPreference = 'Stop'
    $ProgressPreference = 'SilentlyContinue'
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

    $base = 'https://raw.githubusercontent.com/yagoEstudios/zed-config/main'
    $files = 'settings.json', 'keymap.json', 'AGENTS.md'
    $dest = Join-Path $env:APPDATA 'Zed'

    $zed = "$env:LOCALAPPDATA\Programs\Zed", "$env:ProgramFiles\Zed" | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
    if (-not $zed) { $zed = (Get-Command zed -ErrorAction SilentlyContinue | Select-Object -First 1).Source }
    if ($zed) { Write-Host "Zed: $zed" }
    else { Write-Host 'Zed no encontrado; dejo la configuracion lista para cuando lo instales.' }

    $tmp = Join-Path ([IO.Path]::GetTempPath()) ('zed-config-' + [Guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $tmp | Out-Null
    try {
        # Primero se descarga todo: si algo falla, no se cambia nada.
        foreach ($f in $files) { Invoke-WebRequest "$base/$f" -OutFile (Join-Path $tmp $f) -UseBasicParsing }

        New-Item -ItemType Directory -Force -Path $dest | Out-Null
        foreach ($f in $files) {
            $new = Join-Path $tmp $f
            $old = Join-Path $dest $f
            if (Test-Path -LiteralPath $old) {
                if ((Get-FileHash $old).Hash -eq (Get-FileHash $new).Hash) { Write-Host "  igual: $old"; continue }
                $n = 1
                while (Test-Path -LiteralPath "$old.bak$n") { $n++ }
                Copy-Item -LiteralPath $old "$old.bak$n"
                Write-Host "  copia de seguridad: $old.bak$n"
            }
            Copy-Item -LiteralPath $new $old -Force
            Write-Host "  escrito: $old"
        }
    }
    finally { Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue }
}
