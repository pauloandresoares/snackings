# SnacKings

Jogo de celular (Android, retrato): batalha automática entre dois exércitos de comidas numa arena de cozinha.
A cada rodada o jogador escolhe cartas de tropas ou bônus; quem vence a rodada tira uma cereja do adversário.

- Protótipo jogável (HTML): [docs/guerra-na-cozinha.html](docs/guerra-na-cozinha.html)
- Arte e referências: repositório `snackings-image-kit` (ao lado: `../snackings-image-kit/`)
- Ambiente e comandos: [docs/ENVIRONMENT.md](docs/ENVIRONMENT.md)
- Decisões: [docs/adr/](docs/adr/)
- Versões: [CHANGELOG.md](CHANGELOG.md)

## Comandos
```bash
tools/preflight.sh                 # inventário das ferramentas (só leitura)
tools/setup-godot.sh [--templates] # Godot fixado (+ templates Android), sem sudo
tools/test.sh [filtro]             # importação, compilação tipada, testes e smoke run
godot --path game --editor         # editor
tools/build-apk.sh [--install]     # APK debug em builds/snackings-<versão>.apk
tools/publish-release.sh vX.Y.Z    # fallback manual do release.yml
```

## Branches e releases
- `main`: versões publicadas (tags `vX.Y.Z`); `develop`: integração; `feature/<slug>`: trabalho.
- CI (`.github/workflows/ci.yml`) roda os testes em todo push e exporta o APK em `develop` e `main`.
- Tag `vX.Y.Z` em `main` gera o GitHub Release com o APK (`.github/workflows/release.yml`). A tag precisa bater com
  `version/name` de `game/export_presets.cfg` e ter a seção `## [X.Y.Z]` no `CHANGELOG.md`.
