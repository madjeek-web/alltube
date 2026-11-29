# =============================================================================
#  make-release-checksums.ps1 : fabrique SHA256SUMS.txt pour des fichiers déjà téléchargés
# =============================================================================
#  Quand GitHub fabrique les installateurs (Windows, Linux, Mac) dans un
#  "brouillon de release", tu les télécharges dans UN dossier, puis tu lances ce
#  script : il calcule l'empreinte SHA-256 de chaque fichier et écrit
#  SHA256SUMS.txt dans le même dossier. Tu ajoutes ensuite ce fichier à la release.
#
#     powershell -ExecutionPolicy Bypass -File scripts\make-release-checksums.ps1 -Folder "C:\Users\Anonymous\Desktop\release-1.1.0"
# =============================================================================
param(
    [Parameter(Mandatory = $true)]
    [string]$Folder
)
$ErrorActionPreference = "Stop"
if (-not (Test-Path $Folder)) { throw "Dossier introuvable : $Folder" }

# Tous les fichiers du dossier, sauf SHA256SUMS.txt lui-même.
$files = Get-ChildItem -Path $Folder -File | Where-Object { $_.Name -ne "SHA256SUMS.txt" }
if (-not $files) { throw "Aucun fichier trouve dans $Folder" }

$lines = foreach ($f in ($files | Sort-Object Name)) {
    $hash = (Get-FileHash $f.FullName -Algorithm SHA256).Hash.ToLower()
    "$hash  $($f.Name)"
}
$out = Join-Path $Folder "SHA256SUMS.txt"
# UTF-8 sans BOM, fin de ligne LF : format standard lisible par sha256sum.
[System.IO.File]::WriteAllText($out, (($lines -join "`n") + "`n"), (New-Object System.Text.UTF8Encoding($false)))
Write-Host ""
Write-Host "Fichier cree : $out"
Get-Content $out
