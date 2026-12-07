# TouchPro

**Use a USB touchscreen on your Mac the way you use an iPad. Tuned for Playback by MultiTracks.**

TouchPro turns an external USB touchscreen into a real macOS input device. It reads the raw HID touch data and turns it
into clicks, scrolling with inertia, dragging, multi-finger gestures, shortcut triggers and an on-screen keyboard.

[Português](#português)

## Credits

TouchPro is a fork of [**TouchMyMac**](https://github.com/jinghuichen/touchMyMac) by **Jinghui Chen**, which is itself based on
**Touch Up** and TouchUpCore by [**Sebastian Hueber**](https://github.com/shueber/Touch-Up) (RWTH Aachen).
Thank you both: nearly everything under the hood is their work. The original copyright notices are kept in [LICENSE](LICENSE)
and in the source files; see also [NOTICE](NOTICE.md).

I also learned a lot from [**TouchBridge**](https://github.com/theofanisv/touch-bridge) by **theofanisv** (MIT). Its way of
delivering touches straight to an app while the pointer stays put (and warping the pointer only when it has to), its smooth scrolling
with inertia and its distance-based tap-versus-scroll decision were the inspiration for the Direct Touch mode, the smooth scroll engine
and the tap handling here. Those parts are written for TouchPro rather than copied. Thank you for the open code.

## What this fork adds

- **Built to work with Playback** (MultiTracks): vertical and horizontal scrolling in lists such as Repertório, taps that land
  on the small buttons, and scrolling in apps in the background.
- **Direct Touch**: one switch for automatic delivery. With it on, the pointer stays on its own screen while you touch another
  one. With it off, the pointer follows your finger.
- **Pointer Always Follows Finger**, with an option to hide the pointer while you scroll something (not on the desktop).
- **ABNT2 and layout-aware floating keyboard**: the keyboard on screen follows the layout your Mac uses (Brazilian ABNT2 with the
  inverted-L Return key, Brazilian Pro, US) and the globe key cycles through every keyboard you have enabled.
- **Four-finger pinch opens Apps**, and spreading the fingers closes it.
- **Show/hide pointer gesture of your choice**: three or four fingers held for a second, or five fingers held briefly, or off.
- **Reverse the direction** of the three-finger swipe between desktops.
- **Secondary Click** in one picker: two-finger tap, one-finger hold for a second, both, or off.
- **YouTube in Chromium browsers**: double tap on the left or right third of the video skips 10 seconds, double tap in the
  middle toggles full screen, holding speeds it up to 2x, as on a tablet.
- **QuickTime Player**: its playback controls work with touch, and a double tap on the video plays or pauses.
- **Brazilian Portuguese interface** (and Simplified Chinese), chosen in Settings.
- **Settings with nested options**: sub-options appear under their parent, revealed by an arrow, and each shortcut has its own
  on/off switch.

## Download

**One command** (it asks before installing; Apple silicon, no Xcode needed):

```bash
curl -fsSL https://raw.githubusercontent.com/fva-lb/TouchPro/main/install.sh | bash
```

It finds the latest release, checks the SHA-256, installs `TouchPro.app` in `/Applications`, removes the quarantine flag and opens
the Accessibility settings, where you turn TouchPro on (only you can do that step). If you prefer to read the script first:
`curl -fsSL https://raw.githubusercontent.com/fva-lb/TouchPro/main/install.sh -o install.sh && less install.sh && bash install.sh`.

**By hand:** download **TouchPro-macOS-unsigned.zip** from [Releases](https://github.com/fva-lb/TouchPro/releases), unzip, drag
**TouchPro.app** to `/Applications`, and because the build is not notarized open it once with right click → **Open**, or run
`xattr -dr com.apple.quarantine /Applications/TouchPro.app`. Then allow it in **System Settings → Privacy & Security → Accessibility**.

The app is only ad-hoc signed, so you trust this repository and its owner when you run it; the code is open for you to read.

## Install and build (from source)

Requires macOS 12 or later and an external USB touchscreen.

```bash
git clone https://github.com/fva-lb/TouchPro.git
cd TouchPro
scripts/build_install_run.sh
```

The script builds the app, installs it to `/Applications/TouchPro.app` and opens it. Then allow TouchPro in
**System Settings → Privacy & Security → Accessibility** (and **Input Monitoring** if your screen needs it).
After a rebuild macOS may ask again: remove TouchPro from the list and add it back.

## Good to know

- TouchPro is **not signed or notarized**: build it from source with the script above.
- It needs **Accessibility** permission (and **Input Monitoring** for some screens). It does not use the network.
- It relies on **undocumented macOS APIs** (for example `CGEventSetWindowLocation`, hiding the pointer while another app is
  in front, and the Desktop-swipe events), so a macOS update can break parts of it, and it cannot be sold on the App Store.
- Some panels (for example UPERFECT/Hotlotus) stay in multi-touch mode after the app quits, and macOS touch stays dead until
  the touch USB cable is replugged. TouchPro tells you when you quit.

## License

[MIT](LICENSE). Copyright © 2024 Sebastian Hueber, © 2026 Jinghui Chen, © 2026 fva-lb.

---

## Português

**TouchPro** usa uma tela de toque USB no Mac como você usa um iPad, ajustado para o Playback da MultiTracks.

É um fork do [TouchMyMac](https://github.com/jinghuichen/touchMyMac), de Jinghui Chen, que se baseia no Touch Up e no TouchUpCore de
[Sebastian Hueber](https://github.com/shueber/Touch-Up). Obrigado aos dois: o que está por baixo é, quase todo, trabalho deles.

Também aprendi muito com o [**TouchBridge**](https://github.com/theofanisv/touch-bridge), de theofanisv (MIT): a entrega do toque direto ao app
com o ponteiro parado (e o ponteiro só viaja quando precisa), o scroll suave com inércia e a decisão de toque ou scroll por distância inspiraram o
Direct Touch, o motor de scroll suave e o tratamento de toques deste projeto. Essas partes foram escritas para o TouchPro, não copiadas. Obrigado por abrir o código.

**O que este fork acrescenta:** uso no Playback (scroll no Repertório, toque em botões pequenos, scroll em segundo plano), Direct Touch
automático (o ponteiro fica na própria tela) e a opção de o ponteiro sempre seguir o dedo, teclado virtual que acompanha o layout do Mac
(ABNT2 com Enter em L, Brazilian Pro, US) e globo que passa por todos os teclados, pinça de 4 dedos para abrir os Apps, gesto de mostrar e
esconder o ponteiro à sua escolha, inverter o swipe de 3 dedos entre mesas, clique secundário em um seletor só (dois dedos, um dedo
segurando 1 s, os dois ou desligado) e configurações com opções aninhadas.

**Baixar pronto (um comando, pergunta antes de instalar):** `curl -fsSL https://raw.githubusercontent.com/fva-lb/TouchPro/main/install.sh | bash`. Ele acha a última versão, confere o SHA-256, instala em `/Applications`, tira a quarentena e abre os ajustes de Acessibilidade, onde só você pode ligar o TouchPro. Ou baixe o zip em [Releases](https://github.com/fva-lb/TouchPro/releases), arraste o TouchPro.app para `/Applications` e abra a primeira vez com botão direito → Abrir (o app não é notarizado).

**Compilar:** `scripts/build_install_run.sh` compila, instala em `/Applications/TouchPro.app` e abre. Depois permita o TouchPro em
Ajustes do Sistema → Privacidade e Segurança → Acessibilidade (e Monitoramento de Entrada, se a sua tela precisar).
