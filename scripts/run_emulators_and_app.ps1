<#
Helper script to start Firebase emulators and run the Flutter app (Windows PowerShell).
Usage: from project root run: .\scripts\run_emulators_and_app.ps1
#>

param(
    [switch]$StartOnly,
    [switch]$NoFlutter
)

Write-Host "Starting Firebase emulators..."
# Start emulators in a new window so the script can continue
Start-Process -NoNewWindow -FilePath "firebase" -ArgumentList "emulators:start" -WorkingDirectory (Get-Location)

# Wait a short time to let emulators boot (adjust if needed)
Start-Sleep -Seconds 2

if ($NoFlutter) {
    Write-Host "Emulators started (not launching Flutter because -NoFlutter was passed)."
    exit 0
}

Write-Host "Launching Flutter (Windows) with USE_FIREBASE_EMULATOR=true..."
flutter run -d windows --dart-define=USE_FIREBASE_EMULATOR=true

Write-Host "Done."