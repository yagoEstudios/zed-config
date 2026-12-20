# zed-config

Mi configuración de [Zed](https://zed.dev). Si ya hay otra, se guarda una copia `.bakN`.

## 1. Instalar Zed

Windows:

```powershell
winget install -e --id ZedIndustries.Zed
```

macOS:

```sh
brew install --cask zed
```

Linux:

```sh
curl -f https://zed.dev/install.sh | sh
```

## 2. Instalar la configuración

Windows (PowerShell):

```powershell
irm https://raw.githubusercontent.com/yagoEstudios/zed-config/main/install.ps1 | iex
```

macOS / Linux:

```sh
curl -fsSL https://raw.githubusercontent.com/yagoEstudios/zed-config/main/install.sh | sh
```
