-- ============================================================
-- BANCO DE DADOS: azure_company
-- Desafio DIO: Integrando MySQL Azure com Power BI
-- Autor: camisinhasz
-- ============================================================

CREATE DATABASE IF NOT EXISTS azure_company;
USE azure_company;

-- ── DEPARTMENT ──────────────────────────────────────────────
CREATE TABLE department (
    Dname      VARCHAR(15)  NOT NULL,
    Dnumber    INT          NOT NULL,
    Mgr_ssn    CHAR(9)      NOT NULL,
    Mgr_start_date DATE,
    PRIMARY KEY (Dnumber),
    UNIQUE (Dname)
);

-- ── EMPLOYEE ────────────────────────────────────────────────
CREATE TABLE employee (
    Fname      VARCHAR(15)  NOT NULL,
    Minit      CHAR(1),
    Lname      VARCHAR(15)  NOT NULL,
    Ssn        CHAR(9)      NOT NULL,
    Bdate      DATE,
    Address    VARCHAR(50),
    Sex        CHAR(1),
    Salary     DECIMAL(10,2),
    Super_ssn  CHAR(9),
    Dno        INT          NOT NULL,
    PRIMARY KEY (Ssn)
);

-- ── DEPT_LOCATIONS ─────────────────────────────────────────
CREATE TABLE dept_locations (
    Dnumber    INT          NOT NULL,
    Dlocation  VARCHAR(15)  NOT NULL,
    PRIMARY KEY (Dnumber, Dlocation)
);

-- ── PROJECT ─────────────────────────────────────────────────
CREATE TABLE project (
    Pname      VARCHAR(15)  NOT NULL,
    Pnumber    INT          NOT NULL,
    Plocation  VARCHAR(15),
    Dnum       INT          NOT NULL,
    PRIMARY KEY (Pnumber),
    UNIQUE (Pname)
);

-- ── WORKS_ON ────────────────────────────────────────────────
CREATE TABLE works_on (
    Essn       CHAR(9)      NOT NULL,
    Pno        INT          NOT NULL,
    Hours      DECIMAL(3,1) NOT NULL,
    PRIMARY KEY (Essn, Pno)
);

-- ── DEPENDENT ───────────────────────────────────────────────
CREATE TABLE dependent (
    Essn            CHAR(9)      NOT NULL,
    Dependent_name  VARCHAR(15)  NOT NULL,
    Sex             CHAR(1),
    Bdate           DATE,
    Relationship    VARCHAR(8),
    PRIMARY KEY (Essn, Dependent_name)
);

-- ── FOREIGN KEYS ────────────────────────────────────────────
ALTER TABLE employee
    ADD CONSTRAINT fk_emp_dept    FOREIGN KEY (Dno)       REFERENCES department(Dnumber),
    ADD CONSTRAINT fk_emp_super   FOREIGN KEY (Super_ssn) REFERENCES employee(Ssn);

ALTER TABLE department
    ADD CONSTRAINT fk_dept_mgr    FOREIGN KEY (Mgr_ssn)   REFERENCES employee(Ssn);

ALTER TABLE dept_locations
    ADD CONSTRAINT fk_deptloc_dept FOREIGN KEY (Dnumber)  REFERENCES department(Dnumber);

ALTER TABLE project
    ADD CONSTRAINT fk_proj_dept   FOREIGN KEY (Dnum)      REFERENCES department(Dnumber);

ALTER TABLE works_on
    ADD CONSTRAINT fk_wo_emp      FOREIGN KEY (Essn)      REFERENCES employee(Ssn),
    ADD CONSTRAINT fk_wo_proj     FOREIGN KEY (Pno)       REFERENCES project(Pnumber);

ALTER TABLE dependent
    ADD CONSTRAINT fk_dep_emp     FOREIGN KEY (Essn)      REFERENCES employee(Ssn);

-- ============================================================
-- DADOS
-- ============================================================

-- Departments (sem FK de gerente ainda)
INSERT INTO department VALUES
('Research',    5, '333445555', '1988-05-22'),
('Administration', 4, '987654321', '1995-01-01'),
('Headquarters', 1, '888665555', '1981-06-19');

