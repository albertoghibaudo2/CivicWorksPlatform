# Sync skills from Paperclip location to working directory
Write-Host "Syncing skills..." -ForegroundColor Cyan

$sourcePath = "D:\Proyecto\PaperClip\paperclip\skills"
$destPath = "C:\Users\PC\.config\opencode\skills"

if (-not (Test-Path $sourcePath)) {
    Write-Host "ERROR: Source path does not exist: $sourcePath" -ForegroundColor Red
    exit
}

Write-Host "Source: $sourcePath" -ForegroundColor Green
Write-Host "Dest:  $destPath" -ForegroundColor Green

# Copy the entire directory recursively
Copy-Item $sourcePath -Destination $destPath -Recurse -Force

Write-Host "`nSkills synced successfully!" -ForegroundColor Green
Write-Host ""
Write-Host "Now verifying..." -ForegroundColor Cyan

# Verify a few skills
$verifiedSkills = @()
$failedSkills = @()

foreach ($skillDir in Get-ChildItem $destPath) {
    $content = Get-Content (Join-Path $destPath $skillDir.Name -Encoding Default) -Raw
    if ($null -ne $content) {
        $verifiedSkills += $skillDir.Name
    } else {
        $failedSkills += $skillDir.Name
    }
}

Write-Host "Verified skills: $($verifiedSkills.Count)" -ForegroundColor Green
if ($failedSkills.Count -gt 0) {
    Write-Host "Failed to verify: $($failedSkills.Count)" -ForegroundColor Yellow
}

# Quick diff check for a few files
Write-Host "`nSample validation (first skill):" -ForegroundColor Cyan
$autoplanContent = Get-Content (Join-Path $destPath "autoplan\SKILL.md" -Encoding Default) -Raw
if ($autoplanContent -match 'D:\Proyecto\PaperClip') {
    Write-Host "autoplan SKILL.md matches Paperclip location!" -ForegroundColor Green
} else {
    Write-Host "WARNING: autoplan content may not match origin!" -ForegroundColor Yellow
}
