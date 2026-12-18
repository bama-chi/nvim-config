# Configuration Neovim

Configuration personnelle de Neovim (Lua + [lazy.nvim](https://github.com/folke/lazy.nvim)), orientée Python et Lua : LSP via Mason, formatage automatique à la sauvegarde, complétion nvim-cmp, Telescope, Treesitter, thème Catppuccin.

## Structure du dépôt

```
.
├── init.lua                  # Bootstrap de lazy.nvim + chargement des modules
└── lua/
    ├── vim-options.lua       # Options générales (leader = espace, undo persistant, numérotation relative)
    ├── plugins.lua           # Spec vide (les plugins sont dans lua/plugins/)
    └── plugins/              # Un fichier = un plugin (chargés automatiquement par lazy.nvim)
        ├── autopairs.lua     # nvim-autopairs : fermeture auto des paires
        ├── catppuccin.lua    # Thème
        ├── comment.lua       # Comment.nvim : gcc / gbc
        ├── completions.lua   # nvim-cmp + LuaSnip + friendly-snippets
        ├── lsp-config.lua    # Mason + mason-lspconfig + nvim-lspconfig (lua_ls, pylsp)
        ├── neo-tree.lua      # Explorateur de fichiers
        ├── none-ls.lua       # Formatage : stylua, black, isort (à la sauvegarde)
        ├── telescope.lua     # Recherche de fichiers / grep (+ extension fzf native)
        ├── treesitter.lua    # Coloration / indentation (branche master épinglée)
        └── undotree.lua      # Historique d'annulation visuel
```

## Installation sur une nouvelle machine

Testé sur Ubuntu (26.04). Adapter les noms de paquets pour une autre distribution.

### 1. Prérequis système

```bash
sudo apt-get install -y git build-essential ripgrep unzip curl \
    python3-venv python3-pip
```

Neovim **≥ 0.12** est requis (nvim-treesitter `main`, dbt-ft.nvim). Le paquet apt d'Ubuntu 26.04 est en 0.11 et le PPA `neovim-ppa/stable` n'a pas de build pour `resolute` : installer l'archive officielle.

```bash
curl -LO https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.tar.gz
sudo rm -rf /opt/nvim-linux-x86_64 && sudo tar -C /opt -xzf nvim-linux-x86_64.tar.gz
echo 'export PATH="/opt/nvim-linux-x86_64/bin:$PATH"' >> ~/.bashrc
```

Pourquoi chaque paquet :

| Paquet | Utilisé par |
|---|---|
| `git` | lazy.nvim (clonage des plugins) |
| `build-essential` (`gcc`, `make`) | Compilation de telescope-fzf-native et des parsers Treesitter (avec `tree-sitter-cli`, installé automatiquement par Mason) |
| `ripgrep` (`rg`) | Telescope `live_grep` |
| `unzip` | Mason (extraction des archives, ex. stylua) |
| `python3-venv`, `python3-pip` | Mason crée un venv pour installer pylsp, black, isort — **sans `python3-venv`, ces installations échouent** avec `spawn: python3 failed with exit code 1` |

### 2. Police à icônes (Nerd Font)

Les icônes de Neo-tree, Telescope et nvim-web-devicons nécessitent une police patchée « Nerd Font », sinon elles s'affichent en carrés vides. Installation sans sudo :

```bash
cd /tmp
wget https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip
mkdir -p ~/.local/share/fonts/JetBrainsMonoNerd
unzip -o JetBrainsMono.zip -d ~/.local/share/fonts/JetBrainsMonoNerd
fc-cache -f ~/.local/share/fonts
```

Puis configurer le terminal pour utiliser cette police. Avec Ptyxis (terminal par défaut d'Ubuntu) :

```bash
gsettings set org.gnome.Ptyxis use-system-font false
gsettings set org.gnome.Ptyxis font-name 'JetBrainsMono Nerd Font 11'
```

(Ouvrir un nouvel onglet pour voir le changement. Pour un autre terminal, choisir « JetBrainsMono Nerd Font » dans ses préférences. Les emoji couleur sont fournis par `fonts-noto-color-emoji`, installé par défaut sur Ubuntu.)

**Alternative — garder sa police habituelle (ex. Monoisome sous Terminator)** : installer uniquement les icônes et les déclarer en police de secours via fontconfig. Aucun changement de police dans le terminal n'est nécessaire :

```bash
cd /tmp
wget https://github.com/ryanoasis/nerd-fonts/releases/latest/download/NerdFontsSymbolsOnly.zip
mkdir -p ~/.local/share/fonts/NerdFontsSymbolsOnly
unzip -o NerdFontsSymbolsOnly.zip -d ~/.local/share/fonts/NerdFontsSymbolsOnly

mkdir -p ~/.config/fontconfig
cat > ~/.config/fontconfig/fonts.conf <<'EOF'
<?xml version="1.0"?>
<!DOCTYPE fontconfig SYSTEM "fonts.dtd">
<fontconfig>
  <!-- Icônes Nerd Font en fallback pour les polices monospace -->
  <match target="pattern">
    <test name="family"><string>Monoisome</string></test>
    <edit name="family" mode="append" binding="weak"><string>Symbols Nerd Font Mono</string></edit>
  </match>
  <match target="pattern">
    <test name="family"><string>monospace</string></test>
    <edit name="family" mode="append" binding="weak"><string>Symbols Nerd Font Mono</string></edit>
  </match>
</fontconfig>
EOF
fc-cache -f
```

Redémarrer complètement le terminal (toutes les fenêtres) pour que la règle soit prise en compte.

### 3. Cloner et lier la configuration

```bash
git clone <url-du-depot> ~/Documents/nvim-config
ln -s ~/Documents/nvim-config ~/.config/nvim
```

Le lien symbolique permet de garder la config versionnée dans le dépôt : toute modification faite via `~/.config/nvim` est directement commitable.

### 4. Installer les plugins

Au premier lancement de `nvim`, lazy.nvim se clone tout seul puis installe les plugins. Pour tout faire en une commande sans ouvrir l'interface :

```bash
nvim --headless "+Lazy! sync" +qa
```

### 5. Installer les serveurs LSP et les formatters

Mason installe `lua_ls`, `pylsp`, `dbt` et `yamlls` (ainsi que `tree-sitter-cli`) automatiquement à la première ouverture d'un fichier, mais les formatters utilisés par none-ls doivent être installés explicitement :

```bash
nvim --headless "+Lazy! load mason.nvim" \
    "+MasonInstall lua-language-server python-lsp-server dbt yaml-language-server tree-sitter-cli stylua black isort" +qa
```

(En mode headless, `:MasonInstall` est synchrone — la commande attend la fin des installations.)

### 6. Vérifier

```bash
ls ~/.local/share/nvim/mason/bin/
# attendu : black  dbt  isort  lua-language-server  pylsp  stylua  tree-sitter  yaml-language-server
```

Puis ouvrir un fichier Python : le LSP doit s'attacher (`:LspInfo`) et la sauvegarde (`:w`) doit reformater le fichier avec black/isort. `:checkhealth` donne un diagnostic complet.

## Raccourcis clavier

Leader = `Espace`.

| Touche | Mode | Action |
|---|---|---|
| `Ctrl+f` | n | Telescope : chercher un fichier |
| `<leader>f` | n | Telescope : grep du texte tel quel dans le projet (ripgrep) |
| `<leader>F` | n | Telescope : grep regex dans le projet |
| `<leader>w` | n, v | Telescope : grep du mot sous le curseur / de la sélection |
| `<leader>/` | n | Telescope : chercher dans le fichier courant |
| `<leader>b` | n | Telescope : buffers ouverts |
| `<leader>d` | n | Telescope : diagnostics du projet |
| `<leader>r` | n | Telescope : rouvrir la dernière recherche |
| `Ctrl+j` / `Ctrl+k` | i (Telescope) | Résultat suivant / précédent |
| `Ctrl+d` / `Ctrl+u` | i (Telescope) | Défiler l'aperçu |
| `Ctrl+q` | i (Telescope) | Envoyer les résultats (ou la sélection `Tab`) dans la quickfix |
| `Échap` | i (Telescope) | Fermer |
| `Ctrl+n` | n | Neo-tree : ouvrir l'explorateur à gauche |
| `<leader>u` | n | Undotree : basculer l'historique d'annulation |
| `K` | n | LSP : documentation sous le curseur |
| `gd` | n | LSP : aller à la définition (Telescope s'il y en a plusieurs) |
| `Ctrl+w gd` | n | LSP : définition dans un nouvel onglet |
| `grr` | n | LSP : références (Telescope) |
| `gri` | n | LSP : implémentations (Telescope) |
| `gO` | n | LSP : symboles du fichier (Telescope) |
| `<leader>S` | n | LSP : symboles du projet (Telescope) |
| `<leader>ca` | n | LSP : actions de code |
| `]d` / `[d` | n | Diagnostic suivant / précédent, avec son message complet en fenêtre flottante |
| `<leader>e` | n | Messages complets des diagnostics de la ligne (fenêtre flottante) |
| `gcc` / `gbc` | n | Commenter la ligne / le bloc |
| `gc` / `gb` | n, v | Commenter (opérateur / sélection) |
| `an` / `in` | v | Treesitter : étendre / réduire la sélection au nœud parent / enfant (natif Neovim 0.12+) |
| `Alt+e` | i | Autopairs : fast wrap |
| `Ctrl+j` / `Ctrl+k` | i | Complétion : élément suivant / précédent |
| `Ctrl+Espace` | i | Complétion : déclencher |
| `Entrée` | i | Complétion : valider |
| `Tab` | i | Complétion : suivant, ou étendre/sauter dans le snippet |
| `Ctrl+e` | i | Complétion : annuler |

## Maintenance

```bash
nvim --headless "+Lazy! sync" +qa      # Mettre à jour les plugins
```

Dans Neovim : `:Lazy` (plugins), `:Mason` (LSP/outils), `:TSUpdate` (parsers Treesitter).

## Points d'attention / pièges connus

- **nvim-treesitter est sur la branche `main`** (nouvelle API, sans `nvim-treesitter.configs`). Il ne supporte pas le lazy-loading. La coloration et l'indentation sont activées par un autocmd `FileType` dans `treesitter.lua`, et le folding dans `vim-options.lua`. La compilation des parsers demande `tree-sitter-cli`, fourni par Mason (installé automatiquement au démarrage) : au tout premier lancement sur une machine neuve, relancer `nvim` si un parser n'a pas pu être compilé.
- **Keymaps LSP via `LspAttach`** : ils ne sont pas dans le `on_attach` de `vim.lsp.config("*")`, car un serveur qui définit son propre `on_attach` (comme `dbt`) le remplacerait.
- **API LSP** : `lsp-config.lua` utilise l'API native `vim.lsp.config` / `vim.lsp.enable` de Neovim 0.11 (l'ancien framework `require('lspconfig')` est déprécié). nvim-lspconfig reste installé car il fournit les définitions des serveurs. mason-lspconfig (v2) active automatiquement les serveurs installés ; `stylua` est exclu de cette activation car c'est un formatter (none-ls), pas un serveur LSP.
- **Le formatage LSP est désactivé volontairement** (`documentFormattingProvider = false` dans `lsp-config.lua`) : c'est none-ls (stylua, black, isort) qui formate, via un autocmd `BufWritePre`.
- **Exclusions des recherches Telescope** : la liste `excluded` en haut de `telescope.lua` (`.git/`, `node_modules/`, `target/`, `dbt_packages/`, `logs/`, `*.log`) est passée à ripgrep pour la recherche de fichiers et le grep. ripgrep respecte aussi le `.gitignore` (seulement dans un dépôt git) et un fichier `.ignore` à la racine du projet, en syntaxe gitignore, même hors git.
- **Undo persistant** : l'historique d'annulation survit à la fermeture, stocké dans `~/.local/share/nvim/undodir` (créé automatiquement).

## dbt

Basé sur [The ultimate dbt setup guide for Neovim in 2026](https://medium.com/@dobs.tx/the-ultimate-dbt-setup-guide-for-neovim-in-2026-26865d44cb11).

- **[dbt-ft.nvim](https://github.com/dobsontom/dbt-ft.nvim)** (`lua/plugins/dbt.lua`) : les `.sql` situés sous un `dbt_project.yml` ont le filetype `dbt` (coloration Jinja + SQL), sauf la sortie compilée dans `target/`. Il ajoute aussi : `gf` sur un `ref()` ouvre le modèle, `%` saute entre les tags `{% if %}`…`{% endif %}`, `gc` commente en `{# #}` sur les lignes Jinja, et l'indentation suit la config SQLFluff du projet. Il ne doit pas être lazy-loadé.
- **Serveur `dbt`** (`dbt lsp`, fourni par **dbt v2** via Mason) : go-to-definition, lint en direct, `:LspDbtCompile` (SQL compilé) et `:LspDbtShow` (20 premières lignes du modèle, exécuté sur le warehouse). Il est lancé avec `--no-manage-state --lint-enabled true`.
- **yamlls** : dbt-ft.nvim lui fournit les schémas dbt pour `schema.yml`, `dbt_project.yml`, `packages.yml`, etc. (validation, complétion, hover).
- **Formatage** : après chaque `:w` sur un modèle, un autocmd lance `dbt format` puis recharge le buffer. Le formatage par le serveur est désactivé, car en dbt 2.0 il réécrit le fichier sur disque et pas le buffer.

Pièges :
- Le `dbt` d'un virtualenv (dbt Core 1.x) n'a pas de commande `lsp`. Dans Neovim, Mason met son `bin/` en tête du PATH, donc c'est bien le dbt v2 de Mason qui est utilisé.
- Diagnostic : `:set filetype?` doit afficher `dbt`, et `:checkhealth dbt-ft` vérifie les parsers, la config du serveur et la commande `dbt lsp`.