-- Employees
INSERT INTO employee VALUES
('John',  'B', 'Smith',    '123456789', '1965-01-09', '731 Fondren, Houston, TX', 'M', 30000.00, '333445555', 5),
('Franklin','T','Wong',    '333445555', '1955-12-08', '638 Voss, Houston, TX',    'M', 40000.00, '888665555', 5),
('Alicia','J','Zelaya',    '999887777', '1968-07-19', '3321 Castle, Spring, TX',  'F', 25000.00, '987654321', 4),
('Jennifer','S','Wallace', '987654321', '1941-06-20', '291 Berry, Bellaire, TX',  'F', 43000.00, '888665555', 4),
('Ramesh', 'K','Narayan',  '666884444', '1962-09-15', '975 Fire Oak, Humble, TX', 'M', 38000.00, '333445555', 5),
('Joyce',  'A','English',  '453453453', '1972-07-31', '5631 Rice, Houston, TX',   'F', 25000.00, '333445555', 5),
('Ahmad',  'V','Jabbar',   '987987987', '1969-03-29', '980 Dallas, Houston, TX',  'M', 25000.00, '987654321', 4),
('James',  'E','Borg',     '888665555', '1937-11-10', '450 Stone, Houston, TX',   'M', 55000.00, NULL,        1);

-- Dept_locations
INSERT INTO dept_locations VALUES
(1, 'Houston'),
(4, 'Stafford'),
(5, 'Bellaire'),
(5, 'Sugarland'),
(5, 'Houston');

-- Projects
INSERT INTO project VALUES
('ProductX',   1, 'Bellaire',  5),
('ProductY',   2, 'Sugarland', 5),
('ProductZ',   3, 'Houston',   5),
('Computerization', 10, 'Stafford', 4),
('Reorganization',  20, 'Houston',  1),
('Newbenefits',     30, 'Stafford', 4);

-- Works_on
INSERT INTO works_on VALUES
('123456789',  1, 32.5),
('123456789',  2, 7.5),
('666884444',  3, 40.0),
('453453453',  1, 20.0),
('453453453',  2, 20.0),
('333445555',  2, 10.0),
('333445555',  3, 10.0),
('333445555', 10, 10.0),
('333445555', 20, 10.0),
('999887777', 30, 30.0),
('999887777', 10, 10.0),
('987987987', 10, 35.0),
('987987987', 30,  5.0),
('987654321', 30, 20.0),
('987654321', 20, 15.0),
('888665555', 20, NULL);

-- Dependents
INSERT INTO dependent VALUES
('333445555', 'Alice',       'F', '1986-04-05', 'Daughter'),
('333445555', 'Theodore',    'M', '1983-10-25', 'Son'),
('333445555', 'Joy',         'F', '1958-05-03', 'Spouse'),
('987654321', 'Abner',       'M', '1942-02-28', 'Spouse'),
('123456789', 'Michael',     'M', '1988-01-04', 'Son'),
('123456789', 'Alice',       'F', '1988-12-30', 'Daughter'),
('123456789', 'Elizabeth',   'F', '1967-05-05', 'Spouse');

-- ============================================================
-- QUERIES AUXILIARES PARA TRANSFORMAÇÃO
-- ============================================================

-- Q1: Employee com nome do gerente (usada na mescla Power BI)
SELECT 
    e.Fname, e.Minit, e.Lname,
    e.Ssn, e.Bdate, e.Address, e.Sex, e.Salary,
    e.Dno,
    CONCAT(m.Fname, ' ', m.Lname) AS Manager_name
FROM employee e
LEFT JOIN employee m ON e.Super_ssn = m.Ssn;

-- Q2: Verificar employees sem gerente (possíveis gerentes-raiz)
SELECT Ssn, CONCAT(Fname,' ',Lname) AS Nome, Super_ssn
FROM employee
WHERE Super_ssn IS NULL;

-- Q3: Verificar departamentos sem gerente
SELECT d.Dnumber, d.Dname, d.Mgr_ssn
FROM department d
LEFT JOIN employee e ON d.Mgr_ssn = e.Ssn
WHERE e.Ssn IS NULL;

-- Q4: Número de horas por projeto
SELECT p.Pname, SUM(w.Hours) AS Total_Horas
FROM project p
JOIN works_on w ON p.Pnumber = w.Pno
GROUP BY p.Pname
ORDER BY Total_Horas DESC;

-- Q5: Colaboradores por gerente
SELECT 
    CONCAT(m.Fname,' ',m.Lname) AS Gerente,
    COUNT(e.Ssn) AS Total_Colaboradores
FROM employee e
JOIN employee m ON e.Super_ssn = m.Ssn
GROUP BY m.Ssn, Gerente
ORDER BY Total_Colaboradores DESC;

-- Q6: Departamento + Localização (combinação única)
SELECT 
    d.Dname,
    dl.Dlocation,
    CONCAT(d.Dname, ' - ', dl.Dlocation) AS Dept_Local
FROM department d
JOIN dept_locations dl ON d.Dnumber = dl.Dnumber
ORDER BY d.Dname, dl.Dlocation;
