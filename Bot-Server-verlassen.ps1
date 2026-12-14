# Discord-Bot: alle Server verlassen
# Start: Rechtsklick auf die Datei -> "Mit PowerShell ausfuehren"

$api = "https://discord.com/api/v10"

function Get-AllGuilds($h) {
    $all = @(); $after = "0"
    do {
        $page = @(Invoke-RestMethod -Uri "$api/users/@me/guilds?limit=200&after=$after" -Headers $h)
        $all += $page
        if ($page.Count -gt 0) { $after = $page[-1].id }
    } while ($page.Count -eq 200)
    return $all
}

function Invoke-LeaveAll {
    # --- Token abfragen (wird beim Tippen nicht angezeigt) ---
    $sec = Read-Host "TOKEN " -AsSecureString
    $bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec)
    $token = [Runtime.InteropServices.Marshal]::PtrToStringAuto($bstr)
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
    $token = $token.Trim().Trim('"').Trim("'") -replace '^Bot\s+', ''
    if (-not $token) { Write-Host "Kein Token eingegeben." -ForegroundColor Red; return }

    # Bot-Tokens brauchen das Praefix "Bot "
    $h = @{
        Authorization = "Bot $token"
        "User-Agent"  = "DiscordBot (local-script, 1.0)"
    }

    # --- Token pruefen ---
    try {
        $me = Invoke-RestMethod -Uri "$api/users/@me" -Headers $h
    } catch {
        Write-Host "Token ungueltig (401)." -ForegroundColor Red; return
    }
    if (-not $me.bot) { Write-Host "Das ist kein Bot-Token." -ForegroundColor Red; return }
    Write-Host "Angemeldet als Bot: $($me.username)" -ForegroundColor Green

    # --- Server holen ---
    try { $guilds = @(Get-AllGuilds $h) } catch {
        Write-Host "Serverliste konnte nicht geladen werden: $($_.Exception.Message)" -ForegroundColor Red; return
    }
    Write-Host "Der Bot ist auf $($guilds.Count) Server(n). Verlasse alle ..."
    $owned = @($guilds | Where-Object { $_.owner })
    if ($owned.Count -gt 0) {
        Write-Host "Achtung: Der Bot ist Besitzer von $($owned.Count) Server(n): $(($owned | ForEach-Object { $_.name }) -join ', ')" -ForegroundColor Yellow
    }

    # --- Verlassen, mit Rate-Limit-Behandlung ---
    $ok = 0; $fail = @()
    foreach ($g in $guilds) {
        $done = $false; $tries = 0
        while (-not $done -and $tries -lt 5) {
            $tries++
            try {
                Invoke-RestMethod -Method Delete -Uri "$api/users/@me/guilds/$($g.id)" -Headers $h | Out-Null
                Write-Host "Verlassen: $($g.name)" -ForegroundColor Green
                $ok++; $done = $true
            } catch {
                $code = 0
                if ($_.Exception.Response) { $code = [int]$_.Exception.Response.StatusCode }
                if ($code -eq 429) {
                    $wait = 3
                    try { $wait = [double](($_.ErrorDetails.Message | ConvertFrom-Json).retry_after) } catch {}
                    Write-Host "Rate-Limit, warte $wait s ..." -ForegroundColor Yellow
                    Start-Sleep -Milliseconds ([int]($wait * 1000) + 250)
                } else {
                    $why = $_.Exception.Message
                    try {
                        $err = $_.ErrorDetails.Message | ConvertFrom-Json
                        if ($err.message) { $why = "HTTP $code - $($err.message) (Code $($err.code))" }
                    } catch {}
                    if ($g.owner) { $why += " -> Bot ist BESITZER dieses Servers und kann ihn nicht verlassen" }
                    $fail += "$($g.name): $why"
                    $done = $true
                }
            }
        }
        Start-Sleep -Milliseconds 600
    }

    # --- Ergebnis ---
    Write-Host ""
    Write-Host "==============================" -ForegroundColor Cyan
    Write-Host " $ok von $($guilds.Count) Server(n) verlassen" -ForegroundColor Cyan
    Write-Host "==============================" -ForegroundColor Cyan
    if ($fail.Count -gt 0) {
        Write-Host "Fehlgeschlagen:" -ForegroundColor Red
        $fail | ForEach-Object { Write-Host "  - $_" }
    }
    try {
        $rest = @(Get-AllGuilds $h)
        Write-Host "Noch auf Servern: $($rest.Count)"
    } catch {
        Write-Host "Kontrollabfrage fehlgeschlagen: $($_.Exception.Message)" -ForegroundColor Red
    }
}

# --- Hauptschleife ---
do {
    Write-Host ""
    Invoke-LeaveAll
    Write-Host ""
    $again = Read-Host "Nochmal? (j/n)"
} while ($again.Trim().ToLower() -in @("j", "ja", "y", "yes"))

Write-Host "Beendet."
