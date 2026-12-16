# Combien de fois la viviparité est-elle apparue au cours de l'évolution ?

Projet de phylogénie : reconstruire l'arbre de 15 reptiles, de l'humain et d'un groupe externe à partir de génomes de référence NCBI, puis compter sur cet arbre les apparitions de la viviparité.

---

## 1. Contexte

La plupart des reptiles pondent des œufs : ils sont **ovipares**. Certains gardent les œufs dans le corps de la mère jusqu'à l'éclosion et mettent au monde des petits vivants : ils sont **vivipares**.

Chez les squamates (lézards et serpents), la viviparité serait apparue **plus de 100 fois** indépendamment. En revanche, elle n'est jamais apparue chez les oiseaux, les crocodiles ou les tortues. Chez les mammifères, elle est apparue une fois, avec le placenta : un humain est vivipare.

L'hypothèse la plus citée pour expliquer ces apparitions répétées est celle du **climat froid**. En altitude ou en latitude élevée, un œuf pondu au sol se développe mal ; la mère, qui se chauffe au soleil, sert de couveuse.

## 2. Question et hypothèses

**Question :** dans notre échantillon, combien de fois la viviparité est-elle apparue, et sur quelles branches de l'arbre ?

**Hypothèses testées :**

| | Hypothèse | Ce qu'on attend sur l'arbre |
|---|---|---|
| H1 | Origines multiples et indépendantes | Les vivipares sont dispersés dans l'arbre, chacun entouré de proches ovipares |
| H2 | Origine unique | Les vivipares forment un seul groupe (clade) |

**Prédiction :** H1. Avec l'échantillon ci-dessous, on s'attend à **4 origines chez les reptiles et 1 chez les mammifères**.

## 3. Données

Les données sont les protéomes de génomes de référence annotés, téléchargés depuis NCBI.

| # | Espèce | Nom commun | Groupe | Mode | Rôle dans l'analyse |
|---|---|---|---|---|---|
| 1 | *Xenopus tropicalis* | Xénope | Amphibien | Ovipare | Groupe externe (racine) |
| 2 | *Homo sapiens* | Humain | Mammifère | **Vivipare** | Origine indépendante chez les mammifères |
| 3 | *Gallus gallus* | Poulet | Oiseau | Ovipare | Archosaures : jamais vivipares |
| 4 | *Alligator mississippiensis* | Alligator | Crocodilien | Ovipare | Archosaures : jamais vivipares |
| 5 | *Chrysemys picta bellii* | Tortue peinte | Tortue | Ovipare | Tortues : jamais vivipares |
| 6 | *Sphenodon punctatus* | Sphénodon | Rhynchocéphale | Ovipare | Groupe frère des squamates |
| 7 | *Gekko japonicus* | Gecko | Squamate | Ovipare | Lignée ancienne de squamates |
| 8 | *Podarcis muralis* | Lézard des murailles | Lacertidé | Ovipare | Proche ovipare de *Zootoca* |
| 9 | *Zootoca vivipara* | Lézard vivipare | Lacertidé | **Vivipare** | Origine attendue n°1 |
| 10 | *Anolis carolinensis* | Anolis | Iguanien | Ovipare | Lézards iguaniens |
| 11 | *Python bivittatus* | Python molure | Serpent | Ovipare | Serpents anciens |
| 12 | *Protobothrops mucrosquamatus* | Habu de Taïwan | Vipéridé | Ovipare | Proche ovipare de *Crotalus* |
| 13 | *Crotalus tigris* | Crotale tigré | Vipéridé | **Vivipare** | Origine attendue n°2 |
| 14 | *Pantherophis guttatus* | Serpent des blés | Colubridé | Ovipare | Proche ovipare de *Thamnophis* |
| 15 | *Thamnophis elegans* | Couleuvre jarretière | Colubridé | **Vivipare** | Origine attendue n°3 |
| 16 | *Pseudonaja textilis* | Serpent brun | Élapidé | Ovipare | Proche ovipare de *Notechis* |
| 17 | *Notechis scutatus* | Serpent-tigre | Élapidé | **Vivipare** | Origine attendue n°4 |

L'échantillon est construit par **paires** : chaque vivipare est accompagné d'un proche ovipare. Sans ce proche, une origine indépendante pourrait passer pour une origine commune avec un autre vivipare.

> ```bash
> datasets summary genome taxon "Xenopus tropicalis" --annotated --reference
> ```

## 4. Pipeline
 
```
NCBI ──► protéomes ──► 1 isoforme/gène ──► OrthoFinder ──► orthologues 1:1
                                                              │
         arbre d'espèces ◄── IQ-TREE ◄── concaténation ◄── MAFFT + trimAl
              │
              └──► + modes de reproduction ──► reconstruction ancestrale ──► nombre d'origines
```
