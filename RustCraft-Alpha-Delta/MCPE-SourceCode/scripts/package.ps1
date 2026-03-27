param(
    [string]$Target = "windows"
)

$Root = Split-Path -Parent $MyInvocation.MyCommand.Path | Split-Path -Parent
$Rp = Join-Path $Root 'rust-port'
$Data = Join-Path $Root 'data'
$Dist = Join-Path $Root 'dist'
$Installer = Join-Path $Root 'installer'

if (-not (Test-Path $Rp)) { Write-Error "Could not find $Rp"; exit 1 }

Push-Location $Rp
Write-Host "Building RustCraft for $Target..." -ForegroundColor Green
cargo build --release
Pop-Location

New-Item -ItemType Directory -Force -Path $Dist | Out-Null

switch ($Target) {
    'windows' {
        $pkg = Join-Path $Dist 'rustcraft-windows-x86_64'
        Remove-Item -Recurse -Force -ErrorAction SilentlyContinue $pkg
        New-Item -ItemType Directory -Path $pkg | Out-Null
        
        # Copy binary
        $binary = @(
            Join-Path $Rp 'target\release\rustcraft.exe',
            Join-Path $Rp 'target\release\rustcraft'
        ) | Where-Object { Test-Path $_ } | Select-Object -First 1
        
        if ($binary) {
            Copy-Item -Path $binary -Destination $pkg
        } else {
            Write-Error "Could not find rustcraft binary"
            exit 1
        }
        
        # Copy data
        Copy-Item -Path $Data -Destination (Join-Path $pkg 'data') -Recurse
        
        # Create ZIP
        $zip = Join-Path $Dist 'rustcraft-windows-x86_64.zip'
        if (Test-Path $zip) { Remove-Item $zip }
        Compress-Archive -Path (Join-Path $pkg '*') -DestinationPath $zip
        Write-Host "✓ Packaged: $zip" -ForegroundColor Green
        
        # Try to create installer
        $makensis = @(
            'C:\Program Files (x86)\NSIS\makensis.exe',
            'C:\Program Files\NSIS\makensis.exe'
        ) | Where-Object { Test-Path $_ } | Select-Object -First 1
        
        $nsiScript = Join-Path $Installer 'rustcraft.nsi'
        if ($makensis -and (Test-Path $nsiScript)) {
            $installer = Join-Path $Dist 'rustcraft-windows-x86_64-installer.exe'
            & $makensis "/DOUTFILE=$installer" $nsiScript
            Write-Host "✓ Created installer: $installer" -ForegroundColor Green
        } elseif (-not (Test-Path $nsiScript)) {
            Write-Host "⚠ NSIS script not found, skipping installer creation" -ForegroundColor Yellow
        } else {
            Write-Host "⚠ makensis not found, skipping installer creation" -ForegroundColor Yellow
            Write-Host "   To create an installer, install NSIS: https://nsis.sourceforge.io/" -ForegroundColor Yellow
        }
        
        Write-Host ""
        Write-Host "Build artifacts in: $Dist" -ForegroundColor Green
        Get-ChildItem $Dist -Filter 'rustcraft*' | ForEach-Object { Write-Host $_.FullName }
    }
    'macos' {
        $pkg = Join-Path $Dist 'rustcraft-macos'
        Remove-Item -Recurse -Force -ErrorAction SilentlyContinue $pkg
        New-Item -ItemType Directory -Path $pkg | Out-Null
        Copy-Item -Path (Join-Path $Rp 'target/release/rustcraft') -Destination $pkg
        Copy-Item -Path $Data -Destination (Join-Path $pkg 'data') -Recurse
        $zip = Join-Path $Dist 'rustcraft-macos-x86_64.zip'
        if (Test-Path $zip) { Remove-Item $zip }
        Compress-Archive -Path (Join-Path $pkg '*') -DestinationPath $zip
        Write-Host "✓ Packaged: $zip" -ForegroundColor Green
    }
    'linux' {
        $pkg = Join-Path $Dist 'rustcraft-linux-x86_64'
        Remove-Item -Recurse -Force -ErrorAction SilentlyContinue $pkg
        New-Item -ItemType Directory -Path $pkg | Out-Null
        Copy-Item -Path (Join-Path $Rp 'target/release/rustcraft') -Destination $pkg
        Copy-Item -Path $Data -Destination (Join-Path $pkg 'data') -Recurse
        $zip = Join-Path $Dist 'rustcraft-linux-x86_64.zip'
        if (Test-Path $zip) { Remove-Item $zip }
        Compress-Archive -Path (Join-Path $pkg '*') -DestinationPath $zip
        Write-Host "✓ Packaged: $zip" -ForegroundColor Green
    }
    default {
        Write-Error "Unsupported target: $Target"
        exit 1
    }
}

