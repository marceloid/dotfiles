# AGENTS.md

Instruções para agentes de IA (como o Pi) que trabalham neste repositório.

## O que é este repositório

Dotfiles pessoais do usuário (`marceloid`), versionados e gerenciados com
[GNU Stow](https://www.gnu.org/software/stow/). Suporta Linux e macOS, com
configurações **comuns** (`common/`) separadas das **específicas por OS**
(`linux/` e `macos/`).

Veja `README.md` para a visão de usuário final; este arquivo foca em **como
editar o repo com segurança**.

---

## ⚠️ Regra de ouro: editar a fonte, nunca o symlink

Stow cria symlinks de `$HOME` apontando para os arquivos deste repo. Por exemplo:

```
~/.config/yazi/yazi.toml   -> ~/dotfiles/common/yazi/dot-config/yazi/yazi.toml
~/.config/herdr/config.toml -> ~/dotfiles/common/herdr/dot-config/herdr/config.toml
```

- **Sempre edite o arquivo-fonte aqui dentro do repo** (o caminho com prefixo
  `dot-`), nunca o destino em `$HOME`.
- Como os alvos em `~/` são apenas symlinks, a edição da fonte é refletida
  instantaneamente — **não é preciso re-rodar o `stow`** depois de editar
  conteúdo de um arquivo já stowado.

---

## A convenção `dot-` do Stow

O `.stowrc` define `--dotfiles`: todo nome prefixado com `dot-` vira um `.` no
alvo. Exemplos:

| No repo                                        | Alvo em `$HOME`                  |
| ---------------------------------------------- | -------------------------------- |
| `common/yazi/dot-config/yazi/yazi.toml`        | `~/.config/yazi/yazi.toml`       |
| `common/herdr/dot-config/herdr/config.toml`    | `~/.config/herdr/config.toml`    |
| `macos/ghostty/dot-config/ghostty/config` | `~/.config/ghostty/config`       |
| `linux/ghostty/dot-config/ghostty/config` | `~/.config/ghostty/config`       |
| `macos/zsh/dot-zshrc`                          | `~/.zshrc`                       |
| `linux/git/dot-gitconfig`                      | `~/.gitconfig`                   |

- Cada subpasta de `common/`, `linux/` e `macos/` é um **pacote** stow
  independente (stow roda pasta-a-pasta).
- **Ao criar um novo arquivo**, respeite esse prefixo: `dot-foo` → `~/.foo`,
  `dot-config/foo` → `~/.config/foo`.

---

## Estrutura

```
dotfiles/
├── install.sh          # Bootstrap: detecta OS, stowa tudo, ajusta espanso/gh
├── .stowrc             # Opções default do stow (--dotfiles, -t ~)
├── .stow-local-ignore  # O que o stow ignora
├── common/             # Configs compartilhadas (Linux + macOS)
│   ├── espanso/        # dot-config/espanso
│   ├── herdr/          # dot-config/herdr (Multiplexador de terminal/agentes)
│   ├── nvim/           # dot-config/nvim (LazyVim + Yazi)
│   └── yazi/           # dot-config/yazi (Gerenciador de arquivos TUI)
├── linux/              # Específico Linux
│   ├── ghostty/        # dot-config/ghostty (Omarchy theme dinâmico + atalhos Linux)
│   ├── git/            # dot-gitconfig (identidade + prefs; defaults vêm do Omarchy)
│   └── hyprmoncfg/     # dot-config/hyprmoncfg/profiles (Perfis de monitores)
└── macos/              # Específico macOS
    ├── aerospace/      # dot-config/aerospace (Tiling WM)
    ├── ghostty/        # dot-config/ghostty
    ├── git/            # dot-gitconfig
    └── zsh/            # dot-zshrc
```

> **Omarchy 4:** configs do Hyprland (`~/.config/hypr/*.lua`), do shell/barra
> (`~/.config/omarchy/shell.json`) e os defaults do git são gerenciados pelo
> próprio Omarchy e **não** moram neste repo. Para editar essas configs, mexa direto
> nos arquivos do sistema (no caso do Hyprland, carregue a skill `omarchy` antes).
> O Ghostty no Linux (`linux/ghostty`) importa o arquivo de tema gerado pelo
> Omarchy para manter a troca dinâmica de cores.

---

## Como aplicar / testar mudanças

### Arquivos já stowados
Só editar a fonte. Para configs que são lidas em runtime, recarregue a
ferramenta específica:

| App       | Como recarregar                                  |
| --------- | ------------------------------------------------ |
| aerospace | `aerospace reload-config` (ou Alt+Shift+; -> Esc) |
| nvim      | `:source %` ou reiniciar o Neovim                 |
| yazi      | Reiniciar o Yazi (`q` e `y`)                      |
| espanso   | `espanso restart`                                 |
| herdr     | `prefix+shift+r` (reload_config) ou reiniciar     |
| ghostty (macOS) | `Cmd+Shift+,` (ou reiniciar o ghostty)     |
| ghostty (Linux) | `omarchy restart terminal` (ou reiniciar)  |

### (Re)stowar / criar novos links
- Aplicar tudo (comum + OS): `./install.sh`
- Remover todos os symlinks: `./install.sh --unstow`
- Stowar um pacote isolado:
  ```bash
  stow --dotfiles -v -t ~ -d common yazi
  ```
- **Preview** sem alterar nada: `stow -n --dotfiles common/<pkg>`

O `install.sh` é idempotente.

---

## Convenções de código e estilo

- **Idioma dos comentários:** os comentários deste repo são em **português**.
  Mantenha esse padrão ao editar.
- **Mensagens de commit:** em português, descritivas, no formato
  `<área>: <ação>`. Ex.: `tmux: usar extended-keys-format csi-u`.
- Cada pacote stow pode ter seu próprio `.gitignore` (ex.: `tmux/.gitignore`
  ignora `dot-tmux/plugins/`, que são baixados pelo TPM).
- Mantenha o `README.md` sincronizado caso adicione/remova um app configurado.

---

## Armadilhas / pegadinhas

1. **macOS vs Linux no espanso:** o `install.sh` cria um symlink
   `~/Library/Application Support/espanso -> ~/.config/espanso` no macOS para
   usar a mesma fonte. Não duplique essa config.
2. **Credenciais do GitHub:** no Omarchy 4 o `gh` faz o papel de credential
   helper (`gh auth setup-git`, chamado pelo `install.sh`). Não versionar
   helpers com caminhos absolutos de máquina no gitconfig.
3. **Editar alvo em `~/` em vez da fonte:** faz o symlink virar arquivo comum e
   quebra o gerenciamento pelo stow. Sempre confirme o caminho antes de editar.
4. **`.stow-local-ignore`** exclui `scripts`, `install.sh`, `README.md`, etc. do
   stow — esses arquivos não devem virar links em `$HOME`.

---

## Tarefas comuns

- **Adicionar um novo app compartilhado:** crie `common/<app>/dot-config/<app>/`
  e rode `./install.sh`. Atualize o `README.md`.
- **Adicionar config só de Linux/macOS:** crie `linux/<app>/` ou `macos/<app>/`.
