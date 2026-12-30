# Paketkan server tanpa plugin native Flutter.
$ErrorActionPreference='Stop'
$akar=Split-Path -Parent $PSScriptRoot
$target=Join-Path $akar 'build/server'
New-Item -ItemType Directory -Force "$target/lib","$target/bin" | Out-Null
foreach($nama in 'identitas','layanan','jaringan'){
 Copy-Item "$akar/lib/$nama.dart" "$target/lib"
}
Copy-Item "$akar/bin/server.dart" "$target/bin"
"name: ngojek`nenvironment:`n  sdk: ^3.13.1`ndependencies:`n  cryptography: 2.9.0" | Set-Content "$target/pubspec.yaml" -Encoding ascii
Push-Location $target
try{
 dart pub get --offline
 if($LASTEXITCODE){dart pub get}
 if($LASTEXITCODE){throw "Dependensi tidak tersedia"}
 dart compile exe bin/server.dart -o Ngojek-Server.exe
 if($LASTEXITCODE){throw "Kompilasi gagal"}
}finally{Pop-Location}
