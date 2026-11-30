# Frantic Frog — UI (back end)

Godot 4.6. Raiz = `Control` (sem Containers). Front-end mexe nas cenas/temas; a lógica fica nos scripts.

## Máquina de estados
`main.gd` (`StateManager`) + `SCRIPTS/core/ui_state.gd` (ids, modos, tabela de transições).

```
START_LOADING → MENU → SETTINGS ⇄ INFO(overlay)
                     → ALBUM_ALIADOS / ALBUM_ADVERSARIOS
                     → SAVE → LOADING → HUD ⇄ PAUSE(overlay) → SETTINGS / LOADING(reiniciar) / MENU
                                        HUD → VITORIA / DERROTA → LOADING / MENU
```
- `go(estado, data, modo)`: valida a tabela, faz fade, guarda histórico. Modos: `PUSH` (empilha), `REPLACE`, `RESET` (limpa).
- `back()` / ESC / botão voltar do Android: desempilha. `go_home()`: menu + limpa histórico.
- Overlay (`overlay = true`): tela de baixo continua visível. PAUSE pausa a árvore (`get_tree().paused`); HUD é `PAUSABLE`.
- Voltar do overlay manda `data["resume"] = true` (HUD não reinicia a partida).
- Telas herdam `Screen` (`on_enter(data)`, `on_exit()`, `on_back()`, helpers `go/go_back/go_home/quit_game`). Elas nunca mudam de estado sozinhas.

## Nós
- Todo nó que o script usa é **unique name** (`%BtnJogar`): pode mover/renomear o layout sem quebrar.
- `UIButton` (`SCENES/components/ui_button.tscn`): o próprio `Button` é a caixa; filhos `Icon` (TextureRect), `Label`, `SubLabel`. Propriedades: `label_text`, `sub_text`, `icon_texture`, `icon_side`, `icon_flip`, `icon_size`, `padding`, `fit_text`. Cor/forma pelo `theme_type_variation`.
- `UIToggle` (`ui_toggle.tscn`): UIButton + `Track`/`Knob` (Panels). `set_on(bool)`, signal `toggled`.
- `AlbumCard`, `VirtualJoystick` (desenhado por código).

## Themes (`THEMES/`)
- Assets: `asset_button`, `asset_label`, `asset_progress`, `asset_panel`.
  Variações: `ButtonGreen/Blue/Orange/Purple/Red/Wood/Cream`, `LabelTitle/Small/Hint/Dark`, `ProgressBarSmall`, `PanelWood/CardX/Dim/Bar/Dot/DotActive`, `SwitchTrackOn/Off/Knob`.
- `base.tres` = merge dos assets, no nó `main`. Editou um asset? Rode `tools/rebuild_base_theme.gd`.
- Seções (`section_*.tres`): só sobrescrevem tamanhos; ficam na raiz de cada tela.

## Dados
`GameData` (estático): áudio (buses Music/SFX), 3 slots, álbuns, vidas/insetos da partida. Salva em `user://frantic_frog.cfg`.
Gameplay chama `HUD.collect_insect()` / `HUD.lose_life()`. Em build debug o HUD mostra botões `+ Inseto` / `- Vida` para testar vitória/derrota.

## Ferramentas (`tools/`)
- `test_flow.gd`: percorre o fluxo inteiro headless.
- `build_themes.gd`, `build_scenes.gd`: recriam tudo do zero e **sobrescrevem** o que o front editou. Não rode depois de editar.

## Placeholders
Ícone das vidas (icon.svg), ícones de áudio/documentos, arte das cartas, fundos de HUD/Save/Resultado (usa `main.png`), texto do álbum e dos popups.
