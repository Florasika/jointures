# 🔗 Jour 2 / 10 — SQL : Jointures Multi-Tables

> **Série : 10 Days of SQL** · Jour 2/10  
> Concepts : INNER JOIN · LEFT JOIN · FULL OUTER JOIN · JOIN sur 3 tables

---

## 📁 Structure du projet

```
day-02-joins/
│
├── 01_setup.sql              ← 4 tables + données (avec cas orphelins volontaires)
├── 02_jointures.sql          ← 12 requêtes commentées
├── entreprise_jointures.db   ← Base SQLite prête à l'emploi
└── README.md
```

---

## 🚀 Installation & Lancement

```bash
# Cloner le repo
git clone https://github.com/ton-pseudo/10-days-sql.git
cd 10-days-sql/day-02-joins

# Ouvrir la base directement (déjà créée)
sqlite3 entreprise_jointures.db

# OU recréer la base depuis zéro
sqlite3 entreprise_jointures.db < 01_setup.sql

# Exécuter toutes les requêtes
sqlite3 entreprise_jointures.db < 02_jointures.sql
```

⚠️ **FULL OUTER JOIN** nécessite SQLite ≥ 3.39 ou PostgreSQL. Pour MySQL (pas de support natif), utilise l'alternative UNION fournie dans le fichier (requête #7).

---

## 📊 Le schéma — 4 tables liées

```
departments (6 lignes)
├── id, nom, budget, ville
└── "Logistique" n'a AUCUN employé (cas orphelin volontaire)

employees (15 lignes)
├── id, prenom, nom, department_id (FK), salaire
└── "Camille Lefebvre" a department_id = NULL (cas orphelin volontaire)

projects (7 lignes)
├── id, nom, budget, department_id (FK)
└── 1 projet sans département assigné

employee_projects (12 lignes) — table de liaison N↔N
├── employee_id (FK), project_id (FK), role
└── Relie employés et projets (un employé peut avoir plusieurs projets, et vice-versa)
```

Les cas orphelins (Camille sans département, Logistique sans employé) sont **volontaires** — sans eux, impossible de bien comprendre la différence entre INNER et LEFT JOIN.

---

## 🔑 Les 3 types de jointures

### 1. INNER JOIN — correspondances seulement
```sql
SELECT e.prenom, e.nom, d.nom AS departement
FROM employees e
INNER JOIN departments d ON e.department_id = d.id;
```
Garde uniquement les lignes où la condition `ON` trouve une correspondance **des deux côtés**.  
→ Camille (sans département) **disparaît** du résultat.

---

### 2. LEFT JOIN — tout de la gauche + correspondances
```sql
SELECT e.prenom, e.nom, d.nom AS departement
FROM employees e
LEFT JOIN departments d ON e.department_id = d.id;
```
Garde **toutes** les lignes de la table de gauche (`employees`), même sans correspondance.  
→ Camille apparaît avec `departement = NULL`.

**Pattern très utilisé — trouver les non-correspondances :**
```sql
SELECT e.prenom, e.nom
FROM employees e
LEFT JOIN departments d ON e.department_id = d.id
WHERE d.id IS NULL;
```

---

### 3. FULL OUTER JOIN — tout des deux côtés
```sql
SELECT e.prenom, e.nom, d.nom AS departement
FROM employees e
FULL OUTER JOIN departments d ON e.department_id = d.id;
```
Garde tout, des deux côtés. Camille **ET** Logistique apparaissent, chacun avec des `NULL` du côté manquant.

**Alternative pour MySQL** (pas de support natif) :
```sql
SELECT e.prenom, d.nom FROM employees e LEFT JOIN departments d ON e.department_id = d.id
UNION
SELECT e.prenom, d.nom FROM departments d LEFT JOIN employees e ON e.department_id = d.id;
```

---

## 🔗 Jointure sur 3 tables

```sql
SELECT e.prenom, d.nom AS departement, p.nom AS projet, ep.role
FROM employees e
INNER JOIN departments d        ON e.department_id = d.id
INNER JOIN employee_projects ep ON e.id = ep.employee_id
INNER JOIN projects p           ON ep.project_id = p.id;
```
Chaque `JOIN` ajoute une table. L'ordre des conditions `ON` suit la chaîne des clés étrangères : employé → département, employé → projet (via la table de liaison) → projet.

---

## 💡 Le pattern à retenir absolument

```sql
LEFT JOIN table_droite ON ... WHERE table_droite.id IS NULL
```

C'est **LE** pattern pour repérer ce qui manque :
- Clients sans aucune commande
- Produits jamais vendus
- Employés sans projet assigné
- Factures jamais payées

---

## 🧠 Règle simple pour choisir

| Tu veux... | Utilise |
|---|---|
| Garder uniquement ce qui correspond des 2 côtés | `INNER JOIN` |
| Garder TOUT d'un côté, même sans correspondance | `LEFT JOIN` (ou `RIGHT JOIN`) |
| Garder TOUT des 2 côtés | `FULL OUTER JOIN` |
| Trouver ce qui manque | `LEFT JOIN` + `WHERE droite.id IS NULL` |

---

---

⭐ **Si ce projet t'aide, mets une étoile !**
