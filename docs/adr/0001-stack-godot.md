# ADR 0001 — Stack: Godot 4.7.2, GDScript tipado, Android em retrato

- **Status:** aceito (2026-12-23)

## Contexto
SnacKings é um jogo de celular de batalha automática com dezenas de unidades na tela, arena vertical (as arenas de
referência do image kit são 9:16) e entrega por APK. O mesmo autor já mantém o Black Cat Coffee em Godot 4.7.2,
com ferramentas de teste, export e release prontas.

## Decisão
- Godot **4.7.2-stable**, projeto em `game/`, **GDScript tipado** (declaração sem tipo = erro).
- Renderer **GL Compatibility** (roda em Android antigo e aceita 2D e 3D).
- Retrato, viewport 1080×1920, `canvas_items` + `expand`.
- Código em inglês; documentação e textos de interface em português.

## Consequências
- Ferramentas e CI reaproveitados do Black Cat Coffee, sem plugin nativo (export sem Gradle, ADR 0002).
- Decisão de 2D x 3D da arte fica no ADR 0003.
