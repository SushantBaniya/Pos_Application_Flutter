
param(
    [string[]]$Features = @()
)

$LIB = Join-Path (Get-Location) "lib"

$CORE_DIRS = @(
    "core/constants",
    "core/errors",
    "core/network",
    "core/providers",
    "core/router",
    "core/theme",
    "core/utils",
    "shared/widgets",
    "shared/models"
)

foreach ($dir in $CORE_DIRS) {
    New-Item -ItemType Directory -Force -Path "$LIB/$dir" | Out-Null
}

if (!(Test-Path "$LIB/app.dart")) {
@'
import 'package:flutter/material.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: Scaffold());
  }
}
'@ | Set-Content "$LIB/app.dart"
}

if (!(Test-Path "$LIB/core/network/dio_client.dart")) {
@'
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final dioProvider = Provider<Dio>((ref) {
  return Dio(BaseOptions(
    baseUrl: 'https://api.example.com',
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 15),
  ));
});
'@ | Set-Content "$LIB/core/network/dio_client.dart"
}

foreach ($feature in $Features) {

    $layers = @(
        "data/models",
        "data/repositories",
        "data/datasources",
        "domain/entities",
        "domain/repositories",
        "presentation/providers",
        "presentation/screens",
        "presentation/widgets"
    )

    foreach ($layer in $layers) {
        $path = Join-Path "$LIB/features/$feature" $layer
        New-Item -ItemType Directory -Force -Path $path | Out-Null
    }

    Write-Host "Created feature: $feature" -ForegroundColor Green
}

Write-Host "Project structure created successfully!" -ForegroundColor Cyan
