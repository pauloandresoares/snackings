# ADR 0002 — Build Android e releases

- **Status:** aceito (2026-12-23)

## Decisão
- Export **sem Gradle** (template padrão do Godot), só **arm64-v8a**, pacote `com.snackings.game`.
- APK debug assinado com a chave de debug do projeto (`~/.android/snackings-debug.keystore`; no CI, o secret
  `DEBUG_KEYSTORE_BASE64`), para cada versão instalar por cima da anterior.
- CI em todo push (importação, compilação, testes, smoke run); export do APK em `develop` e `main`.
- Tag `vX.Y.Z` em `main` → GitHub Release com o APK e as notas da seção do `CHANGELOG.md`. A tag precisa bater com
  `version/name` do preset (o teste `test_version_matches_export_preset` também confere o `project.godot`).

## Consequências
- Plugin nativo (anúncio, login, compra) exigirá Gradle; aí este ADR é revisto.
- Chave de loja e AAB ficam para a publicação na Play Store.
