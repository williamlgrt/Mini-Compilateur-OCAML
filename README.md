# Compilateur OCaml vers MIPS

Ce projet est un compilateur complet développé qui  permet de traduire un langage impératif simple (supportant les entiers, les booléens et les boucles) en assembleur MIPS.

##  Fonctionnalités
- **Types :** Entiers (`int`) et Booléens (`bool`).
- **Arithmétique :** `+`, `-`, `*`, `/`, `%`.
- **Logique :** `&&`, `||`, `!`, `<`, `>`.
- **Contrôle :** Blocs `if / else` et boucles `while`.
- **Entrées/Sorties :** `print_int(x)`, `print_bool(x)` et `read()`.
- **Gestion Mémoire :** Allocation des variables sur la pile .
---
## Structure du Projet
| Fichier | Rôle |
| :--- | :--- |
| **lexer.mll** | Analyse lexicale|
| **parser.mly** | Analyse syntaxique. |
| **ast.ml** | Définition de l'AST et de la Représentation Intermédiaire |
| **semantics.ml** | Analyse sémantique et vérification de type |
| **compiler.ml** | Générateur de code MIPS |
| **baselib.ml** | Bibliothèque de fonctions natives et environnement de base |
| **mips.ml** | Module de génération des instructions MIPS |
| **main.ml** | Point d'entrée du compilateur |

## Pour lancer le compilateur

- dune build 
- dune exec main.exe tests/(fichier).test > resultat.s

## Spim

Puis ouvrir charger le fichier et le lancer