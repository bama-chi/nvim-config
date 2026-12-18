# Raccourcis Neovim

Leader = `Espace`. Les modes : **n** normal, **i** insertion, **v** visuel, **o** après un opérateur (`d`, `y`, `c`…).

Les raccourcis marqués ★ viennent de cette config. Les autres sont fournis par Neovim ou par les plugins, sans configuration.

Dans Neovim, `:map` liste tous les raccourcis actifs, et `:Telescope keymaps` permet de les chercher.

---

## Recherche (Telescope)

| Touche | Mode | Action |
|---|---|---|
| `Ctrl+f` ★ | n | Chercher un fichier |
| `<leader>f` ★ | n | Grep du texte tel quel dans le projet (`ref(` marche ; `foo bar` trouve les lignes contenant `foo` puis `bar`) |
| `<leader>F` ★ | n | Grep **regex** dans le projet (ex. `ref\('lrr_(stg\|int)`) |
| `<leader>w` ★ | n, v | Grep du mot sous le curseur / de la sélection |
| `<leader>/` ★ | n | Chercher dans le fichier courant |
| `<leader>b` ★ | n | Buffers ouverts (les plus récents d'abord) |
| `<leader>d` ★ | n | Diagnostics (erreurs, warnings) de tout le projet |
| `<leader>r` ★ | n | Rouvrir la dernière recherche, là où tu l'avais laissée |

### Dans la fenêtre Telescope

| Touche | Action |
|---|---|
| `Ctrl+j` / `Ctrl+k` ★ | Résultat suivant / précédent (aussi `Ctrl+n` / `Ctrl+p`, flèches) |
| `Entrée` | Ouvrir dans la fenêtre courante |
| `Ctrl+t` | Ouvrir dans un **nouvel onglet** |
| `Ctrl+v` | Ouvrir dans un split vertical |
| `Ctrl+x` | Ouvrir dans un split horizontal |
| `Tab` | Sélectionner / désélectionner un résultat (multi-sélection) |
| `Ctrl+q` ★ | Envoyer les résultats (ou la sélection `Tab`) dans la quickfix |
| `Ctrl+d` / `Ctrl+u` ★ | Défiler l'aperçu vers le bas / le haut |
| `Ctrl+/` | Afficher tous les raccourcis de Telescope |
| `Échap` ★ | Fermer |

---

## Code (LSP)

Actifs quand un serveur de langage est attaché (Lua, Python, dbt, YAML). `:checkhealth vim.lsp` permet de le vérifier.

| Touche | Mode | Action |
|---|---|---|
| `K` | n | Documentation de l'élément sous le curseur |
| `gd` ★ | n | Aller à la définition (Telescope s'il y en a plusieurs) |
| `Ctrl+w gd` ★ | n | Définition dans un **nouvel onglet** |
| `Ctrl+w ]` | n | Définition dans un split horizontal |
| `grr` ★ | n | Références, avec aperçu (Telescope) |
| `gri` ★ | n | Implémentations (Telescope) |
| `gO` ★ | n | Symboles du fichier (Telescope), pas disponible avec le serveur dbt |
| `<leader>S` ★ | n | Symboles de tout le projet (Telescope) |
| `grt` | n | Aller à la définition du type |
| `grn` | n | Renommer le symbole partout |
| `<leader>ca` ★ / `gra` | n, v | Actions de code (corrections rapides, imports…) |
| `grx` | n | Lancer le code lens de la ligne |
| `Ctrl+s` | i | Signature de la fonction en cours de saisie |
| `Ctrl+o` / `Ctrl+i` | n | Revenir à la position précédente / suivante (après un `gd`, par exemple) |

---

## Diagnostics (erreurs, warnings)

Le message de la ligne du curseur s'affiche en fin de ligne. Les autres lignes n'ont qu'une icône dans la marge.

| Touche | Mode | Action |
|---|---|---|
| `]d` / `[d` ★ | n | Diagnostic suivant / précédent, avec son message complet en fenêtre flottante |
| `]D` / `[D` | n | Dernier / premier diagnostic du fichier |
| `<leader>e` ★ | n | Messages complets de la ligne en fenêtre flottante |
| `Ctrl+w d` | n | Message du diagnostic sous le curseur en fenêtre flottante |
| `<leader>d` ★ | n | Tous les diagnostics du projet (Telescope) |

---

## dbt

Dans les `.sql` d'un projet dbt (filetype `dbt`, plugin dbt-ft.nvim).

| Touche / commande | Mode | Action |
|---|---|---|
| `gf` | n | Sur un `ref('…')` : ouvrir le modèle |
| `%` | n | Sauter entre les tags d'un bloc Jinja (`{% if %}` → `{% else %}` → `{% endif %}`) |
| `Ctrl+w gf` / `Ctrl+w f` | n | Sur un `ref('…')` : ouvrir le modèle dans un nouvel onglet / un split |
| `gd` ★ | n | Définition via le serveur dbt : macros, modèles, sources (curseur sur le nom de la table, pas sur `source`) |
| `Ctrl+w gd` ★ | n | Idem, dans un **nouvel onglet** |
| `gcc` | n | Commenter la ligne (`{# #}` sur une ligne Jinja, `--` sinon) |
| `:LspDbtCompile` | — | Afficher le SQL compilé du modèle |
| `:LspDbtShow` | — | Exécuter le modèle et afficher ses 20 premières lignes |
| `:w` ★ | — | Sauvegarder **et formater** avec `dbt format` |

---

## Explorateur de fichiers (Neo-tree)

| Touche | Action |
|---|---|
| `Ctrl+n` ★ | Ouvrir l'explorateur à gauche, sur le fichier courant |

### Dans Neo-tree

| Touche | Action |
|---|---|
| `Entrée` / double-clic | Ouvrir le fichier, ou déplier le dossier |
| `t` | Ouvrir dans un **nouvel onglet** |
| `s` / `S` | Ouvrir dans un split vertical / horizontal |
| `P` | Aperçu flottant du fichier (`Ctrl+f` / `Ctrl+b` pour défiler) |
| `Espace` | Déplier / replier le dossier |
| `C` / `z` | Replier le dossier / tous les dossiers |
| `a` | Créer un fichier (finir par `/` pour un dossier) |
| `A` | Créer un dossier |
| `r` / `b` | Renommer / renommer sans l'extension |
| `d` | Supprimer |
| `T` | Mettre à la corbeille (`u` pour annuler) |
| `c` / `m` | Copier / déplacer (demande la destination) |
| `y` / `x` / `p` | Copier / couper / coller (presse-papier Neo-tree) |
| `H` | Afficher / cacher les fichiers cachés |
| `/` | Filtrer en fuzzy |
| `f` / `Ctrl+x` | Filtrer / effacer le filtre |
| `Retour arrière` / `.` | Remonter d'un dossier / définir le dossier courant comme racine |
| `[g` / `]g` | Fichier modifié (git) précédent / suivant |
| `i` | Détails du fichier |
| `o` puis `n` `m` `s` `t` `g` `d` `c` | Trier par nom, date de modification, taille, type, statut git, diagnostics, date de création |
| `R` | Rafraîchir |
| `<` / `>` | Source précédente / suivante (fichiers, buffers, git) |
| `q` | Fermer |
| `?` | Aide (liste de tous les raccourcis) |

---

## Onglets, fenêtres et buffers

### Onglets

| Touche / commande | Action |
|---|---|
| `:tabe fichier` | Ouvrir un fichier dans un nouvel onglet |
| `:tabnew` | Nouvel onglet vide |
| `Ctrl+w gf` | Ouvrir le fichier sous le curseur dans un nouvel onglet |
| `gt` / `gT` | Onglet suivant / précédent (aussi `]t` / `[t`) |
| `2gt` | Aller à l'onglet n°2 |
| `:tabclose` / `:tabonly` | Fermer l'onglet / garder seulement l'onglet courant |
| `:tabmove 0` | Déplacer l'onglet en première position |
| Clic sur l'onglet | Le sélectionner |

### Fenêtres (splits)

| Touche | Action |
|---|---|
| `Ctrl+w v` / `Ctrl+w s` | Split vertical / horizontal |
| `Ctrl+w h` `j` `k` `l` | Aller à la fenêtre de gauche / du bas / du haut / de droite |
| `Ctrl+w w` | Fenêtre suivante |
| `Ctrl+w q` / `Ctrl+w o` | Fermer la fenêtre / garder seulement la fenêtre courante |
| `Ctrl+w =` | Égaliser la taille des fenêtres |
| `Ctrl+w T` | Déplacer la fenêtre dans un nouvel onglet |

### Buffers et listes

| Touche | Action |
|---|---|
| `]b` / `[b` | Buffer suivant / précédent |
| `Ctrl+^` | Basculer vers le buffer précédent |
| `]q` / `[q` | Élément suivant / précédent de la quickfix (après `Ctrl+q` dans Telescope) |
| `]l` / `[l` | Élément suivant / précédent de la location list |
| `]Espace` / `[Espace` | Ajouter une ligne vide en dessous / au-dessus |

---

## Édition

### Commentaires (Comment.nvim)

| Touche | Mode | Action |
|---|---|---|
| `gcc` | n | Commenter / décommenter la ligne |
| `gbc` | n | Commenter / décommenter en commentaire de bloc |
| `gc{mouvement}` | n | Commenter un mouvement (ex. `gc3j`, `gcip` pour le paragraphe) |
| `gb{mouvement}` | n | Idem, en commentaire de bloc |
| `gc` / `gb` | v | Commenter la sélection (ligne / bloc) |
| `gco` / `gcO` | n | Ajouter un commentaire sur une nouvelle ligne en dessous / au-dessus |
| `gcA` | n | Ajouter un commentaire en fin de ligne |

### Paires automatiques (nvim-autopairs)

| Touche | Mode | Action |
|---|---|---|
| `(` `[` `{` `"` `'` | i | Ferme la paire automatiquement |
| `Espace` entre `()`, `[]`, `{}` | i | Ajoute un espace des deux côtés : `( \| )` |
| `Alt+e` ★ | i | Fast wrap : entoure le mot suivant avec la paire qui précède le curseur |

### Sélection par Tree-sitter

| Touche | Mode | Action |
|---|---|---|
| `an` | v | Étendre la sélection au nœud parent (répéter pour agrandir) |
| `in` | v | Réduire la sélection au nœud enfant |
| `]n` / `[n` | v | Sélectionner le nœud suivant / précédent |

Par exemple : `v` puis `an` `an` `an` pour sélectionner l'expression, puis l'instruction, puis la fonction.

### Plis (folding Tree-sitter)

Tous les plis sont ouverts à l'ouverture d'un fichier.

| Touche | Action |
|---|---|
| `za` | Ouvrir / fermer le pli sous le curseur |
| `zc` / `zo` | Fermer / ouvrir le pli |
| `zM` / `zR` | Fermer / ouvrir tous les plis du fichier |
| `zj` / `zk` | Aller au pli suivant / précédent |

### Divers

| Touche | Mode | Action |
|---|---|---|
| `Y` | n | Copier jusqu'à la fin de la ligne |
| `*` / `#` | v | Chercher la sélection vers le bas / le haut |
| `&` | n | Répéter la dernière substitution `:s` |
| `Ctrl+l` | n | Effacer le surlignage de recherche et redessiner l'écran |

---

## Historique d'annulation (Undotree)

L'historique est conservé après la fermeture de Neovim.

| Touche | Action |
|---|---|
| `<leader>u` ★ | Ouvrir / fermer l'arbre d'annulation |
| `u` / `Ctrl+r` | Annuler / rétablir |

Dans Undotree : `j` / `k` pour naviguer dans les états, `Entrée` pour revenir à l'état sélectionné et `?` pour l'aide.

---

## Complétion (nvim-cmp)

| Touche | Mode | Action |
|---|---|---|
| `Ctrl+Espace` ★ | i | Ouvrir la complétion |
| `Ctrl+j` / `Ctrl+k` ★ | i | Suggestion suivante / précédente |
| `Tab` ★ | i, s | Suggestion suivante, ou étendre / sauter au champ suivant d'un snippet |
| `Entrée` ★ | i | Valider (la première suggestion si aucune n'est choisie) |
| `Ctrl+e` ★ | i | Annuler la complétion |
| `Ctrl+f` / `Ctrl+b` ★ | i | Défiler la documentation de la suggestion |

---

## Commandes utiles

| Commande | Action |
|---|---|
| `:Lazy` | Gérer les plugins (`S` pour tout synchroniser) |
| `:Mason` | Gérer les serveurs LSP et les outils |
| `:TSUpdate` | Mettre à jour les parsers Tree-sitter |
| `:checkhealth` | Diagnostic complet (`:checkhealth dbt-ft`, `:checkhealth vim.lsp`…) |
| `:Telescope` | Liste de tous les pickers Telescope |
| `:Telescope keymaps` | Chercher parmi tous les raccourcis actifs |
| `:help {sujet}` | Aide de Neovim (`:Telescope help_tags` pour chercher dedans) |
