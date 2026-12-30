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

- Fechar a tampa ainda faz o Mac dormir.
- Se o Mac dormir sem internet, a volta da conexão não o acorda.
- O modo também vale na bateria.

## Como funciona

O app segura uma *power assertion* do macOS (`PreventUserIdleSystemSleep`), que bloqueia o repouso por ociosidade. Para ver se ela está ativa:

```bash
pmset -g assertions | grep "Dont Sleep"
```

Com o modo ligado, o app consulta `captive.apple.com` a cada 60 segundos e a cada mudança de rede:

1. Sem resposta por cerca de 5 minutos, ele libera o repouso. A tolerância ignora quedas curtas.
2. Quando a conexão volta, ele bloqueia o repouso de novo.

## Desenvolvimento

O código está em `Sources/`: `DontSleepApp.swift` tem o app, e `Language.swift`, os textos em cada idioma.

O ícone é desenhado por código em `tools/make-icon.swift`. Depois de mudar o desenho, gere os arquivos com `./tools/make-icon.sh` e rode `./install.sh`.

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
