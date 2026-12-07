# AGENTS.md — TouchPro

Guia operacional pra qualquer sessão (Claude ou humano) que trabalhar neste projeto.
Ler isto ANTES de mexer em qualquer coisa. Ver também `MEMORY.md` pro histórico/decisões.

## O que é este projeto

TouchPro é um fork do [TouchMyMac](https://github.com/jinghuichen/touchMyMac) de Jinghui Chen, que por sua vez
é baseado no Touch Up de Sebastian Hueber (RWTH Aachen). App macOS que transforma um touchscreen USB em input de verdade.
Foco deste fork: usar o touchscreen no Playback (MultiTracks), mais teclado ABNT2, pinça de 4 dedos e ajustes de ponteiro/scroll.

App renomeado pra **"TouchPro"** (nome exibido e `TouchPro.app`; o bundle ID interno continua
`de.schafe.TouchMyMac` pra não perder configurações salvas). O alvo e o módulo Swift ainda se chamam `TouchMyMac`.

Licença MIT — pode estudar, modificar, redistribuir à vontade.

## Estrutura

```
Core/           TouchUpCore (framework Obj-C/C) — motor de baixo nível
  HIDInterpreter.c          lê dados raw HID do touchscreen USB
  TUCTouchInputManager.m    (maior arquivo, 2250 linhas) orquestra toques → decide tap/scroll/drag/gesture
  TUCCursorUtilities.m      física do cursor/scroll (inertia, filtro de jitter — One Euro filter)
  TUCScreen.m / Touch.m     modelos auxiliares
  TUCTouchDelegate.h        protocolo que conecta o motor à camada Swift

TouchMyMac/     App SwiftUI
  AppDelegate.swift   menu bar, permissões (Accessibility/Input Monitoring), init
  TouchMyMac.swift    teclado flutuante + lógica principal
  SettingsView.swift  tela de configurações
  DebugView.swift     painel de diagnóstico (contador de toques, stream de gestures)

scripts/build_install_run.sh   builda, instala em /Applications, abre — USAR ESTE SEMPRE
```

Fluxo de dados: HID raw → `HIDInterpreter.c` → `TUCTouchInputManager` (decide o gesto) →
`TUCTouchDelegate` → Swift posta eventos de mouse/teclado no macOS.

## Workflow de desenvolvimento (DECIDIDO: Opção B)

**Sempre usar o script**, nunca `⌘R` direto no Xcode:

```bash
cd path/to/TouchPro
scripts/build_install_run.sh
```

Por quê: o script sempre instala no MESMO caminho fixo (`/Applications/TouchPro.app`).
Rodar pelo Xcode (⌘R) usa DerivedData com hash que pode variar — cada caminho diferente
conta como "app diferente" pro TCC (sistema de permissões do macOS), forçando reconceder
Accessibility/Input Monitoring toda vez. Path fixo = permissão concedida 1 vez só.

Ciclo de iteração:
1. Edita código (Edit tool / Xcode só pra ler, não precisa rodar por lá)
2. `scripts/build_install_run.sh` (builda, mata processo antigo, reinstala, relança)
3. Testa na tela touchscreen
4. Repete

Não é hot-reload — cada mudança precisa desse ciclo completo (não há live-feel durante a edição).

## Permissões do macOS necessárias

- **Accessibility** (sempre) — pra controlar mouse/teclado
- **Input Monitoring** (alguns touchscreens) — pra ler dados HID

Concedidas em **System Settings → Privacy & Security → Accessibility** (e Input Monitoring).
Só precisa conceder de novo se o caminho do `.app` mudar — por isso o path fixo importa.
Se algum dia reaparecer o pedido de permissão: checar se não tem instância rodando de outro
caminho (DerivedData do Xcode, outra cópia em /Applications, etc) — remover as entradas velhas
e deixar só `/Applications/TouchPro.app` na lista.

## Git / branches

- Fork: `fva-lb/touchMyMac` (remote `origin`)
- Trabalho vai em branches de feature a partir de `main`, nunca direto em `main`
- Branch atual de exploração: `feature/exploracao-inicial`
- Mudanças de **signing** (DEVELOPMENT_TEAM, etc) no `project.pbxproj` foram feitas pra testes via
  Xcode, mas como adotamos o script (que builda com `CODE_SIGNING_ALLOWED=NO`), o signing do
  projeto não afeta o workflow atual — só importa se alguém voltar a usar ⌘R no Xcode.

## Regras gerais

- Sempre perguntar antes de ações destrutivas (force push, delete de branch, etc) — já é regra
  padrão de segurança, não específica deste projeto.
- Claude-mem (memória entre sessões) estava fora do ar desde 19/nov/2026 (falha de autenticação
  do observer) — por isso a persistência de contexto deste projeto é via `AGENTS.md` +
  `MEMORY.md` no repo, não via memória do Claude. Se isso for corrigido no futuro, pode
  complementar, mas manter estes arquivos como fonte de verdade.
