# Ambiente

## Versões fixadas
- Godot **4.7.2-stable** (editor e templates de export). `tools/setup-godot.sh` baixa e confere o SHA-512.
- JDK 17 (`~/Ferramentas/jdk-17`, ou `tools/setup-godot.sh --jdk`) e Android SDK (`~/Android/Sdk`, build-tools 34+).
- Blender 5.x para os personagens (ADR 0003).

## Primeira vez numa máquina
```bash
tools/preflight.sh
tools/setup-godot.sh --templates --jdk
# chave de debug do projeto (uma vez por máquina; nunca vai para o Git)
keytool -genkeypair -keystore ~/.android/snackings-debug.keystore -storepass android -keypass android \
  -alias androiddebugkey -dname "CN=Android Debug,O=Android,C=US" -keyalg RSA -keysize 2048 -validity 10000 -noprompt
tools/test.sh && tools/build-apk.sh
```

## Release no GitHub
O `release.yml` assina o APK com a mesma chave de debug, para o APK atualizar por cima do instalado. Ela fica no
secret `DEBUG_KEYSTORE_BASE64` do repositório:
```bash
base64 -w0 ~/.android/snackings-debug.keystore | gh secret set DEBUG_KEYSTORE_BASE64 -R pauloandresoares/snackings
```
Para publicar: suba `version/name` e `version/code` em `game/export_presets.cfg` e `config/version` em
`game/project.godot`, escreva a seção `## [X.Y.Z]` no `CHANGELOG.md`, faça o merge em `main` e crie a tag `vX.Y.Z`.
Chave de loja e AAB ficam para quando o jogo for para a Play Store.
