Write-Host "--- INICIANDO REFACTORIZACION MASIVA (V2) ---" -ForegroundColor Cyan
Write-Host "Ignorando carpetas de sistema (.gradle, .idea, build)..." -ForegroundColor Gray

$rootPath = Get-Location
$oldPackage = "com.astilla"
$newPackage = "com.gsaucedo"
$oldDirName = "astilla"
$newDirName = "gsaucedo"

# Extensiones de archivos a buscar
$extensions = @("*.kt", "*.java", "*.xml", "*.kts", "*.gradle", "*.pro")

# Carpetas que NO debemos tocar
$ignoredFolders = @("\\.gradle", "\\.idea", "\\build", "\\.git")

Write-Host "1. Reemplazando texto en archivos..." -ForegroundColor Yellow

# Obtenemos los archivos pero filtramos las carpetas prohibidas
$files = Get-ChildItem -Path $rootPath -Recurse -Include $extensions | Where-Object {
    $path = $_.FullName
    $skip = $false
    foreach ($ignore in $ignoredFolders) {
        if ($path -match $ignore) { $skip = $true; break }
    }
    -not $skip # Solo pasa si no está en la lista de ignorados
}

foreach ($file in $files) {
    try {
        $content = Get-Content -Path $file.FullName -Raw
        if ($content -match $oldPackage) {
            # Reemplazo seguro
            $newContent = $content -replace $oldPackage, $newPackage
            Set-Content -Path $file.FullName -Value $newContent -Encoding UTF8 -Force
            Write-Host "Modificado: $($file.Name)" -ForegroundColor Gray
        }
    }
    catch {
        Write-Host "Saltando archivo ocupado: $($file.Name)" -ForegroundColor DarkGray
    }
}

Write-Host "`n2. Buscando y renombrando directorios..." -ForegroundColor Yellow

# Buscamos directorios 'astilla', ignorando también las carpetas de build/cache
$directories = Get-ChildItem -Path $rootPath -Recurse -Directory | Where-Object { 
    $_.Name -eq $oldDirName -and 
    $_.FullName -notmatch "\\.gradle" -and 
    $_.FullName -notmatch "\\build" -and 
    $_.FullName -notmatch "\\.idea"
}

if ($directories) {
    foreach ($dir in $directories) {
        $newPath = Join-Path -Path $dir.Parent.FullName -ChildPath $newDirName
        try {
            if (Test-Path $newPath) {
                Write-Host "La carpeta destino ya existe, fusionando..." -ForegroundColor Magenta
                Move-Item -Path "$($dir.FullName)\*" -Destination $newPath -Force
                Remove-Item -Path $dir.FullName -Force -Recurse
            }
            else {
                Rename-Item -Path $dir.FullName -NewName $newDirName
                Write-Host "Carpeta renombrada: $($dir.FullName) -> $newDirName" -ForegroundColor Green
            }
        }
        catch {
             Write-Host "No se pudo renombrar: $($dir.FullName) (Quizás está en uso)" -ForegroundColor Red
        }
    }
} else {
    Write-Host "No se encontraron más carpetas para renombrar." -ForegroundColor Gray
}

Write-Host "`n--- LISTO ---" -ForegroundColor Cyan
Read-Host -Prompt "Presiona Enter para salir"