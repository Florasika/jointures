-- ============================================================
--  JOUR 2 / 10 DAYS OF SQL — Jointures Multi-Tables
--  Concepts : INNER JOIN · LEFT JOIN · FULL OUTER JOIN
-- ============================================================

-- ── 1. INNER JOIN : seulement les correspondances ───────────
-- Employés ET leur département (ceux qui ont les deux)
SELECT
    e.prenom,
    e.nom,
    d.nom AS departement,
    e.salaire
FROM employees e
INNER JOIN departments d ON e.department_id = d.id
ORDER BY e.salaire DESC;

-- Note : Camille (department_id NULL) n'apparaît PAS dans ce résultat
-- → INNER JOIN garde uniquement les lignes où la jointure réussit


-- ── 2. LEFT JOIN : tout de la table de gauche + correspondances ─
-- TOUS les employés, même ceux sans département
SELECT
    e.prenom,
    e.nom,
    d.nom AS departement,
    e.salaire
FROM employees e
LEFT JOIN departments d ON e.department_id = d.id
ORDER BY e.salaire DESC;

-- Note : Camille apparaît avec departement = NULL
-- → LEFT JOIN garde TOUTES les lignes de la table de gauche (employees)


-- ── 3. LEFT JOIN pour trouver les non-correspondances ───────
-- Quels employés n'ont AUCUN département assigné ?
SELECT
    e.prenom,
    e.nom,
    e.salaire
FROM employees e
LEFT JOIN departments d ON e.department_id = d.id
WHERE d.id IS NULL;

-- Pattern très utilisé : LEFT JOIN + WHERE table_droite.id IS NULL
-- = trouver ce qui existe à gauche mais PAS à droite


-- ── 4. RIGHT JOIN (simulé avec LEFT JOIN inversé) ───────────
-- SQLite ne supporte pas RIGHT JOIN nativement
-- On inverse l'ordre des tables pour obtenir le même résultat
SELECT
    d.nom AS departement,
    e.prenom,
    e.nom
FROM departments d
LEFT JOIN employees e ON e.department_id = d.id
ORDER BY d.nom;

-- Note : "Logistique" apparaît avec prenom/nom = NULL
-- → Le département existe mais n'a aucun employé


-- ── 5. Trouver les départements SANS employé ────────────────
SELECT
    d.nom AS departement,
    d.budget
FROM departments d
LEFT JOIN employees e ON e.department_id = d.id
WHERE e.id IS NULL;


-- ── 6. FULL OUTER JOIN : tout des deux côtés ────────────────
-- Tous les employés ET tous les départements, correspondance ou pas
-- (SQLite 3.39+ / PostgreSQL natif. MySQL : voir alternative ci-dessous)
SELECT
    e.prenom,
    e.nom,
    d.nom AS departement
FROM employees e
FULL OUTER JOIN departments d ON e.department_id = d.id
ORDER BY departement;

-- Résultat : Camille (sans département) ET Logistique (sans employé)
-- apparaissent tous les deux avec des NULL du côté manquant


-- ── 7. Alternative FULL OUTER JOIN pour MySQL (pas de support natif) ─
-- UNION de LEFT JOIN et RIGHT JOIN
SELECT e.prenom, e.nom, d.nom AS departement
FROM employees e
LEFT JOIN departments d ON e.department_id = d.id
UNION
SELECT e.prenom, e.nom, d.nom AS departement
FROM departments d
LEFT JOIN employees e ON e.department_id = d.id;


-- ── 8. JOIN sur 3 tables ─────────────────────────────────────
-- Employés + leur département + les projets sur lesquels ils travaillent
SELECT
    e.prenom,
    e.nom,
    d.nom AS departement,
    p.nom AS projet,
    ep.role
FROM employees e
INNER JOIN departments d        ON e.department_id = d.id
INNER JOIN employee_projects ep ON e.id = ep.employee_id
INNER JOIN projects p           ON ep.project_id = p.id
ORDER BY p.nom, e.nom;


-- ── 9. Compter les employés par département (JOIN + GROUP BY) ─
SELECT
    d.nom AS departement,
    COUNT(e.id) AS nb_employes,
    d.budget
FROM departments d
LEFT JOIN employees e ON e.department_id = d.id
GROUP BY d.id, d.nom, d.budget
ORDER BY nb_employes DESC;

-- LEFT JOIN ici est important : sans lui, "Logistique" (0 employé)
-- disparaîtrait du résultat avec un simple INNER JOIN


-- ── 10. Projets sans département assigné ────────────────────
SELECT
    p.nom AS projet,
    p.budget
FROM projects p
LEFT JOIN departments d ON p.department_id = d.id
WHERE d.id IS NULL;


-- ── 11. Self JOIN — exemple type (non applicable directement ici) ─
-- Démonstration sur employees : trouver les paires de même département
SELECT
    e1.prenom AS employe_1,
    e2.prenom AS employe_2,
    d.nom AS departement
FROM employees e1
INNER JOIN employees e2 ON e1.department_id = e2.department_id
INNER JOIN departments d ON e1.department_id = d.id
WHERE e1.id < e2.id   -- évite les doublons (A,B) et (B,A)
ORDER BY d.nom;


-- ── 12. REQUÊTE COMPLÈTE — Budget projet vs salaires équipe ──
SELECT
    p.nom AS projet,
    p.budget AS budget_projet,
    SUM(e.salaire) AS total_salaires_equipe,
    COUNT(e.id) AS nb_membres
FROM projects p
INNER JOIN employee_projects ep ON p.id = ep.project_id
INNER JOIN employees e          ON ep.employee_id = e.id
GROUP BY p.id, p.nom, p.budget
ORDER BY p.budget DESC;
