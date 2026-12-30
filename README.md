# macos-dont-sleep

App de barra de menu para macOS que alterna entre dormir normalmente e nunca dormir. O app se chama **Modo Repouso**.

| Na barra | Significado |
|---|---|
| Padrão | O Mac dorme normalmente |
| Nunca dorme | O Mac não dorme por ociosidade; a tela ainda pode apagar |
| Sem internet | O modo está ligado, mas a conexão caiu; o Mac dorme normalmente até ela voltar |

Clique alterna o modo. Clique direito abre o menu. O último modo é lembrado.

## Instalar

Requer as Command Line Tools do Xcode (`xcode-select --install`).

```bash
./install.sh
```

O script compila, copia o app para `~/Applications` e cria o item que o abre no início da sessão. Rode de novo para atualizar. Para só compilar, use `./build.sh`; para remover tudo, `./uninstall.sh`.

## Como funciona

- O bloqueio é uma *power assertion* do macOS (`PreventUserIdleSystemSleep`).
- Com o modo ligado, o app consulta `captive.apple.com` a cada 60 segundos e a cada mudança de rede. Depois de cerca de 5 minutos sem resposta, libera o repouso. Quando a conexão volta, bloqueia de novo.
- `kill -USR1 $(pgrep -x ModoRepouso)` alterna o modo pelo terminal.

Para ver se o bloqueio está ativo:

```bash
pmset -g assertions | grep "Modo Repouso"
```

## Limites

- Fechar a tampa ainda faz o Mac dormir.
- Se o Mac dormir sem internet, a volta da conexão não o acorda.
- O modo também vale na bateria.

## Testar a queda de internet

O binário aceita outro endereço e tempos menores. Sirva em `localhost` um arquivo com a palavra `Success` e derrube o servidor para simular a queda:

```bash
"build/Modo Repouso.app/Contents/MacOS/ModoRepouso" -awake YES -probeURL http://127.0.0.1:18765/ok -graceSeconds 6 -probeInterval 1
```
