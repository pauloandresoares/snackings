# ADR 0003 — Personagens em 3D (Blender) e plateia animada por shader

- **Status:** proposto (2026-12-23), aguardando o Paulo

## Contexto
- 8 personagens, 2 times, várias animações cada (parado, andar, atacar, dano, morrer, comemorar) e efeitos próprios
  (bafo de fogo, explosão, esguicho, cura).
- No image kit, 6 dos 8 personagens têm folha em 3D de massinha/vinil e as arenas também são 3D. Os personagens são
  formas simples (caixa, cilindro, esfera, pote) com bracinhos e botinhas, e as folhas já trazem as peças separadas.
- A troca de time muda só a faixa e as peças que eram azuis.
- Arena vertical com dezenas de unidades andando em qualquer direção sobre a tábua.

## Proposta
**Personagens: modelados no Blender e usados em 3D de verdade no Godot.**
- Modelagem por script Python no Blender (formas simples, reproduzíveis), fonte `.blend` em `art_source/` (LFS),
  export glTF `.glb` para `game/assets/characters/`.
- **Um rig só para todos** (corpo, 2 braços, 2 pernas, faixa e acessório) → as animações básicas são feitas uma vez
  e servem aos 8; só os ataques especiais são próprios.
- **Time = troca de material**, não de modelo: a faixa e as peças de time usam um material com a cor do time.
- No jogo: câmera fixa inclinada sobre a tábua, unidades 3D low-poly (~2–4 mil triângulos), sombra simples
  (blob), acabamento de massinha por shader (brilho suave + contorno opcional).
- Por que não sprites pré-renderizados: 8 personagens × 6+ animações × várias direções × 2 times viraria milhares de
  quadros; em 3D qualquer direção, cor de time e efeito saem de graça, e 40–60 unidades simples rodam bem no
  renderer Compatibility.
- Isso fixa o **estilo 3D**; as folhas 2D ficam como conceito.

**Plateia: não são personagens completos.**
- Torcedores como **cartões (billboards)** de comidinhas, 15–20 tipos, renderizados do Blender ou recortados das
  artes de arena, desenhados num único `MultiMeshInstance3D` (uma chamada de desenho para centenas de torcedores).
- Animação **no shader**: pulinho, balanço e bandeirinha com fase aleatória por torcedor (dados por instância),
  sem custo de CPU.
- **Reage ao jogo** por um valor de empolgação: explosão ou unidade grande caindo → pulo geral; vitória → a torcida
  do time vencedor levanta as bandeiras; ola no começo da rodada.
- Juiz (torradeira, luva de forno) animado à parte, no mesmo pipeline dos personagens.
- Fundo (parede, balcão, forno) como pintura em camadas, com a arquibancada separada para a plateia ficar por cima.

## Alternativa
**2D recortado (Skeleton2D)** a partir das folhas de peças: mais leve de produzir no começo, mas só com vista de
frente/costas e espelhamento, e cada animação e time multiplicam trabalho de pintura. Faz sentido se o estilo
escolhido for o 2D.

## Primeiro passo se aprovado
Protótipo de um personagem (Hambúrguer) no Blender com rig, parado e andando, e uma cena Godot com a tábua, a câmera
e 20 torcedores animados, para aprovar o visual antes de fazer os 8.
