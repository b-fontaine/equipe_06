# Bilan de santé du projet : git pull, dépendances, tests, puis état courant du JOURNAL.md.
# Lancement (une seule commande, depuis la racine du projet) :
#   powershell -ExecutionPolicy Bypass -File tool\checkup.ps1
# Les tests passent par Chrome : `flutter test` est bloqué sur Windows (flutter_tester.exe).

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
Set-Location (Split-Path -Parent $PSScriptRoot)
$echecs = 0

function Lancer($titre, [scriptblock]$commande) {
    Write-Host ""
    Write-Host "=== $titre ===" -ForegroundColor Cyan
    & $commande
    if ($LASTEXITCODE -eq 0) {
        Write-Host "OK" -ForegroundColor Green
    } else {
        Write-Host "ÉCHEC (code $LASTEXITCODE)" -ForegroundColor Red
        $script:echecs++
    }
}

Lancer "1/3 git pull" { git pull --ff-only }
Lancer "2/4 flutter pub get" { flutter pub get }
# Génère les fichiers *.g.dart (drift, etc.) absents du dépôt ; --force-jit contourne le blocage de Windows.
Lancer "3/4 build_runner (génération du code)" { dart run build_runner build --force-jit --delete-conflicting-outputs }
Lancer "4/4 flutter test (dans Chrome)" { flutter test --platform chrome }

# Affiche la section « État courant » du journal, jusqu'à la section suivante.
Write-Host ""
Write-Host "=== État courant (JOURNAL.md) ===" -ForegroundColor Cyan
$dedans = $false
foreach ($ligne in Get-Content 'JOURNAL.md' -Encoding UTF8) {
    if ($ligne -match '^## ') {
        if ($dedans) { break }
        $dedans = $ligne -match '^## État courant'
        continue
    }
    if ($dedans) { Write-Host $ligne }
}

Write-Host ""
if ($echecs -eq 0) {
    Write-Host "Bilan : tout est vert." -ForegroundColor Green
} else {
    Write-Host "Bilan : $echecs étape(s) en échec, voir ci-dessus." -ForegroundColor Red
}
exit $echecs
