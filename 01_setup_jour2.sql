-- ============================================================
--  JOUR 2 / 10 DAYS OF SQL — Setup : Jointures Multi-Tables
--  Tables : departments, employees, projects, employee_projects
-- ============================================================

DROP TABLE IF EXISTS employee_projects;
DROP TABLE IF EXISTS projects;
DROP TABLE IF EXISTS employees;
DROP TABLE IF EXISTS departments;

-- ── Table DEPARTMENTS ────────────────────────────────────────
CREATE TABLE departments (
    id          INTEGER PRIMARY KEY,
    nom         TEXT NOT NULL,
    budget      INTEGER NOT NULL,
    ville       TEXT NOT NULL
);

INSERT INTO departments (id, nom, budget, ville) VALUES
(1, 'Ventes',      280000, 'Paris'),
(2, 'IT',           420000, 'Paris'),
(3, 'Marketing',    190000, 'Lyon'),
(4, 'RH',           110000, 'Lyon'),
(5, 'Finance',      250000, 'Bordeaux'),
(6, 'Logistique',   150000, 'Marseille');   -- département SANS employé (utile pour LEFT/RIGHT JOIN)


-- ── Table EMPLOYEES ──────────────────────────────────────────
-- Note : department_id peut être NULL (employé pas encore affecté)
CREATE TABLE employees (
    id              INTEGER PRIMARY KEY,
    prenom          TEXT NOT NULL,
    nom             TEXT NOT NULL,
    department_id   INTEGER,
    salaire         INTEGER NOT NULL,
    FOREIGN KEY (department_id) REFERENCES departments(id)
);

INSERT INTO employees (id, prenom, nom, department_id, salaire) VALUES
(1,  'Alice',   'Martin',   1, 58000),
(2,  'Karim',   'Benali',   1, 42000),
(3,  'Lucie',   'Dubois',   3, 39000),
(4,  'Thomas',  'Roux',     2, 46000),
(5,  'Nadia',   'Khelifi',  1, 43500),
(6,  'Julien',  'Petit',    2, 62000),
(7,  'Sophie',  'Moreau',   4, 55000),
(8,  'Pierre',  'Lambert',  5, 48000),
(9,  'Emma',    'Garcia',   3, 67000),
(10, 'Maxime',  'David',    2, 44000),
(11, 'Chloé',   'Bertrand', 1, 41000),
(12, 'Hugo',    'Fontaine', 5, 75000),
(13, 'Léa',     'Girard',   4, 38000),
(14, 'Antoine', 'Mercier',  2, 36000),
(15, 'Camille', 'Lefebvre', NULL, 40000);   -- employé SANS département (utile pour LEFT JOIN)


-- ── Table PROJECTS ───────────────────────────────────────────
CREATE TABLE projects (
    id          INTEGER PRIMARY KEY,
    nom         TEXT NOT NULL,
    budget      INTEGER NOT NULL,
    department_id INTEGER,
    FOREIGN KEY (department_id) REFERENCES departments(id)
);

INSERT INTO projects (id, nom, budget, department_id) VALUES
(1, 'Refonte Site Web',        85000, 2),
(2, 'Campagne Q1',             32000, 3),
(3, 'Migration ERP',          120000, 2),
(4, 'Plan de Formation RH',    18000, 4),
(5, 'Audit Financier Annuel',  25000, 5),
(6, 'Expansion Marché Sud',    45000, 1),
(7, 'Projet Innovation Libre', 15000, NULL);  -- projet SANS département assigné


-- ── Table EMPLOYEE_PROJECTS (table de liaison N↔N) ───────────
CREATE TABLE employee_projects (
    employee_id INTEGER NOT NULL,
    project_id  INTEGER NOT NULL,
    role        TEXT NOT NULL,
    PRIMARY KEY (employee_id, project_id),
    FOREIGN KEY (employee_id) REFERENCES employees(id),
    FOREIGN KEY (project_id)  REFERENCES projects(id)
);

INSERT INTO employee_projects (employee_id, project_id, role) VALUES
(4,  1, 'Développeur'),
(6,  1, 'Lead Tech'),
(10, 1, 'Développeur'),
(6,  3, 'Lead Tech'),
(14, 3, 'Développeur Junior'),
(9,  2, 'Cheffe de Projet'),
(3,  2, 'Chargée Marketing'),
(7,  4, 'Responsable Formation'),
(8,  5, 'Analyste'),
(12, 5, 'Supervision'),
(1,  6, 'Responsable Commercial'),
(2,  6, 'Commercial Terrain');
