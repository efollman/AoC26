$ErrorActionPreference = 'Stop'

Push-Location $PSScriptRoot
try {
    $outputFile = Join-Path $PSScriptRoot 'run_times_windows_laptop.txt'
    [System.IO.File]::WriteAllText($outputFile, '')

    zig build -Doptimize=fast
    if ($LASTEXITCODE -ne 0) {
        throw "zig build failed with exit code $LASTEXITCODE"
    }

    $executable = Join-Path $PSScriptRoot 'zig-out\bin\AoC26.exe'
    for ($day = 1; $day -le 3; $day++) {
        $totalMilliseconds = 0.0
        for ($run = 1; $run -le 10; $run++) {
            $stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
            & $executable $day > $null
            $exitCode = $LASTEXITCODE
            $stopwatch.Stop()

            if ($exitCode -ne 0) {
                throw "AoC26 failed for day $day with exit code $exitCode"
            }

            $totalMilliseconds += $stopwatch.Elapsed.TotalMilliseconds
        }

        $average = ($totalMilliseconds / 10).ToString(
            'F3',
            [System.Globalization.CultureInfo]::InvariantCulture
        )
        $line = "day ${day}: $average ms"
        Add-Content -LiteralPath $outputFile -Value $line
        Write-Output $line
    }
}
finally {
    Pop-Location
}
