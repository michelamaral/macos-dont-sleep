<p align="center"><img src="Resources/icon.png" width="160" alt="Ícone do Dont Sleep: uma xícara de café acordada sob a lua"></p>

# Dont Sleep

[English](README.md) | **Português (Brasil)**

App de barra de menu para macOS que impede o Mac de dormir enquanto há internet.

Serve para deixar um Mac acessível à distância. Se a internet cai, ficar acordado só gasta bateria, então o app deixa o Mac dormir.

## Uso

Clique no ícone da barra para alternar o modo. Clique com o botão direito para abrir o menu.

| Na barra | Significado | O Mac dorme? |
|---|---|---|
| **Padrão** | O modo está desligado | Sim, normalmente |
| **Nunca dorme** | O modo está ligado e há internet | Não; só a tela apaga |
| **Sem internet** | O modo está ligado, mas a conexão caiu | Sim, até a conexão voltar |

O app abre no início da sessão e lembra o último modo.

### Configurações

Clique com o botão direito no ícone e abra **Configurações…**. A chave principal, **Nunca dormir**, muda o modo. As opções abaixo só aparecem enquanto ela está ligada.

<p align="center"><img src="Resources/settings.pt-BR.png" width="500" alt="A janela de configurações do Dont Sleep, com as opções de internet, tampa e som"></p>

| Opção | Padrão | O que faz |
|---|---|---|
| **Dormir quando ficar sem internet** | Ligada | Quando a conexão cai, o Mac dorme normalmente. Desligue para ficar acordado mesmo sem conexão |
| **Dormir depois de quanto tempo sem internet?** | 5 min | Quanto esperar antes de liberar o repouso, de 1 a 120 minutos |
| **Ficar acordado com a tampa fechada** | Desligada | Mantém o Mac ligado com a tampa fechada. Experimental. Só aparece em Macs com tampa |
| **Avisar com som ao fechar a tampa** | Ligada | Toca um aviso quando a tampa fecha. Só aparece com a opção da tampa ligada |
| **Qual som?** | Palhaço | 10 sons para escolher, ou um arquivo de áudio seu. O botão de tocar deixa você ouvir |
| **Em qual volume?** | 50% | A altura do som, de 5% a 100% |

Com as duas opções da tampa ligadas, fechar a tampa toca um som, para você saber que o Mac continua acordado. Os que vêm no app têm uma musiquinha e uma voz engraçada dizendo "Don't sleep! Don't sleep!": palhaço, esquilo, robô, monstrinho, fantasma, alienígenas, debaixo d’água, gigante, vovó e coral.

O seu arquivo pode ter qualquer formato de áudio que o macOS toca, como MP3, M4A, WAV ou AIFF. O app guarda uma cópia, então você pode mover ou apagar o original. O som toca por até 30 segundos e para quando você abre a tampa.

O som toca sempre no volume que você escolheu, mesmo com o Mac no mudo ou com o volume mais alto ou mais baixo. Quando termina, o app devolve o volume e o mudo como estavam. Se você mudar o volume enquanto o som toca, vale a sua mudança.

Não guarde o Mac na mochila com a opção da tampa em uso: ele pode esquentar e gastar a bateria.

### Idioma

O app tem português (Brasil) e inglês. Por padrão, ele segue o idioma do macOS: português se o sistema estiver em português, inglês em qualquer outro caso. Para escolher outro, clique com o botão direito e abra **Idioma**.

## Instalação

Requer as Command Line Tools do Xcode:

```bash
xcode-select --install
```

Depois, na pasta do projeto:

```bash
./install.sh
```

| Script | O que faz |
|---|---|
| `./install.sh` | Compila, instala em `~/Applications` e ativa a abertura no início da sessão. Rode de novo para atualizar |
| `./build.sh` | Só compila, em `build/` |
| `./uninstall.sh` | Remove o app, o item de início e as preferências salvas |

## Limites

- Fechar a tampa faz o Mac dormir, a não ser com a opção da tampa ligada.
- Se o Mac dormir sem internet, a volta da conexão não o acorda.
- O modo também vale na bateria.

## Como funciona

O app segura uma *power assertion* do macOS (`PreventUserIdleSystemSleep`), que bloqueia o repouso por ociosidade. Para ver se ela está ativa:

```bash
pmset -g assertions | grep "Dont Sleep"
```

A opção da tampa usa `kPMSetClamshellSleepState`, uma chamada de energia do macOS que não pede senha de administrador. O macOS apaga esse ajuste quando o Mac acorda, então o app o reenvia a cada segundo. Ao sair, o app devolve o comportamento normal.

Com o modo e a opção da internet ligados, o app consulta `captive.apple.com` a cada 60 segundos e a cada mudança de rede:

1. Sem resposta pelo tempo configurado, ele libera o repouso. A espera ignora quedas curtas. Pode levar até 1 minuto a mais, por causa do intervalo entre as consultas.
2. Quando a conexão volta, ele bloqueia o repouso de novo.

## Desenvolvimento

O código está em `Sources/`: `DontSleepApp.swift` tem o app; `SettingsView.swift`, a janela de configurações; `Settings.swift`, as opções salvas; `LidControl.swift`, a opção da tampa; `LidWatcher.swift`, o sensor da tampa; `LidSound.swift`, os sons; e `Language.swift`, os textos em cada idioma.

O ícone é desenhado por código em `tools/make-icon.swift`. Depois de mudar o desenho, gere os arquivos com `./tools/make-icon.sh` e rode `./install.sh`.

As imagens da janela de configurações são desenhadas a partir do próprio app. Depois de mudar a janela, rode `./tools/make-screenshots.sh` para atualizar as duas, em inglês e em português.

Os sons do app são gerados na compilação por `tools/make-sounds.sh`, com vozes que já vêm no macOS. Cada linha do script define a voz, o ritmo, o tom e a música.

Para alternar o modo pelo terminal:

```bash
kill -USR1 $(pgrep -x DontSleep)
```

Para simular uma queda de internet sem desligar o Wi-Fi, sirva um arquivo com a palavra `Success`:

```bash
mkdir -p build/www && echo Success > build/www/ok
python3 -m http.server 18765 --bind 127.0.0.1 -d build/www
```

Em outro terminal, abra o app com tempos menores:

```bash
"build/Dont Sleep.app/Contents/MacOS/DontSleep" -awake YES -probeURL http://127.0.0.1:18765/ok -graceSeconds 6 -probeInterval 1
```

Para testar outro idioma, acrescente `-language en` ou `-language pt-BR`.

Pare o servidor: em alguns segundos o app mostra **Sem internet**. Ligue de novo, e ele volta a **Nunca dorme**.

## Licença

[MIT](LICENSE)
